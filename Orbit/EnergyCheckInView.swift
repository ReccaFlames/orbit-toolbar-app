//
//  EnergyCheckInView.swift
//  Orbit
//

import SwiftUI

struct EnergyCheckInView: View {
    @Binding var selectedLevel: String
    let onSubmit: () -> Void

    private let energyLevels = [
        EnergyLevel(id: "HIGH", symbol: "flame.fill", title: "High Energy", subtitle: "Ready to tackle challenges", color: .orange),
        EnergyLevel(id: "MEDIUM", symbol: "sun.max.fill", title: "Medium Energy", subtitle: "Steady and focused", color: .blue),
        EnergyLevel(id: "LOW", symbol: "battery.25percent", title: "Low Energy", subtitle: "Need to take it easy", color: .purple)
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("How's your energy today?")
                    .font(.title2)
                    .bold()
                    .padding(.top, 8)

                Text("Orbit will adjust your tasks based on how you're feeling.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)

                VStack(spacing: 12) {
                    ForEach(energyLevels) { level in
                        let isSelected = selectedLevel == level.id

                        Button {
                            selectedLevel = level.id
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: level.symbol)
                                    .font(.system(size: 24, weight: .semibold))
                                    .foregroundStyle(level.color)
                                    .frame(width: 32)

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(level.title)
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                    Text(level.subtitle)
                                        .font(.subheadline)
                                        .foregroundStyle(.secondary)
                                }

                                Spacer(minLength: 8)

                                if isSelected {
                                    Image(systemName: "checkmark.circle.fill")
                                        .foregroundStyle(.blue)
                                        .font(.title3)
                                }
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(14)
                            .background(
                                isSelected ? Color.blue.opacity(0.1) : Color.primary.opacity(0.04),
                                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                            )
                            .overlay {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .strokeBorder(
                                        isSelected ? Color.blue.opacity(0.55) : Color.primary.opacity(0.08),
                                        lineWidth: 1
                                    )
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }

                Button(action: onSubmit) {
                    Text("Start My Day")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .padding(.top, 4)
            }
            .padding()
        }
    }
}

private struct EnergyLevel: Identifiable {
    let id: String
    let symbol: String
    let title: String
    let subtitle: String
    let color: Color
}
