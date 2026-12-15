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
    }

    private func submitBrainDump() {
        isLoading = true
        statusMessage = ""

        Task {
            do {
                try await onCapture(brainDumpText)
                brainDumpText = ""
                statusMessage = "✓ Processed successfully!"

                try? await Task.sleep(nanoseconds: 3_000_000_000)
                statusMessage = ""
            } catch {
                statusMessage = "✗ Error: \(error.localizedDescription)"
            }
            isLoading = false
        }
    }
}
