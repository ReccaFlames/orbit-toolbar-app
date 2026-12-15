//
//  OrbitViewModel.swift
//  Orbit
//

import Combine
import SwiftUI

enum OrbitDestination: Hashable {
    case today
    case capture
    case tasks
    case study
    case dates
    case energy
    case focus
    case tools
}

extension Notification.Name {
    static let orbitQuickCapture = Notification.Name("orbitQuickCapture")
}

@MainActor
final class OrbitViewModel: ObservableObject {
    @Published private(set) var tasks: [UserTask] = []
    @Published private(set) var studySessions: [StudySession] = []
    @Published private(set) var streakInfo: EnhancedStreakInfo?
    @Published private(set) var todayEnergy: EnergyLogResponse?
    @Published var destination: OrbitDestination = .today
    @Published var selectedEnergyLevel = "MEDIUM"
    @Published private(set) var energyCheckInError: String?
    @Published private(set) var focusTitle: String?
    @Published private(set) var focusCategory = "Study"
    @Published private(set) var focusDurationMinutes = 25
    @Published private(set) var focusRemainingSeconds = 0
    @Published private(set) var isFocusRunning = false
    @Published private(set) var hasActiveFocus = false
    @Published private(set) var focusCompleted = false

    private var focusEndDate: Date?
    private var focusTimerTask: Task<Void, Never>?
    private var captureReturnDestination: OrbitDestination = .today

    var suggestedFocusTitle: String {
        focusTitle
            ?? studySessions.first(where: { $0.topic != nil })?.topic
            ?? tasks.first(where: { !$0.is_completed })?.title
            ?? "Study session"
    }

    var currentFocusTitle: String {
        focusTitle ?? suggestedFocusTitle
    }

    var currentFocusCategory: String {
        if focusTitle != nil {
            return focusCategory
        }
        if studySessions.contains(where: { $0.topic == suggestedFocusTitle }) {
            return "Study"
        }
        return tasks.first(where: { !$0.is_completed })?.category ?? "Study"
    }

    var menuBarTimerTitle: String? {
        guard hasActiveFocus else { return nil }
        return Self.formatTime(focusRemainingSeconds)
    }

    func loadData() async {
        do {
            let energyLevel = todayEnergy?.level
            tasks = try await APIClient.shared.getTasks(energyLevel: energyLevel)
            studySessions = try await APIClient.shared.getStudySessions(energyLevel: energyLevel)
            await loadStreak()
        } catch {
            print("Failed to load data: \(error)")
        }
    }

    func checkEnergyStatus() async {
        do {
            let energy = try await APIClient.shared.getTodayEnergy()
            todayEnergy = energy
            if let energy {
                selectedEnergyLevel = energy.level
                applyRecommendedPace(for: energy.level)
            } else {
                destination = .energy
            }
        } catch {
            energyCheckInError = "Couldn’t load today’s energy: \(error.localizedDescription)"
            print("Failed to check energy status: \(error)")
        }
    }

    func submitEnergyCheckIn() async {
        do {
            todayEnergy = try await APIClient.shared.logEnergy(level: selectedEnergyLevel)
            energyCheckInError = nil
            applyRecommendedPace(for: selectedEnergyLevel)
            destination = .today
            await loadData()
        } catch {
            energyCheckInError = "Couldn’t save your check-in: \(error.localizedDescription)"
            print("Failed to submit energy check-in: \(error)")
        }
    }

    func navigate(to destination: OrbitDestination) {
        if destination == .capture {
            openCapture()
        } else {
            self.destination = destination
        }
    }

    func openCapture(returnTo returnDestination: OrbitDestination? = nil) {
        captureReturnDestination = returnDestination ?? (hasActiveFocus || focusCompleted ? .focus : .today)
        destination = .capture
    }

    func closeCapture() {
        destination = captureReturnDestination
    }

    func captureDidSave() {
        destination = captureReturnDestination
    }

    func selectFocus(title: String, category: String) {
        focusTitle = title
        focusCategory = category
    }

    func selectFocusDuration(_ minutes: Int) {
        focusDurationMinutes = minutes
        guard hasActiveFocus else { return }
        startFocus()
    }

    func startFocus() {
        if focusTitle == nil {
            let title = suggestedFocusTitle
            focusTitle = title
            if studySessions.contains(where: { $0.topic == title }) {
                focusCategory = "Study"
            } else {
                focusCategory = tasks.first(where: { !$0.is_completed && $0.title == title })?.category ?? "Study"
            }
        }

        focusCompleted = false
        hasActiveFocus = true
        focusRemainingSeconds = focusDurationMinutes * 60
        destination = .focus
        runFocusTimer()
    }

    func toggleFocusTimer() {
        guard hasActiveFocus else {
            startFocus()
            return
        }

        if isFocusRunning {
            pauseFocus()
        } else {
            runFocusTimer()
        }
    }

    func endFocus() {
        focusTimerTask?.cancel()
        focusTimerTask = nil
        focusEndDate = nil
        focusRemainingSeconds = 0
        isFocusRunning = false
        hasActiveFocus = false
        focusCompleted = false
        if destination == .focus {
            destination = .today
        }
    }

    func setTaskCompletion(taskID: Int, isCompleted: Bool) {
        guard let index = tasks.firstIndex(where: { $0.id == taskID }) else { return }
        tasks[index].is_completed = isCompleted

        Task {
            try? await APIClient.shared.updateTask(id: taskID, isCompleted: isCompleted)
        }
    }

    func deleteTasks(at offsets: IndexSet) {
        let tasksToDelete = offsets.map { tasks[$0] }
        tasks.remove(atOffsets: offsets)

        Task {
            for task in tasksToDelete {
                try? await APIClient.shared.deleteTask(id: task.id)
            }
        }
    }

    func deleteStudySessions(at offsets: IndexSet) {
        let sessionsToDelete = offsets.map { studySessions[$0] }
        studySessions.remove(atOffsets: offsets)

        Task {
            for session in sessionsToDelete {
                try? await APIClient.shared.deleteStudySession(id: session.id)
            }
            await loadStreak()
        }
    }

    private func loadStreak() async {
        do {
            streakInfo = try await APIClient.shared.getEnhancedStreak()
        } catch {
            print("Failed to load streak: \(error)")
        }
    }

    private func pauseFocus() {
        if let focusEndDate {
            focusRemainingSeconds = max(0, Int(ceil(focusEndDate.timeIntervalSinceNow)))
        }
        if focusRemainingSeconds == 0 {
            finishFocus()
            return
        }
        focusEndDate = nil
        isFocusRunning = false
        focusTimerTask?.cancel()
        focusTimerTask = nil
    }

    private func runFocusTimer() {
        focusEndDate = Date().addingTimeInterval(TimeInterval(focusRemainingSeconds))
        isFocusRunning = true
        focusTimerTask?.cancel()
        focusTimerTask = Task { [weak self] in
            while !Task.isCancelled {
                do {
                    try await Task.sleep(nanoseconds: 250_000_000)
                } catch {
                    return
                }

                guard let self, let endDate = self.focusEndDate else { return }
                let remaining = max(0, Int(ceil(endDate.timeIntervalSinceNow)))
                if self.focusRemainingSeconds != remaining {
                    self.focusRemainingSeconds = remaining
                }
                if remaining == 0 {
                    self.finishFocus()
                    return
                }
            }
        }
    }

    private func finishFocus() {
        focusTimerTask?.cancel()
        focusTimerTask = nil
        focusEndDate = nil
        focusRemainingSeconds = 0
        isFocusRunning = false
        hasActiveFocus = false
        focusCompleted = true
    }

    private func applyRecommendedPace(for level: String) {
        guard !hasActiveFocus else { return }
        switch level.uppercased() {
        case "LOW":
            focusDurationMinutes = 10
        case "HIGH":
            focusDurationMinutes = 45
        default:
            focusDurationMinutes = 25
        }
    }

    private static func formatTime(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}
