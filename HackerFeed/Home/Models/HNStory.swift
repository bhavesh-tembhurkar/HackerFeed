import Foundation

struct HNStory: Codable, Identifiable, Sendable {
    let id: Int
    let title: String?
    let by: String?
    let score: Int?
    let descendants: Int?
    let url: String?
    let time: Int?
    let kids: [Int]?
    let type: String?
    
    // Helper to format time
    var formattedTime: String {
        guard let time = time else { return "" }
        let date = Date(timeIntervalSince1970: TimeInterval(time))
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
    
    // Helper to extract domain from url
    var domain: String {
        guard let urlString = url, let url = URL(string: urlString), let host = url.host else {
            return "news.ycombinator.com"
        }
        return host.replacingOccurrences(of: "www.", with: "")
    }
}

extension HNStory {
    static var placeholder: HNStory {
        HNStory(
            id: Int.random(in: 1...10000),
            title: "This is a placeholder title for the Hacker News story that might be two lines long",
            by: "apple_fan",
            score: 1234,
            descendants: 89,
            url: "https://developer.apple.com",
            time: Int(Date().timeIntervalSince1970),
            kids: [],
            type: "story"
        )
    }
}
