import Foundation
import SwiftData

@Model
class SavedStory {
    @Attribute(.unique) var id: Int
    var title: String
    var author: String
    var url: String
    var score: Int
    var commentCount: Int
    var timePosted: Int
    var dateSaved: Date
    var personalNote: String
    var cachedCommentsData: Data?
    
    init(id: Int, title: String, author: String, url: String, score: Int, commentCount: Int, timePosted: Int) {
        self.id = id
        self.title = title
        self.author = author
        self.url = url
        self.score = score
        self.commentCount = commentCount
        self.personalNote = ""
        self.dateSaved = Date()
        self.timePosted = timePosted
    }
    
    var formattedTimePosted: String {
        let date = Date(timeIntervalSince1970: TimeInterval(timePosted))
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }
    
    var formattedDateSaved: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: dateSaved, relativeTo: Date())
    }
    
    var domain: String {
        guard let urlObj = URL(string: url), let host = urlObj.host else {
            return "news.ycombinator.com"
        }
        return host.replacingOccurrences(of: "www.", with: "")
    }
    
    var asHNStory: HNStory {
        HNStory(
            id: id,
            title: title,
            by: author,
            score: score,
            descendants: commentCount,
            url: url,
            time: timePosted,
            kids: nil,
            type: "story"
        )
    }
}
