import SwiftUI

enum OrbitPalette {
    static let paper = Color(red: 0.99, green: 0.98, blue: 0.95)
    static let forest = Color(red: 0.13, green: 0.33, blue: 0.20)
    static let forestLight = Color(red: 0.90, green: 0.94, blue: 0.88)
    static let ink = Color(red: 0.09, green: 0.16, blue: 0.13)
    static let muted = Color(red: 0.35, green: 0.40, blue: 0.36)
    static let line = Color(red: 0.88, green: 0.89, blue: 0.84)
    static let night = Color(red: 0.07, green: 0.07, blue: 0.14)
    static let lavender = Color(red: 0.71, green: 0.68, blue: 1.0)
    static let blue = Color(red: 0.08, green: 0.33, blue: 0.87)
}

struct OrbitTabBar: View {
    let selected: OrbitDestination
    let onSelect: (OrbitDestination) -> Void

    @State private var hoveredTab: OrbitDestination?

    var body: some View {
        HStack(spacing: 2) {
            tab(.today, icon: "calendar", title: "Today")
            tab(.capture, icon: "plus.square", title: "Capture")
            tab(.tasks, icon: "checkmark.circle", title: "Tasks")
            tab(.study, icon: "book.closed", title: "Study")
            tab(.dates, icon: "heart", title: "Dates")
        }
        .padding(.horizontal, 7)
        .frame(height: 56)
        .background(OrbitPalette.paper)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(OrbitPalette.line)
                .frame(height: 1)
        }
    }

    private func tab(_ destination: OrbitDestination, icon: String, title: String) -> some View {
        let isSelected = selected == destination
        let isHovered = hoveredTab == destination
        return Button {
            onSelect(destination)
        } label: {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: isSelected ? .semibold : .regular))
                Text(title)
                    .font(.system(size: 10, weight: isSelected ? .semibold : .regular))
            }
            .foregroundStyle(isSelected || isHovered ? OrbitPalette.forest : OrbitPalette.muted)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(isSelected ? OrbitPalette.forestLight : (isHovered ? OrbitPalette.forestLight.opacity(0.6) : .clear))
                    .padding(.horizontal, 2)
                    .padding(.vertical, 4)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .onHover { isHovering in
            withAnimation(.easeOut(duration: 0.14)) {
                if isHovering {
                    hoveredTab = destination
                } else if hoveredTab == destination {
                    hoveredTab = nil
                }
            }
        }
        .orbitPointerCursor()
        .accessibilityLabel(title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

struct TodayView: View {
    let tasks: [UserTask]
    let studySessions: [StudySession]
    let energyLevel: String
    let energyError: String?
    let focusTitle: String
    let focusCategory: String
    let focusDurationMinutes: Int
    let focusRemainingSeconds: Int
    let hasActiveFocus: Bool
    let onEnergy: () -> Void
    let onSelectFocus: (String, String) -> Void
    let onShowDurationPicker: () -> Void
    let onStartFocus: () -> Void
    let onOpenTasks: () -> Void
    let onAddTask: () -> Void
    let onTaskCompletion: (Int, Bool) -> Void

    @State private var isDurationPickerHovered = false
    @State private var isEnergyChipHovered = false

    private var openTasks: [UserTask] {
        tasks.filter { !$0.is_completed }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                hero

                VStack(alignment: .leading, spacing: 0) {
                    if let energyError {
                        Text(energyError)
                            .font(.system(size: 10))
                            .foregroundStyle(.red)
                            .padding(.bottom, 8)
                    }

                    Text(hasActiveFocus ? "IN PROGRESS" : "UP NEXT")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .tracking(1.3)
                        .foregroundStyle(OrbitPalette.forest)

                    Menu {
                        if !studySessions.isEmpty {
                            Section("Study") {
                                ForEach(studySessions) { session in
                                    if let topic = session.topic, !topic.isEmpty {
                                        Button(topic) {
                                            onSelectFocus(topic, "Study")
                                        }
                                    }
                                }
                            }
                        }

                        if !openTasks.isEmpty {
                            Section("Tasks") {
                                ForEach(openTasks) { task in
                                    Button(task.title) {
                                        onSelectFocus(task.title, task.category)
                                    }
                                }
                            }
                        }
                    } label: {
                        HStack(spacing: 10) {
                            Text(focusTitle)
                                .font(.system(size: 20, weight: .semibold, design: .rounded))
                                .foregroundStyle(OrbitPalette.ink)
                                .lineLimit(1)
                            Spacer(minLength: 4)
                            HStack(spacing: 4) {
                                Image(systemName: focusCategory == "Study" ? "book.closed" : "checkmark.circle")
                                    .font(.system(size: 12, weight: .medium))
                                Text(focusCategory)
                                    .font(.system(size: 11, weight: .medium))
                                Image(systemName: "chevron.down")
                                    .font(.system(size: 9, weight: .semibold))
                            }
                            .foregroundStyle(OrbitPalette.forest)
                        }
                        .padding(.vertical, 7)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(hasActiveFocus)
                    .accessibilityLabel("Choose a focus topic, currently \(focusTitle)")

                    HStack(spacing: 0) {
                        Button(action: onStartFocus) {
                            HStack(spacing: 8) {
                                Image(systemName: hasActiveFocus ? "arrow.uturn.backward" : "play.fill")
                                    .font(.system(size: 12, weight: .semibold))
                                Text(hasActiveFocus
                                     ? "Back to focus · \(Self.formatTime(focusRemainingSeconds))"
                                     : "Start focus · \(focusDurationMinutes) min")
                                    .font(.system(size: 13, weight: .semibold))
                                Spacer(minLength: 0)
                            }
                            .foregroundStyle(.white)
                            .padding(.horizontal, 13)
                            .frame(maxWidth: .infinity, minHeight: 40)
                            .background(OrbitPalette.forest)
                        }
                        .buttonStyle(.plain)

                        Button(action: onShowDurationPicker) {
                            Image(systemName: "chevron.down")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundStyle(.white)
                                .frame(width: 42, height: 40)
                                .background(OrbitPalette.forest.opacity(isDurationPickerHovered ? 0.72 : 0.88))
                        }
                        .buttonStyle(.plain)
                        .onHover { isDurationPickerHovered = $0 }
                        .orbitPointerCursor()
                        .accessibilityLabel("Session length, \(focusDurationMinutes) minutes")
                        .accessibilityIdentifier("session-length-picker")
                    }
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .padding(.top, 2)

                    Rectangle()
                        .fill(OrbitPalette.line)
                        .frame(height: 1)
                        .padding(.vertical, 11)

                    HStack {
                        Button(action: onOpenTasks) {
                            Text("Tasks")
                                .font(.system(size: 16, weight: .semibold, design: .rounded))
                                .foregroundStyle(OrbitPalette.ink)
                        }
                        .buttonStyle(.plain)

                        Spacer()

                        Button(action: onAddTask) {
                            Image(systemName: "plus")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(OrbitPalette.forest)
                                .frame(width: 28, height: 28)
                                .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Capture a task")
                    }

                    if openTasks.isEmpty {
                        Text("You’re all caught up.")
                            .font(.system(size: 12))
                            .foregroundStyle(OrbitPalette.muted)
                            .padding(.vertical, 10)
                    } else {
                        ForEach(Array(openTasks.prefix(2))) { task in
                            HStack(spacing: 9) {
                                Button {
                                    onTaskCompletion(task.id, true)
                                } label: {
                                    Image(systemName: "circle")
                                        .font(.system(size: 16, weight: .regular))
                                        .foregroundStyle(OrbitPalette.forest)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Complete \(task.title)")

                                Text(task.title)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundStyle(OrbitPalette.ink)
                                    .lineLimit(1)
                                Spacer(minLength: 0)
                                Text(task.category)
                                    .font(.system(size: 10))
                                    .foregroundStyle(OrbitPalette.muted)
                            }
                            .frame(height: 31)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 13)
                .padding(.bottom, 8)
            }
        }
        .background(OrbitPalette.paper)
    }

    private var hero: some View {
        ZStack(alignment: .topLeading) {
            DaylightArtwork()
            VStack(alignment: .leading, spacing: 4) {
                Text(Date.now.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()))
                    .font(.system(size: 12, weight: .medium))
                Text("Today")
                    .font(.system(size: 40, weight: .bold, design: .serif))
                    .tracking(-1.5)
                Button(action: onEnergy) {
                    HStack(spacing: 5) {
                        Image(systemName: energySymbol)
                            .font(.system(size: 10, weight: .semibold))
                        Text("Energy · \(energyName)")
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(OrbitPalette.forest)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(.white.opacity(isEnergyChipHovered ? 1 : 0.86), in: Capsule())
                    .overlay {
                        Capsule()
                            .strokeBorder(
                                isEnergyChipHovered ? OrbitPalette.forest.opacity(0.2) : .clear,
                                lineWidth: 1
                            )
                    }
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .onHover { isEnergyChipHovered = $0 }
                .orbitPointerCursor()
                .accessibilityLabel("Change energy level, currently \(energyName)")
            }
            .foregroundStyle(Color(red: 0.09, green: 0.22, blue: 0.14))
            .padding(.leading, 20)
            .padding(.top, 15)
        }
        .frame(height: 160)
        .clipped()
    }

    private var energyName: String {
        switch energyLevel.uppercased() {
        case "HIGH": return "High"
        case "LOW": return "Low"
        default: return "Medium"
        }
    }

    private var energySymbol: String {
        switch energyLevel.uppercased() {
        case "HIGH": return "flame.fill"
        case "LOW": return "leaf.fill"
        default: return "sun.max.fill"
        }
    }

    private static func formatTime(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

private struct DaylightArtwork: View {
    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                LinearGradient(
                    colors: [
                        Color(red: 0.98, green: 0.91, blue: 0.78),
                        Color(red: 0.89, green: 0.91, blue: 0.79)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.95, green: 0.62, blue: 0.36), Color(red: 0.99, green: 0.83, blue: 0.59)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(width: 46, height: 46)
                    .position(x: proxy.size.width * 0.76, y: 39)

                HillShape(heights: [0.64, 0.60, 0.67, 0.50, 0.55, 0.37, 0.33, 0.53])
                    .fill(Color(red: 0.82, green: 0.84, blue: 0.70))
                HillShape(heights: [0.76, 0.70, 0.72, 0.59, 0.66, 0.51, 0.56, 0.44])
                    .fill(Color(red: 0.63, green: 0.72, blue: 0.57))
                HillShape(heights: [0.83, 0.79, 0.86, 0.75, 0.70, 0.77, 0.64, 0.59])
                    .fill(Color(red: 0.36, green: 0.52, blue: 0.38))

                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(0..<9, id: \.self) { index in
                        PineTree()
                            .fill(index.isMultiple(of: 2)
                                  ? Color(red: 0.15, green: 0.32, blue: 0.22)
                                  : Color(red: 0.24, green: 0.41, blue: 0.27))
                            .frame(width: CGFloat(12 + (index % 3) * 3), height: CGFloat(30 + (index % 4) * 8))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
                .padding(.trailing, 10)
                .padding(.bottom, -3)
            }
        }
    }
}

private struct HillShape: Shape {
    let heights: [CGFloat]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        guard let first = heights.first else { return path }
        path.move(to: CGPoint(x: 0, y: rect.height * first))
        for (index, height) in heights.enumerated().dropFirst() {
            let x = rect.width * CGFloat(index) / CGFloat(heights.count - 1)
            path.addLine(to: CGPoint(x: x, y: rect.height * height))
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.closeSubpath()
        return path
    }
}

private struct PineTree: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.midX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY * 0.78))
        path.addLine(to: CGPoint(x: rect.width * 0.65, y: rect.maxY * 0.78))
        path.addLine(to: CGPoint(x: rect.width * 0.88, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.width * 0.12, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.width * 0.35, y: rect.maxY * 0.78))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY * 0.78))
        path.closeSubpath()
        return path
    }
}

struct FocusTimerView: View {
    let title: String
    let category: String
    let durationMinutes: Int
    let remainingSeconds: Int
    let isRunning: Bool
    let isActive: Bool
    let isComplete: Bool
    let tasks: [UserTask]
    let studySessions: [StudySession]
    let onShowDurationPicker: () -> Void
    let onToggle: () -> Void
    let onStart: () -> Void
    let onEnd: () -> Void
    let onSelectFocus: (String, String) -> Void
    let onCapture: () -> Void
    let onTools: () -> Void

    @State private var pendingFocus: FocusOption?
    @State private var showsSwitchConfirmation = false
    @State private var showsEndConfirmation = false
    @State private var isDurationPickerHovered = false

    var body: some View {
        VStack(spacing: 0) {
            header

            if isComplete {
                completion
            } else {
                timerContent
            }
        }
        .padding(.horizontal, 18)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            RadialGradient(
                colors: [Color(red: 0.15, green: 0.15, blue: 0.29), OrbitPalette.night],
                center: .topLeading,
                startRadius: 4,
                endRadius: 390
            )
        )
        .foregroundStyle(.white)
        .confirmationDialog("Switch focus?", isPresented: $showsSwitchConfirmation, titleVisibility: .visible) {
            Button("Start new session") {
                if let pendingFocus {
                    onSelectFocus(pendingFocus.title, pendingFocus.category)
                    onStart()
                }
            }
            Button("Keep current session", role: .cancel) {
                pendingFocus = nil
            }
        } message: {
            if let pendingFocus {
                Text("Start a fresh session on \(pendingFocus.title), or keep the current timer.")
            }
        }
        .confirmationDialog("End this session?", isPresented: $showsEndConfirmation, titleVisibility: .visible) {
            Button("End session", role: .destructive, action: onEnd)
            Button("Keep going", role: .cancel) {}
        } message: {
            Text("You have \(Self.formatTime(remainingSeconds)) left. Your task will stay on the list.")
        }
    }

    private var header: some View {
        HStack(spacing: 8) {
            Image(systemName: "circle.dashed.inset.filled")
                .font(.system(size: 21, weight: .regular))
                .foregroundStyle(OrbitPalette.lavender)
            Text("Orbit")
                .font(.system(size: 19, weight: .semibold, design: .rounded))
            Spacer()
            Button(action: onTools) {
                Image(systemName: "square.grid.2x2")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.white.opacity(0.88))
                    .frame(width: 32, height: 32)
                    .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 9))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("All tools")
        }
        .frame(height: 54)
    }

    private var timerContent: some View {
        VStack(spacing: 0) {
            FocusProgressRing(
                remainingSeconds: isActive ? remainingSeconds : durationMinutes * 60,
                totalSeconds: max(1, durationMinutes * 60),
                status: isRunning ? "REMAINING" : (isActive ? "PAUSED" : "MINUTES")
            )
            .frame(height: 225)

            Menu {
                if !studySessions.isEmpty {
                    Section("Study") {
                        ForEach(studySessions) { session in
                            if let topic = session.topic, !topic.isEmpty {
                                focusButton(title: topic, category: "Study")
                            }
                        }
                    }
                }
                if !tasks.isEmpty {
                    Section("Tasks") {
                        ForEach(tasks.filter { !$0.is_completed }) { task in
                            focusButton(title: task.title, category: task.category)
                        }
                    }
                }
            } label: {
                VStack(spacing: 3) {
                    Text(title)
                        .font(.system(size: 19, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    HStack(spacing: 5) {
                        Text(category)
                        Text("·")
                        Text("\(durationMinutes) min")
                        Image(systemName: "chevron.down")
                            .font(.system(size: 9, weight: .semibold))
                    }
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(OrbitPalette.lavender)
                }
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Focus on \(title), \(category), \(durationMinutes) minutes")
            .padding(.top, 2)
            .padding(.bottom, 13)

            HStack(spacing: 9) {
                Button(action: isActive ? onToggle : onStart) {
                    Label(
                        isRunning ? "Pause" : (isActive ? "Resume" : "Start focus"),
                        systemImage: isRunning ? "pause.fill" : "play.fill"
                    )
                    .font(.system(size: 13, weight: .semibold))
                    .frame(maxWidth: .infinity, minHeight: 40)
                    .background(
                        LinearGradient(
                            colors: [Color(red: 0.75, green: 0.72, blue: 1), OrbitPalette.lavender],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        in: RoundedRectangle(cornerRadius: 11, style: .continuous)
                    )
                    .foregroundStyle(OrbitPalette.night)
                }
                .buttonStyle(.plain)

                Button(action: onShowDurationPicker) {
                    Image(systemName: "timer")
                        .font(.system(size: 15, weight: .medium))
                        .frame(width: 43, height: 40)
                        .background(
                            .white.opacity(isDurationPickerHovered ? 0.17 : 0.09),
                            in: RoundedRectangle(cornerRadius: 11)
                        )
                }
                .buttonStyle(.plain)
                .onHover { isDurationPickerHovered = $0 }
                .orbitPointerCursor()
                .accessibilityLabel("Session length, \(durationMinutes) minutes")
                .accessibilityIdentifier("session-length-picker")

                if isActive {
                    Button {
                        showsEndConfirmation = true
                    } label: {
                        Image(systemName: "stop.fill")
                            .font(.system(size: 13, weight: .semibold))
                            .frame(width: 43, height: 40)
                            .background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 11))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("End session")
                }
            }
            .padding(.horizontal, 6)

            Spacer(minLength: 10)

            Button(action: onCapture) {
                HStack(spacing: 9) {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .medium))
                    Text("Save a thought…")
                        .font(.system(size: 12, weight: .medium))
                    Spacer()
                    Text("⇧⌘O")
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundStyle(.white.opacity(0.58))
                }
                .foregroundStyle(.white.opacity(0.82))
                .padding(.horizontal, 11)
                .frame(height: 36)
                .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 9))
                .overlay {
                    RoundedRectangle(cornerRadius: 9)
                        .strokeBorder(.white.opacity(0.1), lineWidth: 1)
                }
            }
            .buttonStyle(.plain)
            .padding(.bottom, 12)
        }
    }

    private var completion: some View {
        VStack(spacing: 12) {
            Spacer()
            Image(systemName: "checkmark.circle")
                .font(.system(size: 48, weight: .light))
                .foregroundStyle(OrbitPalette.lavender)
            Text("Time’s up")
                .font(.system(size: 25, weight: .semibold, design: .rounded))
            Text("\(durationMinutes) min · \(title)")
                .font(.system(size: 12))
                .foregroundStyle(.white.opacity(0.65))
            Spacer()
            HStack(spacing: 9) {
                Button("Done", action: onEnd)
                    .buttonStyle(FocusSecondaryButtonStyle())
                Button(action: onStart) {
                    Label("Focus again", systemImage: "play.fill")
                }
                .buttonStyle(FocusPrimaryButtonStyle())
            }
            .padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    @ViewBuilder
    private func focusButton(title: String, category: String) -> some View {
        Button(title) {
            let option = FocusOption(title: title, category: category)
            if isActive && (title != self.title || category != self.category) {
                pendingFocus = option
                showsSwitchConfirmation = true
            } else {
                onSelectFocus(title, category)
            }
        }
    }

    private static func formatTime(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

private struct FocusOption {
    let title: String
    let category: String
}

private struct FocusProgressRing: View {
    let remainingSeconds: Int
    let totalSeconds: Int
    let status: String

    private var progress: Double {
        min(max(Double(remainingSeconds) / Double(totalSeconds), 0), 1)
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.15), style: StrokeStyle(lineWidth: 1, dash: [1, 4]))
                .padding(9)
            Circle()
                .stroke(.white.opacity(0.12), lineWidth: 3)
                .padding(20)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    AngularGradient(
                        colors: [Color(red: 0.47, green: 0.89, blue: 0.98), OrbitPalette.lavender, Color(red: 0.47, green: 0.89, blue: 0.98)],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 5, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .padding(20)
            Circle()
                .fill(Color(red: 0.47, green: 0.89, blue: 0.98))
                .frame(width: 8, height: 8)
                .offset(y: -103)
                .rotationEffect(.degrees(360 * (1 - progress)))
            VStack(spacing: 3) {
                Text(Self.formatTime(remainingSeconds))
                    .font(.system(size: 47, weight: .light, design: .rounded))
                    .monospacedDigit()
                    .tracking(-2)
                Text(status)
                    .font(.system(size: 9, weight: .medium))
                    .tracking(2.4)
                    .foregroundStyle(.white.opacity(0.64))
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(Self.formatTime(remainingSeconds)) \(status.lowercased())")
    }

    private static func formatTime(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}

private struct FocusPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(OrbitPalette.night)
            .frame(maxWidth: .infinity, minHeight: 40)
            .background(OrbitPalette.lavender.opacity(configuration.isPressed ? 0.8 : 1), in: RoundedRectangle(cornerRadius: 10))
    }
}

private struct FocusSecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity, minHeight: 40)
            .background(.white.opacity(configuration.isPressed ? 0.15 : 0.08), in: RoundedRectangle(cornerRadius: 10))
    }
}

struct ToolsView: View {
    let hasActiveFocus: Bool
    let remainingSeconds: Int
    let energyLevel: String
    let tasksCount: Int
    let onSelect: (OrbitDestination) -> Void
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("All tools")
                    .font(.system(size: 19, weight: .semibold, design: .rounded))
                Spacer()
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(.white.opacity(0.76))
                        .frame(width: 30, height: 30)
                        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Back to focus")
            }
            .frame(height: 54)

            VStack(spacing: 3) {
                tool(.focus, icon: "timer", title: "Focus", detail: hasActiveFocus ? "\(Self.formatTime(remainingSeconds)) remaining" : "Choose a session", tint: OrbitPalette.lavender)
                tool(.energy, icon: "bolt.fill", title: "Check-in", detail: "\(energyLevel.capitalized) energy", tint: Color(red: 0.98, green: 0.75, blue: 0.42))
                tool(.capture, icon: "plus.square", title: "Quick capture", detail: "Save a thought", tint: Color(red: 0.42, green: 0.68, blue: 1))
                tool(.tasks, icon: "checkmark.circle", title: "Tasks", detail: "\(tasksCount) open", tint: Color(red: 0.57, green: 0.86, blue: 0.71))
                tool(.study, icon: "book.closed", title: "Study", detail: "Topics and hints", tint: Color(red: 0.68, green: 0.76, blue: 1))
                tool(.dates, icon: "heart", title: "Weekend planner", detail: "Date ideas and messages", tint: Color(red: 1, green: 0.55, blue: 0.73))
            }
            .padding(.top, 5)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 19)
        .background(OrbitPalette.night)
        .foregroundStyle(.white)
    }

    private func tool(_ destination: OrbitDestination, icon: String, title: String, detail: String, tint: Color) -> some View {
        Button {
            onSelect(destination)
        } label: {
            HStack(spacing: 11) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(tint)
                    .frame(width: 30, height: 30)
                    .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(.white)
                    Text(detail)
                        .font(.system(size: 10))
                        .foregroundStyle(.white.opacity(0.55))
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.4))
            }
            .padding(.horizontal, 7)
            .frame(height: 53)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private static func formatTime(_ seconds: Int) -> String {
        String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }
}
