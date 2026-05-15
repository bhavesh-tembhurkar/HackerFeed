import Foundation
import Combine

class ReadStoryManager: ObservableObject {
    static let shared = ReadStoryManager()
    
    @Published var readStoryIDs: Set<Int> = []
    
    private let defaultsKey = "read_story_ids"
    
    init() {
        if let data = UserDefaults.standard.data(forKey: defaultsKey),
           let decoded = try? JSONDecoder().decode(Set<Int>.self, from: data) {
            self.readStoryIDs = decoded
        }
    }
    
    func markAsRead(_ id: Int) {
        readStoryIDs.insert(id)
        if let encoded = try? JSONEncoder().encode(readStoryIDs) {
            UserDefaults.standard.set(encoded, forKey: defaultsKey)
        }
    }
    
    func isRead(_ id: Int) -> Bool {
        return readStoryIDs.contains(id)
    }
}
