//
//  ContentView.swift
//  Orbit
//
//  Created by Paweł Jóźwik on 12/12/2026.
//

import SwiftUI

struct ContentView: View {
    @State private var brainDumpText = ""
    @State private var tasks: [UserTask] = [] // Changed to UserTask
    @State private var studySessions: [StudySession] = []
    @State private var isLoading = false
    @State private var statusMessage = ""
    @State private var streakInfo: EnhancedStreakInfo?  // Changed from StreakInfo
    @State private var dateIdeas: [DateIdea] = []
    @State private var isGeneratingDates = false
    @State private var draftedText: String = ""
    @State private var isDraftingText = false
    @State private var selectedVibe: String = "Sweet & Thoughtful"
    @State private var todayEnergy: EnergyLogResponse?
    @State private var showEnergyCheckIn = false
    @State private var selectedEnergyLevel = "MEDIUM"
    @State private var showHintModal = false
    @State private var problemDescription = ""
    @State private var generatedHint = ""
    @State private var isGeneratingHint = false
    
    let vibes = ["Sweet & Thoughtful", "Funny & Playful", "Looking forward to the weekend", "Cozy Night In"]
    
    var body: some View {
        TabView {
            if showEnergyCheckIn && todayEnergy == nil {
                EnergyCheckInView(
                    selectedLevel: $selectedEnergyLevel,
                    onSubmit: {
                        Task {
                            try? await APIClient.shared.logEnergy(level: selectedEnergyLevel)
                            todayEnergy = try? await APIClient.shared.getTodayEnergy()
                            showEnergyCheckIn = false
                            await loadData()
                        }
                    }
                )
                .tabItem {
                    Label("Check-In", systemImage: "bolt.fill")
                }
            }
            // Brain Dump Tab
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
            .tabItem {
                Label("Capture", systemImage: "brain")
            }
            
            // Tasks Tab
            VStack(spacing: 0) {
                Text("Tasks")
                    .font(.title2)
                    .bold()
                    .padding(.bottom, 8)
                
                if tasks.isEmpty {
                    // Encouraging Empty State
                    VStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.green.opacity(0.7))
                        Text("All caught up!")
                            .font(.headline)
                            .foregroundColor(.primary)
                        Text("Enjoy your evening with your wife 🍷")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(tasks) { task in
                            HStack {
                                // Native macOS Checkbox Toggle
                                Toggle(isOn: Binding(
                                    get: { task.is_completed },
                                    set: { newValue in
                                        Task {
                                            // 1. Optimistic UI update
                                            if let index = tasks.firstIndex(where: { $0.id == task.id }) {
                                                tasks[index].is_completed = newValue
                                            }
                                            // 2. Sync with backend
                                            try? await APIClient.shared.updateTask(id: task.id, isCompleted: newValue)
                                        }
                                    }
                                )) {
                                    EmptyView() // We only want the checkbox, no text label from the Toggle itself
                                }
                                .toggleStyle(.checkbox)
                                .disabled(task.is_completed) // Optional: disable toggling back if you want strict completion
                                
                                VStack(alignment: .leading) {
                                    Text(task.title)
                                        .font(.body)
                                        .strikethrough(task.is_completed, color: .secondary)
                                        .foregroundColor(task.is_completed ? .secondary : .primary)
                                    Text(task.category)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer()
                            }
                            .padding(.vertical, 4)
                        }
                        .onDelete(perform: deleteTask) // Enables swipe-to-delete
                    }
                    .listStyle(.plain) // Removes the default macOS list background for a cleaner look
                }
            }
            .padding()
            .tabItem {
                Label("Tasks", systemImage: "checklist")
            }
            
            // Study Tab
            VStack(spacing: 0) {
                Text("Study Sessions")
                    .font(.title2)
                    .bold()
                    .padding(.bottom, 8)
                
                if studySessions.isEmpty {
                    // Encouraging Empty State
                    VStack(spacing: 12) {
                        Image(systemName: "book.closed")
                            .font(.system(size: 40))
                            .foregroundColor(.blue.opacity(0.7))
                        Text("No study sessions yet")
                            .font(.headline)
                            .foregroundColor(.primary)
                        Text("Start with just 10 minutes today!\nYour future self will thank you 💪")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    // Streak Display
                    VStack(spacing: 12) {
                        // Streak badges
                        HStack(spacing: 16) {
                            StreakBadge(
                                icon: "flame.fill",
                                value: streakInfo?.current_streak ?? 0,
                                label: "Current",
                                color: .orange
                            )
                            StreakBadge(
                                icon: "trophy.fill",
                                value: streakInfo?.longest_streak ?? 0,
                                label: "Best",
                                color: .yellow
                            )
                            StreakBadge(
                                icon: "calendar",
                                value: streakInfo?.total_sessions ?? 0,
                                label: "Total",
                                color: .blue
                            )
                        }
                        
                        // Daily goal indicator
                        if let streak = streakInfo {
                            HStack {
                                Image(systemName: streak.studied_today ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(streak.studied_today ? .green : .secondary)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(streak.studied_today ? "Today's goal completed!" : "Today's goal: \(streak.daily_goal_minutes) min")
                                        .font(.caption)
                                        .fontWeight(streak.studied_today ? .semibold : .regular)
                                    Text(streak.goal_description)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                            }
                            .padding(12)
                            .background(streak.studied_today ? Color.green.opacity(0.1) : Color.gray.opacity(0.05))
                            .cornerRadius(8)
                        }
                        
                        // "I'm Stuck" button
                        Button(action: { showHintModal = true }) {
                            HStack {
                                Image(systemName: "lightbulb.fill")
                                Text("I'm Stuck - Give Me a Hint")
                            }
                            .font(.caption)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.orange)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                        }
                    }
                    .padding(.bottom, 12)
                    
                    List {
                        ForEach(studySessions) { session in
                            VStack(alignment: .leading, spacing: 6) {
                                // Topic header
                                HStack {
                                    Image(systemName: "book.fill")
                                        .foregroundColor(.blue)
                                    Text(session.topic ?? "Study Session")
                                        .font(.headline)
                                    Spacer()
                                }
                                
                                // Date
                                Text(formatDate(session.date))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                // LeetCode link if available
                                if let urlString = session.leetcode_problem_url,
                                   let url = URL(string: urlString) {
                                    Link(destination: url) {
                                        HStack(spacing: 4) {
                                            Image(systemName: "link")
                                            Text("View LeetCode Problem")
                                        }
                                        .font(.caption)
                                    }
                                }
                            }
                            .padding(.vertical, 4)
                        }
                        .onDelete(perform: deleteStudySession)
                    }
                    .listStyle(.plain)
                }
            }
            .padding()
            .sheet(isPresented: $showHintModal) {
                VStack(spacing: 16) {
                    Text("Stuck on a Problem?")
                        .font(.title2)
                        .bold()
                    
                    Text("Paste the problem description and get a Socratic hint (not the solution!).")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    TextEditor(text: $problemDescription)
                        .frame(height: 150)
                        .border(Color.gray.opacity(0.3), width: 1)
                        .cornerRadius(8)
                    
                    Button(action: generateHint) {
                        HStack {
                            if isGeneratingHint {
                                ProgressView()
                                    .scaleEffect(0.8)
                            }
                            Text(isGeneratingHint ? "Thinking..." : "Get Hint")
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.orange)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                    .disabled(problemDescription.isEmpty || isGeneratingHint)
                    
                    if !generatedHint.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("💡 Your Hint:")
                                .font(.headline)
                            
                            Text(generatedHint)
                                .font(.body)
                                .padding()
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color.orange.opacity(0.1))
                                .cornerRadius(8)
                        }
                    }
                    
                    Spacer()
                    
                    Button("Close") {
                        showHintModal = false
                        problemDescription = ""
                        generatedHint = ""
                    }
                    .foregroundColor(.secondary)
                }
                .padding()
                .frame(width: 400, height: 500)
            }
            .tabItem {
                Label("Study", systemImage: "book")
            }
            
            // Dates Tab (The Connection Protocol)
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
                    
                    Divider().padding(.vertical, 8)
                                    
                                    Text("Draft a Proactive Message")
                                        .font(.headline)
                                        .frame(maxWidth: .infinity, alignment: .leading)
                                    
                                    // Vibe Selector
                                    ScrollView(.horizontal, showsIndicators: false) {
                                        HStack(spacing: 8) {
                                            ForEach(vibes, id: \.self) { vibe in
                                                Button(action: { selectedVibe = vibe }) {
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
                                    
                                    // Draft Button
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
                                    
                                    // Drafted Text Display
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
                
                Spacer()
            }
            .padding()
            .tabItem {
                Label("Dates", systemImage: "heart.fill")
            }
        }
        .frame(width: 380, height: 500)
        .onAppear {
            Task {
                await checkEnergyStatus()
                await loadData()
            }
        }
    }
    
    func submitBrainDump() {
        isLoading = true
        statusMessage = ""
        
        Task { // Now this correctly refers to Swift concurrency Task
            do {
                _ = try await APIClient.shared.createInboxItem(text: brainDumpText)
                brainDumpText = ""
                statusMessage = "✓ Processed successfully!"
                await loadData()
                
                // Clear message after 3 seconds
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                statusMessage = ""
            } catch {
                statusMessage = "✗ Error: \(error.localizedDescription)"
            }
            isLoading = false
        }
    }
    
    func loadData() async {
        do {
            // Pass energy level to filter tasks
            let energyLevel = todayEnergy?.level
            tasks = try await APIClient.shared.getTasks(energyLevel: energyLevel)
            studySessions = try await APIClient.shared.getStudySessions(energyLevel: energyLevel)
            await loadStreak()
        } catch {
            print("Failed to load data: \(error)")
        }
    }
    
    func deleteTask(at offsets: IndexSet) {
        // 1. Get the tasks to delete
        let tasksToDelete = offsets.map { tasks[$0] }
        
        // 2. Remove them from the local UI immediately (optimistic update)
        tasks.remove(atOffsets: offsets)
        
        // 3. Delete them from the backend asynchronously
        Task {
            for task in tasksToDelete {
                try? await APIClient.shared.deleteTask(id: task.id)
            }
        }
    }
    
    func formatDate(_ dateString: String) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        
        guard let date = formatter.date(from: dateString) else { return dateString }
        
        let calendar = Calendar.current
        if calendar.isDateInToday(date) {
            return "Today"
        } else if calendar.isDateInYesterday(date) {
            return "Yesterday"
        } else {
            formatter.dateStyle = .medium
            return formatter.string(from: date)
        }
    }
    
    func deleteStudySession(at offsets: IndexSet) {
        let sessionsToDelete = offsets.map { studySessions[$0] }
        studySessions.remove(atOffsets: offsets)
        
        Task {
            for session in sessionsToDelete {
                try? await APIClient.shared.deleteStudySession(id: session.id)
            }
            await loadStreak()
        }
    }
    
    func generateDates() {
        isGeneratingDates = true
        dateIdeas = [] // Clear old ideas
        
        Task {
            do {
                dateIdeas = try await APIClient.shared.generateDateIdeas()
            } catch {
                print("Failed to generate dates: \(error)")
                // Optional: Show an alert here
            }
            isGeneratingDates = false
        }
    }
    
    func generateTextDraft() {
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
        
    func copyToClipboard() {
        #if os(macOS)
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        pasteboard.setString(draftedText, forType: .string)
        #else
        UIPasteboard.general.string = draftedText
        #endif
        
        // Optional: You could add a quick "Copied!" toast here, but the native macOS copy sound is usually enough feedback.
    }
    
    func checkEnergyStatus() async {
        if let energy = try? await APIClient.shared.getTodayEnergy() {
            todayEnergy = energy
            showEnergyCheckIn = false
        } else {
            showEnergyCheckIn = true
        }
    }
    
    func generateHint() {
        isGeneratingHint = true
        generatedHint = ""
        
        Task {
            do {
                generatedHint = try await APIClient.shared.getStudyHint(problemDescription: problemDescription)
            } catch {
                print("Failed to generate hint: \(error)")
                generatedHint = "Sorry, couldn't reach the AI. Try again in a moment."
            }
            isGeneratingHint = false
        }
    }
    
    func loadStreak() async {
        do {
            streakInfo = try await APIClient.shared.getEnhancedStreak()
        } catch {
            print("Failed to load streak: \(error)")
        }
    }
}

struct StreakBadge: View {
    let icon: String
    let value: Int
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            Text("\(value)")
                .font(.title3)
                .bold()
            Text(label)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }
}

struct DateIdeaCard: View {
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
                .fixedSize(horizontal: false, vertical: true) // Allows text to wrap
        }
        .padding()
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
    }
}

struct EnergyCheckInView: View {
    @Binding var selectedLevel: String
    let onSubmit: () -> Void
    
    let energyLevels = [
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
                    Button(action: { selectedLevel = level }) {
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
