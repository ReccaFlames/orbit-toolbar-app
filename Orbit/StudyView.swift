//
//  StudyView.swift
//  Orbit
//

import SwiftUI

struct StudyView: View {
    let sessions: [StudySession]
    let streakInfo: EnhancedStreakInfo?
    let energyLevel: String
    let hasActiveFocus: Bool
    let focusTitle: String
    let focusRemainingSeconds: Int
    let onDelete: (IndexSet) -> Void
    let onFocus: (StudySession) -> Void
    let onOpenFocus: () -> Void

    @State private var showHintModal = false
    @State private var problemDescription = ""
    @State private var generatedHint = ""
    @State private var isGeneratingHint = false

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    studySummary

                    if let streakInfo {
                        dailyGoal(streakInfo)
                    }

                    sectionHeader

                    if sessions.isEmpty {
                        emptyState
                    } else {
                        VStack(spacing: 0) {
                            ForEach(Array(sessions.enumerated()), id: \.element.id) { index, session in
                                StudySessionRow(
                                    session: session,
                                    onFocus: { onFocus(session) },
                                    onHint: { showHint(for: session.topic) },
                                    onDelete: { onDelete(IndexSet(integer: index)) }
                                )

                                if index < sessions.count - 1 {
                                    Rectangle()
                                        .fill(OrbitPalette.line)
                                        .frame(height: 1)
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 19)
                .padding(.top, 13)
                .padding(.bottom, 12)
            }

            if hasActiveFocus {
                activeFocusCard
                    .padding(.horizontal, 19)
                    .padding(.top, 8)
                    .padding(.bottom, 10)
            }
        }
        .background(OrbitPalette.paper)
        .sheet(isPresented: $showHintModal) {
            hintSheet
        }
    }

    private var header: some View {
        HStack(alignment: .center) {
            Text("Study")
                .font(.system(size: 27, weight: .bold, design: .serif))
                .tracking(-0.7)
                .foregroundStyle(OrbitPalette.ink)

            Spacer()

            HStack(spacing: 6) {
                Image(systemName: "bolt.fill")
                    .font(.system(size: 10, weight: .semibold))
                Text(energyLevel.capitalized)
                    .font(.system(size: 11, weight: .semibold))
            }
            .foregroundStyle(OrbitPalette.forest)
            .padding(.horizontal, 11)
            .frame(height: 28)
            .background(.white, in: Capsule())
            .overlay {
                Capsule()
                    .strokeBorder(OrbitPalette.line.opacity(0.7), lineWidth: 1)
            }
            .shadow(color: OrbitPalette.ink.opacity(0.04), radius: 5, y: 2)
        }
        .padding(.bottom, 12)
    }

    private var studySummary: some View {
        HStack(spacing: 0) {
            summaryStat(
                value: dayCount(streakInfo?.current_streak ?? 0),
                label: "Current streak"
            )

            summaryDivider

            summaryStat(
                value: dayCount(streakInfo?.longest_streak ?? 0),
                label: "Best streak"
            )

            summaryDivider

            summaryStat(
                value: "\(streakInfo?.total_sessions ?? 0)",
                label: "Total sessions"
            )
        }
        .padding(.vertical, 11)
        .background(OrbitPalette.forestLight, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
    }

    private var summaryDivider: some View {
        Rectangle()
            .fill(OrbitPalette.line.opacity(0.75))
            .frame(width: 1, height: 32)
    }

    private func summaryStat(value: String, label: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 16, weight: .bold, design: .rounded))
                .foregroundStyle(OrbitPalette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(label)
                .font(.system(size: 9, weight: .regular))
                .foregroundStyle(OrbitPalette.muted)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func dailyGoal(_ streak: EnhancedStreakInfo) -> some View {
        HStack(spacing: 6) {
            Image(systemName: streak.studied_today ? "checkmark.circle.fill" : "clock")
                .foregroundStyle(streak.studied_today ? OrbitPalette.forest : OrbitPalette.muted)
            Text(streak.studied_today
                 ? "Today's goal completed"
                 : "Today's goal · \(streak.daily_goal_minutes) min")
                .foregroundStyle(OrbitPalette.muted)
            Spacer(minLength: 0)
        }
        .font(.system(size: 10, weight: streak.studied_today ? .semibold : .regular))
        .padding(.top, 7)
        .accessibilityLabel(streak.studied_today ? "Today's goal completed" : streak.goal_description)
    }

    private var sectionHeader: some View {
        HStack {
            Text("RECENT TOPICS")
                .font(.system(size: 10, weight: .bold, design: .rounded))
                .tracking(1.6)
                .foregroundStyle(OrbitPalette.forest)

            Spacer()

            Button {
                showHint(for: nil)
            } label: {
                Label("Ask for a hint", systemImage: "lightbulb")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(OrbitPalette.forest)
            }
            .buttonStyle(.plain)
            .orbitPointerCursor()
        }
        .padding(.top, 17)
        .padding(.bottom, 4)
    }

    private var emptyState: some View {
        VStack(spacing: 7) {
            Image(systemName: "book.closed")
                .font(.system(size: 23, weight: .regular))
                .foregroundStyle(OrbitPalette.forest)
            Text("No study sessions yet")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundStyle(OrbitPalette.ink)
            Text("Your recent topics will show up here.")
                .font(.system(size: 11))
                .foregroundStyle(OrbitPalette.muted)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 30)
    }

    private var activeFocusCard: some View {
        Button(action: onOpenFocus) {
            HStack(spacing: 9) {
                Image(systemName: "timer")
                    .font(.system(size: 13, weight: .medium))
                Text(focusTitle)
                    .font(.system(size: 12, weight: .semibold))
                    .lineLimit(1)
                Spacer(minLength: 6)
                Text(Self.formatTime(focusRemainingSeconds))
                    .font(.system(size: 12, weight: .medium, design: .monospaced))
                    .monospacedDigit()
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .semibold))
            }
            .foregroundStyle(OrbitPalette.forest)
            .padding(.horizontal, 12)
            .frame(height: 38)
            .background(OrbitPalette.forestLight, in: RoundedRectangle(cornerRadius: 11, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 11, style: .continuous))
        }
        .buttonStyle(.plain)
        .orbitPointerCursor()
        .accessibilityLabel("Open focus timer for \(focusTitle), \(Self.formatTime(focusRemainingSeconds)) remaining")
    }

    private var hintSheet: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("Stuck on a Problem?")
                    .font(.title2)
                    .bold()
                    .foregroundStyle(OrbitPalette.ink)

                Text("Paste the problem description and get a Socratic hint (not the solution!).")
                    .font(.caption)
                    .foregroundStyle(OrbitPalette.muted)
                    .multilineTextAlignment(.center)

                TextEditor(text: $problemDescription)
                    .frame(height: 150)
                    .scrollContentBackground(.hidden)
                    .padding(6)
                    .background(.white, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .strokeBorder(OrbitPalette.line, lineWidth: 1)
                    }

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
                .tint(OrbitPalette.forest)
                .disabled(problemDescription.isEmpty || isGeneratingHint)

                if !generatedHint.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your Hint")
                            .font(.headline)
                            .foregroundStyle(OrbitPalette.ink)

                        Text(generatedHint)
                            .font(.body)
                            .foregroundStyle(OrbitPalette.ink)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(OrbitPalette.forestLight, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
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
        .background(OrbitPalette.paper)
    }

    private func showHint(for topic: String?) {
        problemDescription = topic ?? ""
        generatedHint = ""
        showHintModal = true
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

    private func dayCount(_ days: Int) -> String {
        "\(days) \(days == 1 ? "day" : "days")"
    }

    private static func formatTime(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

private struct StudySessionRow: View {
    let session: StudySession
    let onFocus: () -> Void
    let onHint: () -> Void
    let onDelete: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 9) {
                Image(systemName: "book.closed")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(OrbitPalette.forest)
                    .frame(width: 30, height: 30)
                    .background(OrbitPalette.forestLight, in: RoundedRectangle(cornerRadius: 9, style: .continuous))

                Text(session.topic ?? "Study session")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(OrbitPalette.ink)
                    .lineLimit(1)

                Spacer(minLength: 4)

                Text(formattedDate)
                    .font(.system(size: 10))
                    .foregroundStyle(OrbitPalette.muted)

                Menu {
                    Button("Delete session", systemImage: "trash", role: .destructive, action: onDelete)
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(OrbitPalette.ink)
                        .frame(width: 24, height: 28)
                        .contentShape(Rectangle())
                }
                .menuStyle(.borderlessButton)
                .accessibilityLabel("More options for \(session.topic ?? "study session")")
            }

            HStack(spacing: 8) {
                Button(action: onFocus) {
                    Label("Focus", systemImage: "play.fill")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(OrbitPalette.forest)
                        .padding(.horizontal, 9)
                        .frame(height: 27)
                        .background(.white.opacity(0.55), in: RoundedRectangle(cornerRadius: 9, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 9, style: .continuous)
                                .strokeBorder(OrbitPalette.line, lineWidth: 1)
                        }
                }
                .buttonStyle(.plain)
                .orbitPointerCursor()
                .accessibilityLabel("Focus on \(session.topic ?? "study session")")

                Button(action: onHint) {
                    Label("Hint", systemImage: "lightbulb")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(OrbitPalette.forest)
                        .padding(.horizontal, 3)
                        .frame(height: 27)
                }
                .buttonStyle(.plain)
                .orbitPointerCursor()

                Spacer(minLength: 0)

                if let urlString = session.leetcode_problem_url,
                   let url = URL(string: urlString) {
                    Link(destination: url) {
                        HStack(spacing: 3) {
                            Text("LeetCode")
                                .lineLimit(1)
                            Image(systemName: "arrow.up.right")
                                .font(.system(size: 8, weight: .medium))
                        }
                        .font(.system(size: 10))
                        .foregroundStyle(OrbitPalette.muted)
                    }
                }
            }
            .padding(.leading, 39)
        }
        .padding(.vertical, 8)
    }

    private var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"

        guard let date = formatter.date(from: session.date) else { return session.date }
        return date.formatted(.dateTime.month(.abbreviated).day())
    }
}
