//
//  SessionLengthPickerOverlay.swift
//  Orbit
//

import SwiftUI
#if os(macOS)
import AppKit
#endif

enum SessionLengthPickerAppearance {
    case light
    case dark

    var panelColor: Color {
        switch self {
        case .light:
            return .white
        case .dark:
            return Color(red: 0.16, green: 0.16, blue: 0.25)
        }
    }

    var textColor: Color {
        self == .light ? OrbitPalette.ink : .white
    }

    var secondaryColor: Color {
        self == .light ? OrbitPalette.muted : .white.opacity(0.68)
    }

    var selectionColor: Color {
        self == .light ? OrbitPalette.forestLight : Color(red: 0.23, green: 0.22, blue: 0.39)
    }

    var hoverColor: Color {
        self == .light ? OrbitPalette.forest.opacity(0.06) : .white.opacity(0.08)
    }

    var hoverBorderColor: Color {
        self == .light ? OrbitPalette.forest.opacity(0.2) : OrbitPalette.lavender.opacity(0.28)
    }

    var checkColor: Color {
        self == .light ? OrbitPalette.forest : OrbitPalette.lavender
    }

    var dimmingColor: Color {
        self == .light ? .black.opacity(0.2) : .black.opacity(0.35)
    }
}

struct SessionLengthPickerOverlay: View {
    let selectedMinutes: Int
    let appearance: SessionLengthPickerAppearance
    let onSelect: (Int) -> Void
    let onDismiss: () -> Void

    private let durations = [10, 15, 25, 45, 60]
    @State private var hoveredDuration: Int?
    @State private var isCloseHovered = false

    var body: some View {
        ZStack(alignment: .bottom) {
            Rectangle()
                .fill(.ultraThinMaterial)
                .overlay(appearance.dimmingColor)
                .contentShape(Rectangle())
                .onTapGesture(perform: onDismiss)

            pickerPanel
                .padding(.horizontal, 4)
                .padding(.bottom, 4)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityIdentifier("session-length-drawer")
    }

    private var pickerPanel: some View {
        VStack(spacing: 4) {
            HStack {
                Text("Session length")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(appearance.textColor)

                Spacer()

                Button(action: onDismiss) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(appearance.secondaryColor)
                        .frame(width: 28, height: 28)
                        .background(
                            isCloseHovered ? appearance.hoverColor : .clear,
                            in: RoundedRectangle(cornerRadius: 8, style: .continuous)
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .onHover { isCloseHovered = $0 }
                .orbitPointerCursor()
                .accessibilityLabel("Close session length")
            }
            .padding(.bottom, 2)

            ForEach(durations, id: \.self) { duration in
                durationRow(duration)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .background(
            appearance.panelColor,
            in: RoundedRectangle(cornerRadius: 16, style: .continuous)
        )
        .shadow(color: .black.opacity(0.18), radius: 16, y: 4)
    }

    private func durationRow(_ duration: Int) -> some View {
        let isSelected = duration == selectedMinutes
        let isHovered = hoveredDuration == duration

        return Button {
            onSelect(duration)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "timer")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(appearance.checkColor)

                Text("\(duration) minutes")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(appearance.textColor)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(appearance.checkColor)
                }
            }
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity, minHeight: 37)
            .background(
                isSelected ? appearance.selectionColor : (isHovered ? appearance.hoverColor : .clear),
                in: RoundedRectangle(cornerRadius: 8, style: .continuous)
            )
            .overlay {
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .strokeBorder(
                        isHovered && !isSelected ? appearance.hoverBorderColor : .clear,
                        lineWidth: 1
                    )
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { hoveredDuration = $0 ? duration : nil }
        .orbitPointerCursor()
        .animation(.easeOut(duration: 0.12), value: isHovered)
        .accessibilityIdentifier("session-length-option-\(duration)")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

private struct OrbitPointerCursorModifier: ViewModifier {
    @State private var isHovering = false

    func body(content: Content) -> some View {
        content
            .onHover { hovering in
                guard hovering != isHovering else { return }
                isHovering = hovering
                #if os(macOS)
                if hovering {
                    NSCursor.pointingHand.push()
                } else {
                    NSCursor.pop()
                }
                #endif
            }
            .onDisappear {
                guard isHovering else { return }
                isHovering = false
                #if os(macOS)
                NSCursor.pop()
                #endif
            }
    }
}

extension View {
    func orbitPointerCursor() -> some View {
        modifier(OrbitPointerCursorModifier())
    }
}
