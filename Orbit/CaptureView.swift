//
//  CaptureView.swift
//  Orbit
//

import SwiftUI
import AppKit

struct CaptureView: View {
    let onCapture: (String) async throws -> Void
    let onSaved: () -> Void
    let onClose: () -> Void
    let onFocus: () -> Void
    let onTasks: () -> Void
    let onStudy: () -> Void
    let onDates: () -> Void

    @State private var brainDumpText = ""
    @State private var isLoading = false
    @State private var statusMessage = ""
    @State private var hasCaptureError = false

    private let maximumCharacterCount = 850

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                Button(action: onClose) {
                    Image(systemName: "arrow.left")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(OrbitPalette.ink)
                        .frame(width: 30, height: 30)
                        .background(OrbitPalette.paper, in: RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Back")

                Text("Quick capture")
                    .font(.system(size: 18, weight: .semibold, design: .rounded))
                    .foregroundStyle(OrbitPalette.ink)

                Spacer()

                Image(systemName: "circle.dashed.inset.filled")
                    .font(.system(size: 19))
                    .foregroundStyle(OrbitPalette.blue)
            }
            .frame(height: 48)

            ZStack(alignment: .topLeading) {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(.white)
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .strokeBorder(OrbitPalette.blue.opacity(0.55), lineWidth: 1.2)

                CaptureTextEditor(text: $brainDumpText, maximumCharacterCount: maximumCharacterCount)
                    .padding(8)
                    .frame(height: 116)
                    .overlay(alignment: .topLeading) {
                        if brainDumpText.isEmpty {
                            Text("What’s on your mind?")
                                .font(.system(size: 15))
                                .foregroundStyle(OrbitPalette.muted.opacity(0.75))
                                .padding(.leading, 13)
                                .padding(.top, 8)
                                .allowsHitTesting(false)
                        }
                    }
                    .accessibilityLabel("Thoughts to capture")
            }
            .frame(height: 132)
            .padding(.top, 12)

            HStack(spacing: 6) {
                Image(systemName: "sparkles")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(OrbitPalette.blue)
                Text("Orbit will sort your thought after saving.")
                    .font(.system(size: 10))
                    .foregroundStyle(OrbitPalette.muted)
                Spacer()
                Text("\(brainDumpText.count)/\(maximumCharacterCount)")
                    .font(.system(size: 10, design: .monospaced))
                    .foregroundStyle(OrbitPalette.muted)
            }
            .padding(.top, 8)

            if !statusMessage.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: hasCaptureError ? "exclamationmark.circle.fill" : "checkmark.circle.fill")
                    Text(statusMessage)
                }
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(hasCaptureError ? .red : OrbitPalette.forest)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 9)
            }

            HStack {
                Text("QUICK ACTIONS")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .tracking(1.2)
                    .foregroundStyle(OrbitPalette.muted)
                Spacer()
                Text("⌥ 1–4")
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundStyle(OrbitPalette.muted.opacity(0.8))
            }
            .padding(.top, statusMessage.isEmpty ? 17 : 10)

            VStack(spacing: 0) {
                actionRow("timer", title: "Start focus", shortcut: "1", action: onFocus)
                actionRow("checkmark.circle", title: "Open tasks", shortcut: "2", action: onTasks)
                actionRow("book.closed", title: "Study sessions", shortcut: "3", action: onStudy)
                actionRow("heart", title: "Weekend planner", shortcut: "4", action: onDates)
            }
            .padding(.top, 4)

            Spacer(minLength: 4)

            HStack {
                HStack(spacing: 5) {
                    Circle()
                        .fill(OrbitPalette.forest.opacity(0.75))
                        .frame(width: 6, height: 6)
                    Text("Orbit inbox")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(OrbitPalette.muted)
                }
                Spacer()
                Button(action: submitBrainDump) {
                    HStack(spacing: 7) {
                        if isLoading {
                            ProgressView()
                                .controlSize(.small)
                                .tint(.white)
                        }
                        Text(isLoading ? "Saving…" : "Save thought")
                            .font(.system(size: 12, weight: .semibold))
                        Image(systemName: "arrow.turn.down.left")
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 12)
                    .frame(height: 34)
                    .background(OrbitPalette.blue, in: RoundedRectangle(cornerRadius: 9))
                }
                .buttonStyle(.plain)
                .disabled(isLoading || brainDumpText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.horizontal, 18)
            .frame(height: 48)
            .background(OrbitPalette.paper)
            .padding(.horizontal, -18)
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(OrbitPalette.line)
                    .frame(height: 1)
            }
        }
        .padding(.horizontal, 18)
        .background(Color(red: 0.96, green: 0.97, blue: 0.99))
    }

    private func actionRow(_ icon: String, title: String, shortcut: Character, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 9) {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(OrbitPalette.blue)
                    .frame(width: 22)
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(OrbitPalette.ink)
                Spacer()
                Text(verbatim: "⌥\(shortcut)")
                    .font(.system(size: 10, weight: .medium, design: .monospaced))
                    .foregroundStyle(OrbitPalette.muted)
            }
            .frame(height: 30)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .keyboardShortcut(KeyEquivalent(shortcut), modifiers: .option)
    }

    private func submitBrainDump() {
        let text = brainDumpText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isLoading else { return }

        isLoading = true
        statusMessage = ""
        hasCaptureError = false

        Task {
            do {
                try await onCapture(text)
                brainDumpText = ""
                statusMessage = "Saved. Returning to your session…"
                try? await Task.sleep(nanoseconds: 650_000_000)
                onSaved()
            } catch {
                statusMessage = "Couldn’t save: \(error.localizedDescription)"
                hasCaptureError = true
                isLoading = false
            }
        }
    }
}

private struct CaptureTextEditor: NSViewRepresentable {
    @Binding var text: String
    let maximumCharacterCount: Int

    fileprivate func makeCoordinator() -> Coordinator {
        Coordinator(text: $text, maximumCharacterCount: maximumCharacterCount)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSScrollView()
        scrollView.drawsBackground = false
        scrollView.borderType = .noBorder
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.autohidesScrollers = true
        scrollView.scrollerStyle = .overlay

        let textView = NSTextView()
        textView.drawsBackground = false
        textView.isRichText = false
        textView.isVerticallyResizable = true
        textView.isHorizontallyResizable = false
        textView.autoresizingMask = [.width]
        textView.minSize = NSSize(width: 0, height: 0)
        textView.maxSize = NSSize(
            width: CGFloat.greatestFiniteMagnitude,
            height: CGFloat.greatestFiniteMagnitude
        )
        textView.textContainerInset = NSSize(width: 5, height: 0)
        textView.textContainer?.containerSize = NSSize(
            width: CGFloat.greatestFiniteMagnitude,
            height: CGFloat.greatestFiniteMagnitude
        )
        textView.textContainer?.widthTracksTextView = true
        textView.font = .systemFont(ofSize: 15)
        textView.textColor = NSColor(OrbitPalette.ink)
        textView.string = text
        textView.delegate = context.coordinator
        scrollView.documentView = textView
        scrollView.verticalScroller = CaptureVerticalScroller()

        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.text = $text
        context.coordinator.maximumCharacterCount = maximumCharacterCount

        guard let textView = scrollView.documentView as? NSTextView else {
            preconditionFailure("CaptureTextEditor must contain an NSTextView")
        }

        if textView.string != text {
            textView.string = text
        }
    }

    fileprivate final class Coordinator: NSObject, NSTextViewDelegate {
        var text: Binding<String>
        var maximumCharacterCount: Int

        init(text: Binding<String>, maximumCharacterCount: Int) {
            self.text = text
            self.maximumCharacterCount = maximumCharacterCount
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }

            let currentText = textView.string
            let limitedText = String(currentText.prefix(maximumCharacterCount))
            if limitedText != currentText {
                let selection = textView.selectedRange()
                textView.string = limitedText
                let end = (limitedText as NSString).length
                textView.setSelectedRange(NSRange(location: min(selection.location, end), length: 0))
            }
            text.wrappedValue = limitedText
        }
    }
}

private final class CaptureVerticalScroller: NSScroller {
    override func drawKnob() {
        let knob = rect(for: .knob).insetBy(dx: 1.5, dy: 1.5)
        guard !knob.isEmpty else { return }

        NSColor(calibratedRed: 0.35, green: 0.40, blue: 0.36, alpha: 0.65).setFill()
        NSBezierPath(roundedRect: knob, xRadius: knob.width / 2, yRadius: knob.width / 2).fill()
    }
}
