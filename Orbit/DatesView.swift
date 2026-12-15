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

    private let vibes = [
        "Sweet & Thoughtful",
        "Funny & Playful",
        "Looking forward to the weekend",
        "Cozy Night In"
    ]

    var body: some View {
        VStack(spacing: 16) {
            Text("Weekend Planner")
                .font(.title2)
                .bold()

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
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.pink.opacity(0.8))
                .foregroundColor(.white)
                .cornerRadius(8)
            }
            .disabled(isGeneratingDates)

            if dateIdeas.isEmpty && !isGeneratingDates {
                Spacer()
                VStack(spacing: 8) {
                    Image(systemName: "heart.text.square")
                        .font(.system(size: 30))
                        .foregroundColor(.pink.opacity(0.6))
                    Text("Brain dump her preferences first!\n(e.g., 'Wife loves sushi', 'Wife likes cozy nights')")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                Spacer()
            } else {
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(dateIdeas) { idea in
                            DateIdeaCard(idea: idea)
                        }
                    }
                    .padding(.horizontal, 4)
                }

                Divider()
                    .padding(.vertical, 8)

                draftMessageSection
            }

            Spacer()
        }
        .padding()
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
                                .background(selectedVibe == vibe ? Color.pink : Color.gray.opacity(0.2))
                                .foregroundColor(selectedVibe == vibe ? .white : .primary)
                                .cornerRadius(20)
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
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(8)
            }
            .disabled(isDraftingText)

            if !draftedText.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text(draftedText)
                        .font(.body)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)

                    Button(action: copyToClipboard) {
                        HStack {
                            Image(systemName: "doc.on.doc")
                            Text("Copy to Clipboard")
                        }
                        .font(.caption)
                        .foregroundColor(.blue)
                    }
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
                    .background(Color.pink.opacity(0.15))
                    .foregroundColor(.pink)
                    .cornerRadius(6)
            }

            Text(idea.description)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
    }
}
