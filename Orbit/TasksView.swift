//
//  TasksView.swift
//  Orbit
//

import SwiftUI

struct TasksView: View {
    let tasks: [UserTask]
    let onToggle: (Int, Bool) -> Void
    let onDelete: (IndexSet) -> Void

    var body: some View {
        VStack(spacing: 0) {
            Text("Tasks")
                .font(.title2)
                .bold()
                .padding(.bottom, 8)

            if tasks.isEmpty {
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
                            Toggle(isOn: Binding(
                                get: { task.is_completed },
                                set: { onToggle(task.id, $0) }
                            )) {
                                EmptyView()
                            }
                            .toggleStyle(.checkbox)
                            .disabled(task.is_completed)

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
                    .onDelete(perform: onDelete)
                }
                .listStyle(.plain)
            }
        }
        .padding()
    }
}
