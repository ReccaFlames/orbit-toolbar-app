//
//  StudyView.swift
//  Orbit
//

import SwiftUI

struct StudyView: View {
    let sessions: [StudySession]
    let streakInfo: EnhancedStreakInfo?
    let onDelete: (IndexSet) -> Void
    let onFocus: (StudySession) -> Void

    @State private var showHintModal = false
    @State private var problemDescription = ""
    @State private var generatedHint = ""
    @State private var isGeneratingHint = false

    var body: some View {
        VStack(spacing: 0) {
            Text("Study Sessions")
                .font(.title2)
                .bold()
                .padding(.bottom, 8)

            if sessions.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "book.closed")
                        .font(.system(size: 40))
                        .foregroundColor(.blue.opacity(0.7))
                    Text("No study sessions yet")
                        .font(.headline)
                        .foregroundColor(.primary)
                    Text("Start with just 10 minutes today!\nYour future self will thank you 💪")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                studySummary

                List {
                    ForEach(sessions) { session in
                        StudySessionRow(session: session, onFocus: { onFocus(session) })
                    }
                    .onDelete(perform: onDelete)
                }
                .listStyle(.plain)
            }
        }
        .padding()
        .sheet(isPresented: $showHintModal) {
            hintSheet
        }
    }

    private var studySummary: some View {
        VStack(spacing: 12) {
            HStack(spacing: 16) {
                StreakBadge(
                    icon: "flame.fill",
                    value: streakInfo?.current_streak ?? 0,
                    label: "Current",
                    color: .orange
                )
                StreakBadge(
                    icon: "trophy.fill",
                    value: streakInfo?.longest_streak ?? 0,
                    label: "Best",
                    color: .indigo
                )
                StreakBadge(
                    icon: "calendar",
                    value: streakInfo?.total_sessions ?? 0,
                    label: "Total",
                    color: .blue
                )
            }

            if let streak = streakInfo {
                HStack {
                    Image(systemName: streak.studied_today ? "checkmark.circle.fill" : "circle")
                        .foregroundColor(streak.studied_today ? .green : .secondary)

                    VStack(alignment: .leading, spacing: 2) {
                        Text(streak.studied_today ? "Today's goal completed!" : "Today's goal: \(streak.daily_goal_minutes) min")
                            .font(.caption)
                            .fontWeight(streak.studied_today ? .semibold : .regular)
                        Text(streak.goal_description)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }

                    Spacer()
                }
                .padding(12)
                .background(streak.studied_today ? Color.green.opacity(0.1) : Color.gray.opacity(0.05))
                .cornerRadius(8)
            }

            Button {
                showHintModal = true
            } label: {
                Label("I'm Stuck - Give Me a Hint", systemImage: "lightbulb")
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.regular)
        }
        .padding(.bottom, 12)
    }

    private var hintSheet: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("Stuck on a Problem?")
                    .font(.title2)
                    .bold()

                Text("Paste the problem description and get a Socratic hint (not the solution!).")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)

                TextEditor(text: $problemDescription)
                    .frame(height: 150)
                    .border(Color.gray.opacity(0.3), width: 1)
                    .cornerRadius(8)

                Button(action: generateHint) {
                    HStack {
                        if isGeneratingHint {
                            ProgressView()
                                .scaleEffect(0.8)
                        }
                        Text(isGeneratingHint ? "Thinking..." : "Get Hint")
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(problemDescription.isEmpty || isGeneratingHint)

                if !generatedHint.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your Hint")
                            .font(.headline)

                        Text(generatedHint)
                            .font(.body)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(
                                Color.blue.opacity(0.08),
                                in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                            )
                    }
                }

                Button("Close") {
                    showHintModal = false
                    problemDescription = ""
                    generatedHint = ""
                }
                .buttonStyle(.bordered)
            }
            .padding()
        }
        .frame(width: 360, height: 480)
    }

    private func generateHint() {
        isGeneratingHint = true
        generatedHint = ""

        Task {
            do {
                generatedHint = try await APIClient.shared.getStudyHint(problemDescription: problemDescription)
            } catch {
                print("Failed to generate hint: \(error)")
                generatedHint = "Sorry, couldn't reach the AI. Try again in a moment."
            }
            isGeneratingHint = false
        }
    }
}

private struct StudySessionRow: View {
    let session: StudySession
    let onFocus: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "book.fill")
                    .foregroundColor(.blue)
                Text(session.topic ?? "Study Session")
                    .font(.headline)
                Spacer()
                Button(action: onFocus) {
                    Image(systemName: "play.fill")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(OrbitPalette.forest)
                        .frame(width: 26, height: 26)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .accessibilityLabel("Focus on \(session.topic ?? "Study session")")
            }

            Text(formatDate(session.date))
                .font(.caption)
                .foregroundColor(.secondary)

            if let urlString = session.leetcode_problem_url,
               let url = URL(string: urlString) {
                Link(destination: url) {
                    HStack(spacing: 4) {
                        Image(systemName: "link")
                        Text("View LeetCode Problem")
                    }
                    .font(.caption)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private func formatDate(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        guard let date = formatter.date(from: dateString) else { return dateString }

        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
    }
}

private struct StreakBadge: View {
    let icon: String
    let value: Int
    let label: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            Text("\(value)")
                .font(.title3)
                .bold()
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .background(
            Color.primary.opacity(0.04),
            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
        )
    }
}
