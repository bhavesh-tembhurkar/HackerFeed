import SwiftUI

struct CommentRowView: View {
    let comment: HNComment
    let depth: Int
    @State private var replies: [HNComment] = []
    @State private var isExpanded = true
    @State private var isLoadingReplies = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top, spacing: 12) {
                // Threading line
                if depth > 0 {
                    Rectangle()
                        .fill(Color.orange.opacity(0.5))
                        .frame(width: 2)
                        .padding(.top, 4)
                }
                
                VStack(alignment: .leading, spacing: 6) {
                    // Header
                    HStack {
                        Text(comment.by ?? "unknown")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.secondary)
                        Text(comment.formattedTime)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        Spacer()
                        Button(action: { isExpanded.toggle() }) {
                            Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    if isExpanded {
                        // Body
                        Text(comment.cleanText)
                            .font(.subheadline)
                            .foregroundColor(.primary)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        // Actions
                        HStack(spacing: 16) {
                            HStack(spacing: 4) {
                                Image(systemName: "arrowtriangle.up.fill")
                                Text("0") // HN API doesn't return comment scores for public API
                            }
                            .foregroundColor(.orange)
                            
                            if let kids = comment.kids, !kids.isEmpty {
                                Button(action: {
                                    if replies.isEmpty {
                                        Task {
                                            isLoadingReplies = true
                                            replies = await HNService.shared.fetchComments(ids: Array(kids.prefix(5)))
                                            isLoadingReplies = false
                                        }
                                    }
                                }) {
                                    HStack(spacing: 4) {
                                        Image(systemName: "arrow.turn.down.right")
                                        Text(replies.isEmpty ? "Load \(kids.count) replies" : "Reply")
                                    }
                                    .foregroundColor(.secondary)
                                }
                            }
                            
                            if isLoadingReplies {
                                ProgressView().scaleEffect(0.5)
                            }
                        }
                        .font(.caption2)
                        .padding(.top, 4)
                        
                        // Recursive replies
                        if !replies.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                ForEach(replies) { reply in
                                    CommentRowView(comment: reply, depth: depth + 1)
                                }
                            }
                            .padding(.top, 8)
                        }
                    }
                }
            }
        }
        .padding(.vertical, 6)
    }
}
