//
//  ContentView.swift
//  Orbit
//

import AppKit
import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = OrbitViewModel()
    @State private var isSessionLengthPickerPresented = false

    private var energyLevel: String {
        viewModel.todayEnergy?.level ?? viewModel.selectedEnergyLevel
    }

    private var selectedTab: OrbitDestination {
        switch viewModel.destination {
        case .tasks, .study, .dates, .capture:
            return viewModel.destination
        case .today, .energy, .focus, .tools:
            return .today
        }
    }

    private var showsTabBar: Bool {
        switch viewModel.destination {
        case .today, .tasks, .study, .dates, .energy:
            return true
        case .capture, .focus, .tools:
            return false
        }
    }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                pageContent
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                if showsTabBar {
                    OrbitTabBar(selected: selectedTab) { destination in
                        viewModel.navigate(to: destination)
                    }
                }
            }

            if isSessionLengthPickerPresented {
                SessionLengthPickerOverlay(
                    selectedMinutes: viewModel.focusDurationMinutes,
                    appearance: viewModel.destination == .focus ? .dark : .light,
                    onSelect: { minutes in
                        viewModel.selectFocusDuration(minutes)
                        isSessionLengthPickerPresented = false
                    },
                    onDismiss: {
                        isSessionLengthPickerPresented = false
                    }
                )
                .transition(.opacity)
                .zIndex(1)
            }
        }
        .frame(width: 380, height: 500)
        .background(OrbitPalette.paper)
        .animation(.easeInOut(duration: 0.18), value: isSessionLengthPickerPresented)
        .onExitCommand {
            isSessionLengthPickerPresented = false
        }
        .onAppear {
            (NSApp.delegate as? AppDelegate)?.updateFocusTimerDisplay(viewModel.menuBarTimerTitle)
            Task {
                await viewModel.checkEnergyStatus()
                await viewModel.loadData()
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: .orbitQuickCapture)) { _ in
            viewModel.openCapture()
        }
        .onChange(of: viewModel.menuBarTimerTitle) { _, title in
            (NSApp.delegate as? AppDelegate)?.updateFocusTimerDisplay(title)
        }
    }

    @ViewBuilder
    private var pageContent: some View {
        switch viewModel.destination {
        case .today:
            TodayView(
                tasks: viewModel.tasks,
                studySessions: viewModel.studySessions,
                energyLevel: energyLevel,
                energyError: viewModel.energyCheckInError,
                focusTitle: viewModel.currentFocusTitle,
                focusCategory: viewModel.currentFocusCategory,
                focusDurationMinutes: viewModel.focusDurationMinutes,
                focusRemainingSeconds: viewModel.focusRemainingSeconds,
                hasActiveFocus: viewModel.hasActiveFocus || viewModel.focusCompleted,
                onEnergy: { viewModel.navigate(to: .energy) },
                onSelectFocus: viewModel.selectFocus(title:category:),
                onShowDurationPicker: { isSessionLengthPickerPresented = true },
                onStartFocus: {
                    if viewModel.hasActiveFocus || viewModel.focusCompleted {
                        viewModel.navigate(to: .focus)
                    } else {
                        viewModel.startFocus()
                    }
                },
                onOpenTasks: { viewModel.navigate(to: .tasks) },
                onAddTask: { viewModel.openCapture() },
                onTaskCompletion: { taskID, isCompleted in
                    viewModel.setTaskCompletion(taskID: taskID, isCompleted: isCompleted)
                }
            )

        case .capture:
            CaptureView(
                onCapture: { text in
                    _ = try await APIClient.shared.createInboxItem(text: text)
                    await viewModel.loadData()
                },
                onSaved: viewModel.captureDidSave,
                onClose: viewModel.closeCapture,
                onFocus: {
                    if viewModel.hasActiveFocus || viewModel.focusCompleted {
                        viewModel.navigate(to: .focus)
                    } else {
                        viewModel.startFocus()
                    }
                },
                onTasks: { viewModel.navigate(to: .tasks) },
                onStudy: { viewModel.navigate(to: .study) },
                onDates: { viewModel.navigate(to: .dates) }
            )

        case .tasks:
            TasksView(
                tasks: viewModel.tasks,
                onToggle: viewModel.setTaskCompletion(taskID:isCompleted:),
                onDelete: viewModel.deleteTasks(at:),
                onAddTask: { viewModel.openCapture() },
                onFocus: { task in
                    if viewModel.hasActiveFocus || viewModel.focusCompleted {
                        viewModel.navigate(to: .focus)
                    } else {
                        viewModel.selectFocus(title: task.title, category: task.category)
                        viewModel.startFocus()
                    }
                }
            )

        case .study:
            StudyView(
                sessions: viewModel.studySessions,
                streakInfo: viewModel.streakInfo,
                energyLevel: energyLevel,
                hasActiveFocus: viewModel.hasActiveFocus,
                focusTitle: viewModel.currentFocusTitle,
                focusRemainingSeconds: viewModel.focusRemainingSeconds,
                onDelete: viewModel.deleteStudySessions(at:),
                onFocus: { session in
                    if viewModel.hasActiveFocus || viewModel.focusCompleted {
                        viewModel.navigate(to: .focus)
                    } else {
                        viewModel.selectFocus(title: session.topic ?? "Study session", category: "Study")
                        viewModel.startFocus()
                    }
                },
                onOpenFocus: { viewModel.navigate(to: .focus) }
            )

        case .dates:
            DatesView(
                energyLevel: energyLevel,
                onEditPreferences: { viewModel.openCapture(returnTo: .dates) }
            )

        case .energy:
            EnergyCheckInView(
                selectedLevel: $viewModel.selectedEnergyLevel,
                onSubmit: {
                    Task {
                        await viewModel.submitEnergyCheckIn()
                    }
                },
                onClose: { viewModel.navigate(to: .today) },
                errorMessage: viewModel.energyCheckInError
            )

        case .focus:
            FocusTimerView(
                title: viewModel.currentFocusTitle,
                category: viewModel.currentFocusCategory,
                durationMinutes: viewModel.focusDurationMinutes,
                remainingSeconds: viewModel.focusRemainingSeconds,
                isRunning: viewModel.isFocusRunning,
                isActive: viewModel.hasActiveFocus,
                isComplete: viewModel.focusCompleted,
                tasks: viewModel.tasks,
                studySessions: viewModel.studySessions,
                onShowDurationPicker: { isSessionLengthPickerPresented = true },
                onToggle: viewModel.toggleFocusTimer,
                onStart: viewModel.startFocus,
                onEnd: viewModel.endFocus,
                onSelectFocus: viewModel.selectFocus(title:category:),
                onCapture: { viewModel.openCapture() },
                onTools: { viewModel.navigate(to: .tools) }
            )

        case .tools:
            ToolsView(
                hasActiveFocus: viewModel.hasActiveFocus,
                remainingSeconds: viewModel.focusRemainingSeconds,
                energyLevel: energyLevel,
                tasksCount: viewModel.tasks.filter { !$0.is_completed }.count,
                onSelect: { destination in
                    if destination == .focus {
                        viewModel.navigate(to: .focus)
                    } else {
                        viewModel.navigate(to: destination)
                    }
                },
                onClose: { viewModel.navigate(to: .focus) }
            )
        }
    }
}
