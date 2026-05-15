import Foundation

enum HNFeedType: String, CaseIterable {
    case top = "topstories"
    case new = "newstories"
    case best = "beststories"
    case ask = "askstories"
    case show = "showstories"
    case jobs = "jobstories"
    
    var title: String {
        switch self {
        case .top: return "Top Stories"
        case .new: return "New"
        case .best: return "Best"
        case .ask: return "Ask"
        case .show: return "Show"
        case .jobs: return "Jobs"
        }
    }
}

class HNService {
    static let shared = HNService()
    
    func fetchFeedIDs(type: HNFeedType = .top) async throws -> [Int] {
        print("🌐 [HNService] Fetching feed IDs for: \(type.rawValue)")
        let url = URL(string: "\(AppConfig.baseURL)/\(type.rawValue).json")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let ids = try JSONDecoder().decode([Int].self, from: data)
        return ids
    }
    
    func fetchStories(ids: [Int]) async throws -> [HNStory] {
        return try await withThrowingTaskGroup(of: HNStory?.self) { group in
            var stories: [HNStory] = []
            
            for id in ids {
                group.addTask {
                    return try await self.fetchStory(id: id)
                }
            }
            
            for try await story in group {
                if let story = story, story.type == "story" || story.type == "job" {
                    stories.append(story)
                }
            }
            
            // Sort stories back to original order based on IDs array
            stories.sort { a, b in
                let indexA = ids.firstIndex(of: a.id) ?? 0
                let indexB = ids.firstIndex(of: b.id) ?? 0
                return indexA < indexB
            }
            
            return stories
        }
    }
    
    func fetchStory(id: Int) async throws -> HNStory? {
        let url = URL(string: "\(AppConfig.baseURL)/item/\(id).json")!
        let (data, response) = try await URLSession.shared.data(from: url)
        
        guard let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
            print("⚠️ [HNService] Failed to fetch story ID: \(id)")
            return nil
        }
        
        do {
            let story = try JSONDecoder().decode(HNStory.self, from: data)
            print("✅ [HNService] Fetched story: \(story.title ?? "Unknown") (ID: \(id))")
            return story
        } catch {
            print("❌ [HNService] Error decoding story ID: \(id) - \(error.localizedDescription)")
            return nil
        }
    }
    
    func fetchComments(ids: [Int]) async -> [HNComment] {
        let currentBaseURL = AppConfig.baseURL // Capture outside the Sendable closure
        
        return await withTaskGroup(of: (Int, Data?).self) { group in
            var comments: [HNComment] = []
            
            for id in ids {
                group.addTask {
                    let url = URL(string: "\(currentBaseURL)/item/\(id).json")!
                    guard let (data, response) = try? await URLSession.shared.data(from: url),
                          let httpResponse = response as? HTTPURLResponse, httpResponse.statusCode == 200 else {
                        return (id, nil)
                    }
                    return (id, data)
                }
            }
            
            var results: [Int: HNComment] = [:]
            for await (id, data) in group {
                if let data = data, let comment = try? JSONDecoder().decode(HNComment.self, from: data) {
                    if comment.deleted != true {
                        results[id] = comment
                    }
                }
            }
            
            // Maintain original order
            for id in ids {
                if let comment = results[id] {
                    comments.append(comment)
                }
            }
            return comments
        }
    }
}
