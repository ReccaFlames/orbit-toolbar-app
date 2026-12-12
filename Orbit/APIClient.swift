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
        let (data, _) = try await URLSession.shared.data(from: url)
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
}
