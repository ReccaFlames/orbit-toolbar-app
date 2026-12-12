//
//  ContentView.swift
//  Orbit
//
//  Created by Paweł Jóźwik on 12/12/2026.
//

import SwiftUI

struct ContentView: View {
    @State private var brainDumpText = ""
    @State private var tasks: [UserTask] = [] // Changed to UserTask
    @State private var studySessions: [StudySession] = []
    @State private var isLoading = false
    @State private var statusMessage = ""
    
    var body: some View {
        TabView {
            // Brain Dump Tab
            VStack(spacing: 16) {
                Text("Quick Capture")
                    .font(.title2)
                    .bold()
                
                TextEditor(text: $brainDumpText)
                    .frame(height: 120)
                    .border(Color.gray.opacity(0.3), width: 1)
                    .cornerRadius(8)
                
                Button(action: submitBrainDump) {
                    HStack {
                        if isLoading {
                            ProgressView()
                                .scaleEffect(0.8)
                        }
                        Text(isLoading ? "Processing..." : "Capture & Process")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
                }
                .disabled(brainDumpText.isEmpty || isLoading)
                
                if !statusMessage.isEmpty {
                    Text(statusMessage)
                        .font(.caption)
                        .foregroundColor(.green)
                }
                
                Spacer()
            }
            .padding()
            .tabItem {
                Label("Capture", systemImage: "brain")
            }
            
            // Tasks Tab
            VStack(spacing: 0) {
                Text("Tasks")
                    .font(.title2)
                    .bold()
                    .padding(.bottom, 8)
                
                if tasks.isEmpty {
                    // Encouraging Empty State
                    VStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.green.opacity(0.7))
                        Text("All caught up!")
                            .font(.headline)
                            .foregroundColor(.primary)
                        Text("Enjoy your evening with your wife 🍷")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(tasks) { task in
                            HStack {
                                // Native macOS Checkbox Toggle
                                Toggle(isOn: Binding(
                                    get: { task.is_completed },
                                    set: { newValue in
                                        Task {
                                            // 1. Optimistic UI update
                                            if let index = tasks.firstIndex(where: { $0.id == task.id }) {
                                                tasks[index].is_completed = newValue
                                            }
                                            // 2. Sync with backend
                                            try? await APIClient.shared.updateTask(id: task.id, isCompleted: newValue)
                                        }
                                    }
                                )) {
                                    EmptyView() // We only want the checkbox, no text label from the Toggle itself
                                }
                                .toggleStyle(.checkbox)
                                .disabled(task.is_completed) // Optional: disable toggling back if you want strict completion

                                VStack(alignment: .leading) {
                                    Text(task.title)
                                        .font(.body)
                                        .strikethrough(task.is_completed, color: .secondary)
                                        .foregroundColor(task.is_completed ? .secondary : .primary)
                                    Text(task.category)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                            }
                            .padding(.vertical, 4)
                        }
                        .onDelete(perform: deleteTask) // Enables swipe-to-delete
                    }
                    .listStyle(.plain) // Removes the default macOS list background for a cleaner look
                }
            }
            .padding()
            .tabItem {
                Label("Tasks", systemImage: "checklist")
            }
            
            // Study Tab
            VStack {
                Text("Study Sessions")
                    .font(.title2)
                    .bold()
                    .padding(.bottom)
                
                if studySessions.isEmpty {
                    Text("No study sessions yet")
                        .foregroundColor(.secondary)
                } else {
                    List {
                        ForEach(studySessions) { session in
                            VStack(alignment: .leading) {
                                Text(session.topic ?? "No topic")
                                    .font(.body)
                                Text(session.date)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
            }
            .padding()
            .tabItem {
                Label("Study", systemImage: "book")
            }
        }
        .frame(width: 380, height: 500)
        .onAppear {
            Task { // Now this correctly refers to Swift concurrency Task
                await loadData()
            }
        }
    }
    
    func submitBrainDump() {
        isLoading = true
        statusMessage = ""
        
        Task { // Now this correctly refers to Swift concurrency Task
            do {
                _ = try await APIClient.shared.createInboxItem(text: brainDumpText)
                brainDumpText = ""
                statusMessage = "✓ Processed successfully!"
                await loadData()
                
                // Clear message after 3 seconds
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                statusMessage = ""
            } catch {
                statusMessage = "✗ Error: \(error.localizedDescription)"
            }
            isLoading = false
        }
    }
    
    func loadData() async {
        do {
            tasks = try await APIClient.shared.getTasks()
            studySessions = try await APIClient.shared.getStudySessions()
        } catch {
            print("Failed to load data: \(error)")
        }
    }
    
    func deleteTask(at offsets: IndexSet) {
        // 1. Get the tasks to delete
        let tasksToDelete = offsets.map { tasks[$0] }
        
        // 2. Remove them from the local UI immediately (optimistic update)
        tasks.remove(atOffsets: offsets)
        
        // 3. Delete them from the backend asynchronously
        Task {
            for task in tasksToDelete {
                try? await APIClient.shared.deleteTask(id: task.id)
            }
        }
    }
}
