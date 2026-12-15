//
//  OrbitViewModel.swift
//  Orbit
//

import Combine
import SwiftUI

@MainActor
final class OrbitViewModel: ObservableObject {
    @Published private(set) var tasks: [UserTask] = []
    @Published private(set) var studySessions: [StudySession] = []
    @Published private(set) var streakInfo: EnhancedStreakInfo?
    @Published private(set) var todayEnergy: EnergyLogResponse?
    @Published var showEnergyCheckIn = false
    @Published var selectedEnergyLevel = "MEDIUM"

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
        if let energy = try? await APIClient.shared.getTodayEnergy() {
            todayEnergy = energy
            showEnergyCheckIn = false
        } else {
            showEnergyCheckIn = true
        }
    }

    func submitEnergyCheckIn() async {
        _ = try? await APIClient.shared.logEnergy(level: selectedEnergyLevel)
        todayEnergy = try? await APIClient.shared.getTodayEnergy()
        showEnergyCheckIn = false
        await loadData()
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
}
