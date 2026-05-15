import SwiftUI
import SwiftData

struct StoryCardView: View {
    let story: HNStory
    let index: Int
    
    @Environment(\.modelContext) private var modelContext
    @Query private var savedStories: [SavedStory]
    
    @ObservedObject private var readManager = ReadStoryManager.shared
    
    var isSaved: Bool {
        savedStories.contains(where: { $0.id == story.id })
    }
    
    let rankColors: [Color] = [.orange, .orange, .orange, .blue, .purple, .green, .pink, .yellow, .cyan, .mint]
    
    var rankColor: Color {
        rankColors[(index - 1) % rankColors.count]
    }
    
    var body: some View {
        HStack(spacing: 16) {
            // Rank and Score
            VStack(spacing: 8) {
                Text("\(index)")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(rankColor)
                
                Image(systemName: "arrowtriangle.up.fill")
                    .font(.system(size: 10))
                    .foregroundColor(rankColor)
                
                Text("\(story.score ?? 0)")
                    .font(.caption)
                    .foregroundColor(rankColor)
            }
            .frame(width: 40)
            
            // Content
            VStack(alignment: .leading, spacing: 8) {
                Text(story.title ?? "Unknown Title")
                    .font(.subheadline)
                    .fontWeight(readManager.isRead(story.id) ? .regular : .semibold)
                    .foregroundColor(readManager.isRead(story.id) ? .secondary : .primary)
                    .lineLimit(2)
                
                HStack(spacing: 4) {
                    Image(systemName: "globe")
                        .font(.system(size: 10))
                        .foregroundColor(.gray)
                    Text(story.domain)
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
                
                HStack {
                    Text("by \(story.by ?? "unknown")")
                        .font(.caption2)
                        .foregroundColor(.gray)
                    
                    Text("•")
                        .font(.caption2)
                        .foregroundColor(.gray)
                    
                    Text(story.formattedTime)
                        .font(.caption2)
                        .foregroundColor(.gray)
                    
                    Spacer()
                    
                    HStack(spacing: 4) {
                        Image(systemName: "text.bubble")
                            .font(.system(size: 10))
                        Text("\(story.descendants ?? 0)")
                            .font(.caption2)
                    }
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(UIColor.secondarySystemBackground))
                    .cornerRadius(8)
                }
            }
            
            // Save Button
            VStack {
                Button(action: {
                    if isSaved {
                        HapticManager.shared.playImpact(style: .medium)
                        if let saved = savedStories.first(where: { $0.id == story.id }) {
                            modelContext.delete(saved)
                        }
                    } else {
                        HapticManager.shared.playSuccess()
                        let saved = SavedStory(
                            id: story.id,
                            title: story.title ?? "Unknown Title",
                            author: story.by ?? "unknown",
                            url: story.url ?? "",
                            score: story.score ?? 0,
                            commentCount: story.descendants ?? 0,
                            timePosted: story.time ?? 0
                        )
                        modelContext.insert(saved)
                    }
                }) {
                    Image(systemName: isSaved ? "bookmark.fill" : "bookmark")
                        .foregroundColor(isSaved ? .orange : .gray)
                        .font(.system(size: 18))
                }
                Spacer()
            }
        }
        .padding(12)
        .background(Color(UIColor.systemBackground))
        .cornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color(UIColor.separator), lineWidth: 1)
        )
        .overlay(
            // Left color accent border
            HStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(rankColor)
                    .frame(width: 4)
                Spacer()
            }
        )
    }
}
