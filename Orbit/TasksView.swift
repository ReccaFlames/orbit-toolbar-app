//
//  TasksView.swift
//  Orbit
//

import SwiftUI

struct TasksView: View {
    let tasks: [UserTask]
    let onToggle: (Int, Bool) -> Void
    let onDelete: (IndexSet) -> Void
    let onAddTask: () -> Void
    let onFocus: (UserTask) -> Void

    @State private var selectedFilter = 0

    private var openCount: Int {
        tasks.filter { !$0.is_completed }.count
    }

    private var filteredTasks: [UserTask] {
        switch selectedFilter {
        case 0:
            return tasks.filter { !$0.is_completed }
        case 1:
            return tasks.filter(\.is_completed)
        default:
            return tasks
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Tasks")
                    .font(.system(size: 19, weight: .semibold, design: .rounded))
                    .foregroundStyle(OrbitPalette.ink)
                Spacer()
                Button(action: onAddTask) {
                    Image(systemName: "plus")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(OrbitPalette.forest)
                        .frame(width: 30, height: 30)
                        .background(OrbitPalette.forestLight, in: RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Capture a task")
            }
            .padding(.bottom, 10)

            HStack(spacing: 3) {
                filterButton("Open · \(openCount)", index: 0)
                filterButton("Done · \(tasks.count - openCount)", index: 1)
                filterButton("All tasks", index: 2)
            }
            .padding(3)
            .background(OrbitPalette.forest.opacity(0.08), in: RoundedRectangle(cornerRadius: 10))
            .padding(.bottom, 8)

            if filteredTasks.isEmpty {
                VStack(spacing: 9) {
                    Image(systemName: selectedFilter == 1 ? "checkmark.circle" : "leaf")
                        .font(.system(size: 34, weight: .light))
                        .foregroundStyle(OrbitPalette.forest.opacity(0.72))
                    Text(selectedFilter == 1 ? "No completed tasks yet" : "You’re all caught up.")
                        .font(.system(size: 14, weight: .semibold, design: .rounded))
                        .foregroundStyle(OrbitPalette.ink)
                    Text("Capture a thought and Orbit will sort it into your list.")
                        .font(.system(size: 11))
                        .foregroundStyle(OrbitPalette.muted)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(filteredTasks) { task in
                        HStack(spacing: 9) {
                            Toggle(isOn: Binding(
                                get: { task.is_completed },
                                set: { onToggle(task.id, $0) }
                            )) {
                                EmptyView()
                            }
                            .toggleStyle(.checkbox)
                            .disabled(task.is_completed)

                            VStack(alignment: .leading, spacing: 2) {
                                Text(task.title)
                                    .font(.system(size: 12, weight: .medium))
                                    .strikethrough(task.is_completed, color: .secondary)
                                    .foregroundStyle(task.is_completed ? OrbitPalette.muted : OrbitPalette.ink)
                                Text(task.category)
                                    .font(.system(size: 10))
                                    .foregroundStyle(OrbitPalette.muted)
                            }
                            Spacer(minLength: 0)
                            Button {
                                onFocus(task)
                            } label: {
                                Image(systemName: "play.fill")
                                    .font(.system(size: 11, weight: .semibold))
                                    .foregroundStyle(OrbitPalette.forest)
                                    .frame(width: 26, height: 26)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.borderless)
                            .disabled(task.is_completed)
                            .accessibilityLabel("Focus on \(task.title)")
                        }
                        .padding(.vertical, 3)
                        .listRowBackground(OrbitPalette.paper)
                    }
                    .onDelete(perform: deleteFilteredTasks)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .padding(16)
        .background(OrbitPalette.paper)
    }

    private func filterButton(_ title: String, index: Int) -> some View {
        let isSelected = selectedFilter == index
        return Button {
            selectedFilter = index
        } label: {
            Text(title)
                .font(.system(size: 10, weight: isSelected ? .semibold : .medium))
                .foregroundStyle(isSelected ? OrbitPalette.ink : OrbitPalette.muted)
                .frame(maxWidth: .infinity, minHeight: 27)
                .background(isSelected ? .white : .clear, in: RoundedRectangle(cornerRadius: 7))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func deleteFilteredTasks(at offsets: IndexSet) {
        let sourceOffsets = offsets.compactMap { offset in
            let task = filteredTasks[offset]
            return tasks.firstIndex(where: { $0.id == task.id })
        }
        onDelete(IndexSet(sourceOffsets))
    }
}
