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

struct DatesView: View {
    @State private var dateIdeas: [DateIdea] = []
    @State private var isGeneratingDates = false
    @State private var draftedText = ""
    @State private var isDraftingText = false
    @State private var selectedVibe = "Sweet & Thoughtful"
    @State private var selectedMode = 0

    private let vibes = [
        "Sweet & Thoughtful",
        "Funny & Playful",
        "Looking forward to the weekend",
        "Cozy Night In"
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("Weekend Planner")
                    .font(.title2)
                    .bold()

                HStack(spacing: 3) {
                    modeButton("Date ideas", index: 0)
                    modeButton("Message", index: 1)
                }
                .padding(3)
                .background(Color.primary.opacity(0.06), in: RoundedRectangle(cornerRadius: 9))

                if selectedMode == 0 {
                    dateIdeasSection
                } else {
                    draftMessageSection
                }
            }
            .padding()
        }
    }

    private var dateIdeasSection: some View {
        VStack(spacing: 16) {
            Text("Generate thoughtful date ideas based on her preferences.")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            Button(action: generateDates) {
                HStack {
                    if isGeneratingDates {
                        ProgressView()
                            .scaleEffect(0.8)
                    }
                    Text(isGeneratingDates ? "Consulting the AI..." : "Generate 3 Date Ideas")
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.borderedProminent)
            .tint(.pink)
            .controlSize(.large)
            .disabled(isGeneratingDates)

            if dateIdeas.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "heart.text.square")
                        .font(.system(size: 30))
                        .foregroundStyle(.pink.opacity(0.75))
                    Text("Add a preference in Capture first\n(e.g., 'Loves sushi' or 'Cozy nights in')")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
            } else {
                LazyVStack(spacing: 12) {
                    ForEach(dateIdeas) { idea in
                        DateIdeaCard(idea: idea)
                    }
                }
            }
        }
    }

    private func modeButton(_ title: String, index: Int) -> some View {
        let isSelected = selectedMode == index
        return Button {
            selectedMode = index
        } label: {
            Text(title)
                .font(.system(size: 11, weight: isSelected ? .semibold : .medium))
                .foregroundStyle(isSelected ? Color.primary : Color.secondary)
                .frame(maxWidth: .infinity, minHeight: 28)
                .background(
                    isSelected ? Color.white : Color.clear,
                    in: RoundedRectangle(cornerRadius: 6)
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var draftMessageSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Draft a Proactive Message")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(vibes, id: \.self) { vibe in
                        Button {
                            selectedVibe = vibe
                        } label: {
                            Text(vibe)
                                .font(.caption)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .foregroundStyle(selectedVibe == vibe ? Color.pink : Color.primary)
                                .background(
                                    selectedVibe == vibe ? Color.pink.opacity(0.12) : Color.primary.opacity(0.04),
                                    in: Capsule()
                                )
                                .overlay {
                                    Capsule()
                                        .strokeBorder(
                                            selectedVibe == vibe ? Color.pink.opacity(0.6) : Color.clear,
                                            lineWidth: 1
                                        )
                                }
                                .contentShape(Capsule())
                        }
                    }
                }
            }
            .padding(.bottom, 8)

            Button(action: generateTextDraft) {
                HStack {
                    if isDraftingText {
                        ProgressView()
                            .scaleEffect(0.8)
                    }
                    Text(isDraftingText ? "Drafting..." : "Generate Message")
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(isDraftingText)

            if !draftedText.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text(draftedText)
                        .font(.body)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            Color.primary.opacity(0.05),
                            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                        )

                    Button(action: copyToClipboard) {
                        HStack {
                            Image(systemName: "doc.on.doc")
                            Text("Copy to Clipboard")
                        }
                        .font(.caption)
                    }
                    .buttonStyle(.bordered)
                    .tint(.blue)
                }
                .padding(.top, 4)
            }
        }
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
            HStack {
                Text(idea.title)
                    .font(.headline)
                Spacer()
                Text(idea.vibe)
                    .font(.caption2)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .foregroundStyle(.pink)
                    .background(Color.pink.opacity(0.12), in: RoundedRectangle(cornerRadius: 6))
            }

            Text(idea.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .background(
            Color.primary.opacity(0.05),
            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
        )
    }
}
