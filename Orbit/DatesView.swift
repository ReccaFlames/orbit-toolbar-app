//
//  DatesView.swift
//  Orbit
//

import SwiftUI
#if os(macOS)
import AppKit
#elseif canImport(UIKit)
import UIKit
#endif

private enum DatesPlannerMode {
    case ideas
    case message
}

struct DatesView: View {
    let energyLevel: String
    let onEditPreferences: () -> Void

    @State private var dateIdeas: [DateIdea] = []
    @State private var isGeneratingDates = false
    @State private var draftedText = ""
    @State private var isDraftingText = false
    @State private var selectedVibe = "Sweet & Thoughtful"
    @State private var selectedMode = DatesPlannerMode.ideas

    private let vibes = [
        "Sweet & Thoughtful",
        "Funny & Playful",
        "Looking forward to the weekend",
        "Cozy Night In"
    ]

    var body: some View {
        VStack(spacing: 0) {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 0) {
                    header
                    modePicker
                        .padding(.top, 12)

                    if selectedMode == .ideas {
                        dateIdeasSection
                            .padding(.top, 14)
                    } else {
                        draftMessageSection
                            .padding(.top, 20)
                    }
                }
                .padding(.horizontal, 22)
                .padding(.top, 13)
                .padding(.bottom, 16)
            }

            primaryAction
                .padding(.horizontal, 22)
                .padding(.top, 7)
                .padding(.bottom, 12)
        }
        .background(OrbitPalette.paper)
    }

    private var header: some View {
        HStack {
            Text("Weekend planner")
                .font(.system(size: 24, weight: .bold, design: .serif))
                .tracking(-0.5)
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
    }

    private var modePicker: some View {
        HStack(spacing: 3) {
            modeButton("Date ideas", mode: .ideas)
            modeButton("Message", mode: .message)
        }
        .padding(3)
        .background(
            OrbitPalette.forestLight.opacity(0.55),
            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .strokeBorder(OrbitPalette.line.opacity(0.7), lineWidth: 1)
        }
    }

    private var dateIdeasSection: some View {
        VStack(alignment: .leading, spacing: 0) {
            weekendCard

            preferencesSection
                .padding(.top, 22)

            Button {
                selectedMode = .message
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "pencil")
                        .font(.system(size: 11, weight: .medium))
                    Text("Draft a message")
                        .font(.system(size: 12, weight: .semibold))
                    Image(systemName: "chevron.right")
                        .font(.system(size: 9, weight: .semibold))
                }
                .foregroundStyle(OrbitPalette.forest)
                .frame(height: 36)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .orbitPointerCursor()
            .padding(.top, 5)

            if !dateIdeas.isEmpty {
                VStack(spacing: 10) {
                    ForEach(dateIdeas) { idea in
                        DateIdeaCard(idea: idea)
                    }
                }
                .padding(.top, 10)
            }
        }
    }

    private var weekendCard: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 5) {
                Text("This weekend")
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(OrbitPalette.ink)
                Text("Use a saved preference to plan time together.")
                    .font(.system(size: 11))
                    .foregroundStyle(OrbitPalette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)

            Image(systemName: "heart")
                .font(.system(size: 27, weight: .regular))
                .foregroundStyle(OrbitPalette.forest.opacity(0.82))
                .accessibilityHidden(true)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 13)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(OrbitPalette.forestLight, in: RoundedRectangle(cornerRadius: 13, style: .continuous))
    }

    private var preferencesSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("SAVED PREFERENCES")
                    .font(.system(size: 10, weight: .bold, design: .rounded))
                    .tracking(1.5)
                    .foregroundStyle(OrbitPalette.forest)

                Spacer()

                Button(action: onEditPreferences) {
                    Image(systemName: "pencil")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(OrbitPalette.ink)
                        .frame(width: 26, height: 26)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .orbitPointerCursor()
                .accessibilityLabel("Add or update a preference in Capture")
            }

            Text("Captured notes personalize your suggestions.")
                .font(.system(size: 11))
                .foregroundStyle(OrbitPalette.muted)

            Rectangle()
                .fill(OrbitPalette.line)
                .frame(height: 1)
                .padding(.top, 3)
        }
    }

    private var draftMessageSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 5) {
                Text("Draft a thoughtful message")
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .foregroundStyle(OrbitPalette.ink)
                Text("Choose a tone to shape your message.")
                    .font(.system(size: 11))
                    .foregroundStyle(OrbitPalette.muted)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(vibes, id: \.self) { vibe in
                        Button {
                            selectedVibe = vibe
                        } label: {
                            Text(vibe)
                                .font(.system(size: 10, weight: .medium))
                                .padding(.horizontal, 11)
                                .padding(.vertical, 7)
                                .foregroundStyle(selectedVibe == vibe ? OrbitPalette.forest : OrbitPalette.ink)
                                .background(
                                    selectedVibe == vibe ? OrbitPalette.forestLight : .white.opacity(0.65),
                                    in: Capsule()
                                )
                                .overlay {
                                    Capsule()
                                        .strokeBorder(
                                            selectedVibe == vibe ? OrbitPalette.forest.opacity(0.35) : OrbitPalette.line,
                                            lineWidth: 1
                                        )
                                }
                        }
                        .buttonStyle(.plain)
                        .orbitPointerCursor()
                    }
                }
            }

            if !draftedText.isEmpty {
                VStack(alignment: .leading, spacing: 10) {
                    Text(draftedText)
                        .font(.system(size: 12))
                        .foregroundStyle(OrbitPalette.ink)
                        .padding(12)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.white.opacity(0.72), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                        .overlay {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .strokeBorder(OrbitPalette.line, lineWidth: 1)
                        }

                    Button(action: copyToClipboard) {
                        Label("Copy to Clipboard", systemImage: "doc.on.doc")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(OrbitPalette.forest)
                    }
                    .buttonStyle(.plain)
                    .orbitPointerCursor()
                }
            }
        }
    }

    private var primaryAction: some View {
        Button {
            if selectedMode == .ideas {
                generateDates()
            } else {
                generateTextDraft()
            }
        } label: {
            HStack(spacing: 8) {
                if selectedMode == .ideas ? isGeneratingDates : isDraftingText {
                    ProgressView()
                        .controlSize(.small)
                        .tint(.white)
                } else {
                    Image(systemName: selectedMode == .ideas ? "sparkle" : "pencil")
                        .font(.system(size: 13, weight: .medium))
                }

                Text(actionTitle)
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 38)
            .background(OrbitPalette.forest, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
        .orbitPointerCursor()
        .disabled(selectedMode == .ideas ? isGeneratingDates : isDraftingText)
    }

    private var actionTitle: String {
        if selectedMode == .ideas {
            return isGeneratingDates ? "Finding date ideas..." : "Suggest three dates"
        }
        return isDraftingText ? "Drafting..." : "Generate message"
    }

    private func modeButton(_ title: String, mode: DatesPlannerMode) -> some View {
        let isSelected = selectedMode == mode
        return Button {
            withAnimation(.easeOut(duration: 0.14)) {
                selectedMode = mode
            }
        } label: {
            Text(title)
                .font(.system(size: 11, weight: isSelected ? .semibold : .medium))
                .foregroundStyle(isSelected ? .white : OrbitPalette.muted)
                .frame(maxWidth: .infinity, minHeight: 28)
                .background {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 7, style: .continuous)
                            .fill(OrbitPalette.forest)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .orbitPointerCursor()
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func generateDates() {
        isGeneratingDates = true
        dateIdeas = []

        Task {
            do {
                dateIdeas = try await APIClient.shared.generateDateIdeas()
            } catch {
                print("Failed to generate dates: \(error)")
            }
            isGeneratingDates = false
        }
    }

    private func generateTextDraft() {
        isDraftingText = true
        draftedText = ""

        Task {
            do {
                draftedText = try await APIClient.shared.draftText(vibe: selectedVibe)
            } catch {
                print("Failed to draft text: \(error)")
                draftedText = "Sorry, couldn't reach the AI. Try again in a moment."
            }
            isDraftingText = false
        }
    }

    private func copyToClipboard() {
        #if os(macOS)
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(draftedText, forType: .string)
        #elseif canImport(UIKit)
        UIPasteboard.general.string = draftedText
        #endif
    }
}

private struct DateIdeaCard: View {
    let idea: DateIdea

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(idea.title)
                    .font(.system(size: 13, weight: .semibold, design: .rounded))
                    .foregroundStyle(OrbitPalette.ink)
                Spacer(minLength: 8)
                Text(idea.vibe)
                    .font(.system(size: 9, weight: .medium))
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .foregroundStyle(OrbitPalette.forest)
                    .background(OrbitPalette.forestLight, in: Capsule())
            }

            Text(idea.description)
                .font(.system(size: 11))
                .foregroundStyle(OrbitPalette.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(.white.opacity(0.62), in: RoundedRectangle(cornerRadius: 11, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .strokeBorder(OrbitPalette.line, lineWidth: 1)
        }
    }
}
