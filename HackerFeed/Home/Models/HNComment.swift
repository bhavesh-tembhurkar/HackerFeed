import Foundation

struct HNComment: Codable, Identifiable, Sendable {
    let id: Int
    let by: String?
    let text: String?
    let time: Int?
    let kids: [Int]?
    let deleted: Bool?
    
    var formattedTime: String {
        guard let time = time else { return "" }
        let date = Date(timeIntervalSince1970: TimeInterval(time))
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
    
    // Quick helper to strip basic HTML since HN uses minimal HTML
    var cleanText: String {
        guard let text = text else { return "[deleted]" }
        let withLineBreaks = text.replacingOccurrences(of: "<p>", with: "\n\n")
            .replacingOccurrences(of: "<br>", with: "\n")
            .replacingOccurrences(of: "&#x2F;", with: "/")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "&lt;", with: "<")
            .replacingOccurrences(of: "&gt;", with: ">")
            .replacingOccurrences(of: "<i>", with: "")
            .replacingOccurrences(of: "</i>", with: "")
        
        // Remove remaining HTML tags
        return withLineBreaks.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression, range: nil)
    }
}

extension HNComment {
    static var placeholder: HNComment {
        HNComment(
            id: Int.random(in: 1...10000),
            by: "swift_dev",
            text: "This is a placeholder comment text that spans multiple lines to show how the skeleton loader will look in the user interface when it is loading.",
            time: Int(Date().timeIntervalSince1970),
            kids: [],
            deleted: false
        )
    }
}
