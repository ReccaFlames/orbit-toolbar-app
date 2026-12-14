//
//  APIClient.swift
//  Orbit
//
//  Created by Paweł Jóźwik on 12/12/2026.
//

import Foundation

struct InboxItem: Codable, Identifiable {
    let id: Int
    let raw_text: String
    let created_at: String
    let processed: Bool
}

struct UserTask: Codable, Identifiable {
    let id: Int
    var title: String
    var category: String
    var is_completed: Bool
    var due_date: String?
    let created_at: String
}

struct StudySession: Codable, Identifiable {
    let id: Int
    let date: String
    let topic: String?
    let leetcode_problem_url: String?
    let notes: String?
    let streak_count: Int
    let created_at: String
}

struct StreakInfo: Codable {
    let current_streak: Int
    let longest_streak: Int
    let total_sessions: Int
}

struct DateIdea: Codable, Identifiable {
    var id: String { title }
    let title: String
    let description: String
    let vibe: String
}

struct DateIdeasResponse: Codable {
    let ideas: [DateIdea]
}

struct TextDraftRequest: Codable {
    let vibe: String
}

struct TextDraftResponse: Codable {
    let drafted_text: String
}

struct EnergyLogRequest: Codable {
    let level: String
    let date: String?
    let notes: String?
}

struct EnergyLogResponse: Codable, Identifiable {
    let id: Int
    let date: String
    let level: String
    let notes: String?
    let created_at: String
}

struct HintRequest: Codable {
    let problem_description: String
}

struct HintResponse: Codable {
    let hint: String
}

struct EnhancedStreakInfo: Codable {
    let current_streak: Int
    let longest_streak: Int
    let total_sessions: Int
    let studied_today: Bool
    let daily_goal_minutes: Int
    let goal_description: String
}

class APIClient {
    static let shared = APIClient()
    private let baseURL = "http://127.0.0.1:8000"
    
    // Create inbox item (brain dump)
    func createInboxItem(text: String) async throws -> InboxItem {
        let url = URL(string: "\(baseURL)/api/inbox")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: String] = ["raw_text": text]
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, _) = try await URLSession.shared.data(for: request)
        return try JSONDecoder().decode(InboxItem.self, from: data)
    }
    
    // Get all tasks
    func getTasks() async throws -> [UserTask] {
        let url = URL(string: "\(baseURL)/api/tasks")!
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode([UserTask].self, from: data)
    }
    
    // Get study sessions
    func getStudySessions() async throws -> [StudySession] {
        let url = URL(string: "\(baseURL)/api/study")!
        let (data, response) = try await URLSession.shared.data(from: url)
        
        // Check if we got a successful response
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        guard httpResponse.statusCode == 200 else {
            // Backend returned an error (likely HTML error page)
            let errorText = String(data: data, encoding: .utf8) ?? "Unknown error"
            print("Backend error (status \(httpResponse.statusCode)): \(errorText.prefix(200))")
            throw URLError(.badServerResponse)
        }
        
        return try JSONDecoder().decode([StudySession].self, from: data)
    }
    
    func updateTask(id: Int, isCompleted: Bool) async throws {
        let url = URL(string: "\(baseURL)/api/tasks/\(id)")!
        var request = URLRequest(url: url)
        request.httpMethod = "PATCH"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = ["is_completed": isCompleted]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        
        _ = try await URLSession.shared.data(for: request)
    }

    func deleteTask(id: Int) async throws {
        let url = URL(string: "\(baseURL)/api/tasks/\(id)")!
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        
        _ = try await URLSession.shared.data(for: request)
    }
    
    func deleteStudySession(id: Int) async throws {
        let url = URL(string: "\(baseURL)/api/study/\(id)")!
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        
        _ = try await URLSession.shared.data(for: request)
    }

    func getStreak() async throws -> StreakInfo {
        let url = URL(string: "\(baseURL)/api/study/streak")!
        let (data, _) = try await URLSession.shared.data(from: url)
        return try JSONDecoder().decode(StreakInfo.self, from: data)
    }
    
    func generateDateIdeas() async throws -> [DateIdea] {
        let url = URL(string: "\(baseURL)/api/date-ideas/generate")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        
        request.timeoutInterval = 120.0
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        let decoded = try JSONDecoder().decode(DateIdeasResponse.self, from: data)
        return decoded.ideas
    }
    
    func draftText(vibe: String) async throws -> String {
        let url = URL(string: "\(baseURL)/api/text-draft")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30.0
        
        let body = TextDraftRequest(vibe: vibe)
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        let decoded = try JSONDecoder().decode(TextDraftResponse.self, from: data)
        return decoded.drafted_text
    }
    
    func logEnergy(level: String, notes: String? = nil) async throws -> EnergyLogResponse {
        let url = URL(string: "\(baseURL)/api/energy")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body = EnergyLogRequest(level: level, date: nil, notes: notes)
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 201 else {
            throw URLError(.badServerResponse)
        }
        
        return try JSONDecoder().decode(EnergyLogResponse.self, from: data)
    }
    
    func getTodayEnergy() async throws -> EnergyLogResponse? {
        let url = URL(string: "\(baseURL)/api/energy/today")!
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        
        // 204 No Content means no energy logged yet today
        if httpResponse.statusCode == 204 || data.isEmpty {
            return nil
        }
        
        guard httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        return try JSONDecoder().decode(EnergyLogResponse.self, from: data)
    }
    
    func getTasks(energyLevel: String? = nil) async throws -> [UserTask] {
        var urlString = "\(baseURL)/api/tasks"
        if let level = energyLevel {
            urlString += "?energy_level=\(level)"
        }
        
        let url = URL(string: urlString)!
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        return try JSONDecoder().decode([UserTask].self, from: data)
    }
    
    func getStudySessions(energyLevel: String? = nil) async throws -> [StudySession] {
        var urlString = "\(baseURL)/api/study"
        if let level = energyLevel {
            urlString += "?energy_level=\(level)"
        }
        
        let url = URL(string: urlString)!
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        return try JSONDecoder().decode([StudySession].self, from: data)
    }
    
    func getStudyHint(problemDescription: String) async throws -> String {
        let url = URL(string: "\(baseURL)/api/study/hint")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30.0
        
        let body = HintRequest(problem_description: problemDescription)
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        let decoded = try JSONDecoder().decode(HintResponse.self, from: data)
        return decoded.hint
    }

    func getEnhancedStreak() async throws -> EnhancedStreakInfo {
        let url = URL(string: "\(baseURL)/api/study/streak")!
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            throw URLError(.badServerResponse)
        }
        
        return try JSONDecoder().decode(EnhancedStreakInfo.self, from: data)
    }
}
