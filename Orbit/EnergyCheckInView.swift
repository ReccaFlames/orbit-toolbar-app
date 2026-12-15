//
//  EnergyCheckInView.swift
//  Orbit
//

import SwiftUI

struct EnergyCheckInView: View {
    @Binding var selectedLevel: String
    let onSubmit: () -> Void
    var onClose: (() -> Void)? = nil
    var errorMessage: String? = nil

    @State private var hoveredLevel: String?
    @State private var isCloseHovered = false
    @State private var isSubmitHovered = false

    private let energyLevels = [
        EnergyLevel(id: "LOW", symbol: "leaf", title: "Low", duration: 10, description: "Review a familiar topic"),
        EnergyLevel(id: "MEDIUM", symbol: "sun.max", title: "Medium", duration: 25, description: "Practice one problem"),
        EnergyLevel(id: "HIGH", symbol: "bolt.fill", title: "High", duration: 45, description: "Solve a problem and test edge cases")
    ]

    private var selectedEnergyLevel: EnergyLevel {
        energyLevels.first(where: { $0.id == selectedLevel }) ?? energyLevels[1]
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Text("Check-in")
                        .font(.system(size: 18, weight: .semibold, design: .rounded))
                        .foregroundStyle(OrbitPalette.ink)

                    Spacer()

                    if let onClose {
                        Button(action: onClose) {
                            Image(systemName: "xmark")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(OrbitPalette.muted)
                                .frame(width: 28, height: 28)
                                .background(
                                    isCloseHovered ? OrbitPalette.forestLight : .clear,
                                    in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                                )
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .onHover { isCloseHovered = $0 }
                        .orbitPointerCursor()
                        .accessibilityLabel("Close check-in")
                    }
                }
                .frame(height: 28)

                Text("How’s your energy?")
                    .font(.system(size: 17, weight: .semibold, design: .rounded))
                    .foregroundStyle(OrbitPalette.ink)
                    .padding(.top, 13)

                Text("Choose a pace for your next session.")
                    .font(.system(size: 11))
                    .foregroundStyle(OrbitPalette.muted)
                    .padding(.top, 4)

                if let errorMessage {
                    Text(errorMessage)
                        .font(.system(size: 11))
                        .foregroundStyle(.red)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 8)
                }

                VStack(spacing: 8) {
                    ForEach(energyLevels) { level in
                        energyLevelRow(level)
                    }
                }
                .padding(.top, errorMessage == nil ? 27 : 14)

                Button(action: onSubmit) {
                    HStack(spacing: 7) {
                        Image(systemName: "checkmark")
                            .font(.system(size: 11, weight: .semibold))
                        Text("Set \(selectedEnergyLevel.title.lowercased()) energy")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
                    .background(
                        OrbitPalette.forest.opacity(isSubmitHovered ? 0.88 : 1),
                        in: RoundedRectangle(cornerRadius: 9, style: .continuous)
                    )
                }
                .buttonStyle(.plain)
                .onHover { isSubmitHovered = $0 }
                .orbitPointerCursor()
                .padding(.top, 54)
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 14)
        }
        .background(OrbitPalette.paper)
    }

    private func energyLevelRow(_ level: EnergyLevel) -> some View {
        let isSelected = selectedLevel == level.id
        let isHovered = hoveredLevel == level.id

        return Button {
            selectedLevel = level.id
        } label: {
            HStack(spacing: 10) {
                Image(systemName: level.symbol)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(OrbitPalette.forest)
                    .frame(width: 28, height: 28)
                    .background(OrbitPalette.forestLight, in: RoundedRectangle(cornerRadius: 8, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text("\(level.title) · \(level.duration) min")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(OrbitPalette.ink)
                    Text(level.description)
                        .font(.system(size: 10))
                        .foregroundStyle(OrbitPalette.muted)
                }

                Spacer(minLength: 4)

                if isSelected {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(OrbitPalette.forest)
                }
            }
            .padding(.horizontal, 11)
            .frame(maxWidth: .infinity, minHeight: 58)
            .background(
                rowBackground(isSelected: isSelected, isHovered: isHovered),
                in: RoundedRectangle(cornerRadius: 11, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .strokeBorder(
                        isSelected ? OrbitPalette.forest : (isHovered ? OrbitPalette.forest.opacity(0.5) : OrbitPalette.line),
                        lineWidth: 1
                    )
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hoveredLevel = $0 ? level.id : nil }
        .orbitPointerCursor()
        .animation(.easeOut(duration: 0.12), value: isHovered)
        .accessibilityIdentifier("energy-level-\(level.id.lowercased())")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private func rowBackground(isSelected: Bool, isHovered: Bool) -> Color {
        if isSelected {
            return isHovered ? OrbitPalette.forestLight.opacity(0.86) : OrbitPalette.forestLight
        }
        if isHovered {
            return OrbitPalette.forestLight.opacity(0.5)
        }
        return .white
    }
}

private struct EnergyLevel: Identifiable {
    let id: String
    let symbol: String
    let title: String
    let duration: Int
    let description: String
}
