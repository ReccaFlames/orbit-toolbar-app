//
//  CaptureView.swift
//  Orbit
//

import SwiftUI

struct CaptureView: View {
    let onCapture: (String) async throws -> Void

    @State private var brainDumpText = ""
    @State private var isLoading = false
    @State private var statusMessage = ""
    @State private var hasCaptureError = false

    var body: some View {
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
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .disabled(brainDumpText.isEmpty || isLoading)

            if !statusMessage.isEmpty {
                Text(statusMessage)
                    .font(.caption)
                    .foregroundStyle(hasCaptureError ? .red : .green)
            }

            Spacer()
        }
        .padding()
    }

    private func submitBrainDump() {
        isLoading = true
        statusMessage = ""
        hasCaptureError = false

        Task {
            do {
                try await onCapture(brainDumpText)
                brainDumpText = ""
                statusMessage = "✓ Processed successfully!"

                try? await Task.sleep(nanoseconds: 3_000_000_000)
                statusMessage = ""
            } catch {
                statusMessage = "✗ Error: \(error.localizedDescription)"
                hasCaptureError = true
            }
            isLoading = false
        }
    }
}
