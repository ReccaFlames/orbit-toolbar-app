//
//  EnergyCheckInView.swift
//  Orbit
//

import SwiftUI

struct EnergyCheckInView: View {
    @Binding var selectedLevel: String
    let onSubmit: () -> Void

    private let energyLevels = [
        ("HIGH", "🔥", "High Energy", "Ready to tackle challenges"),
        ("MEDIUM", "😐", "Medium Energy", "Steady and focused"),
        ("LOW", "🔋", "Low Energy", "Need to take it easy")
    ]

    var body: some View {
        VStack(spacing: 24) {
            Text("How's your energy today?")
                .font(.title2)
                .bold()
                .padding(.top, 20)

            Text("Orbit will adjust your tasks based on how you're feeling.")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            VStack(spacing: 12) {
                ForEach(energyLevels, id: \.0) { level, emoji, title, subtitle in
                    Button {
                        selectedLevel = level
                    } label: {
                        HStack {
                            Text(emoji)
                                .font(.system(size: 32))

                            VStack(alignment: .leading, spacing: 2) {
                                Text(title)
                                    .font(.headline)
                                Text(subtitle)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }

                            Spacer()

                            if selectedLevel == level {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.blue)
                                    .font(.title2)
                            }
                        }
                        .padding()
                        .background(selectedLevel == level ? Color.blue.opacity(0.1) : Color.gray.opacity(0.05))
                        .cornerRadius(12)
                    }
                    .buttonStyle(.plain)
                }
            }

            Button(action: onSubmit) {
                Text("Start My Day")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(8)
            }
            .padding(.top, 8)

            Spacer()
        }
        .padding()
    }
}
