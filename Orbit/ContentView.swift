//
//  ContentView.swift
//  Orbit
//
//  Created by Paweł Jóźwik on 12/12/2026.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = OrbitViewModel()

    var body: some View {
        TabView {
            if viewModel.showEnergyCheckIn && viewModel.todayEnergy == nil {
                EnergyCheckInView(
                    selectedLevel: $viewModel.selectedEnergyLevel,
                    onSubmit: {
                        Task {
                            await viewModel.submitEnergyCheckIn()
                        }
                    }
                )
                .tabItem {
                    Label("Check-In", systemImage: "bolt.fill")
                }
            }

            CaptureView { text in
                _ = try await APIClient.shared.createInboxItem(text: text)
                await viewModel.loadData()
            }
            .tabItem {
                Label("Capture", systemImage: "brain")
            }

            TasksView(
                tasks: viewModel.tasks,
                onToggle: viewModel.setTaskCompletion(taskID:isCompleted:),
                onDelete: viewModel.deleteTasks(at:)
            )
            .tabItem {
                Label("Tasks", systemImage: "checklist")
            }

            StudyView(
                sessions: viewModel.studySessions,
                streakInfo: viewModel.streakInfo,
                onDelete: viewModel.deleteStudySessions(at:)
            )
            .tabItem {
                Label("Study", systemImage: "book")
            }

            DatesView()
                .tabItem {
                    Label("Dates", systemImage: "heart.fill")
                }
        }
        .frame(width: 400, height: 500)
        .tint(.blue)
        .onAppear {
            Task {
                await viewModel.checkEnergyStatus()
                await viewModel.loadData()
            }
        }
    }
}
