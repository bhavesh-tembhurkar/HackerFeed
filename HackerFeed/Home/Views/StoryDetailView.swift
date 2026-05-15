import SwiftUI
import SafariServices
import SwiftData

struct SafariView: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> SFSafariViewController {
        let config = SFSafariViewController.Configuration()
        config.entersReaderIfAvailable = true
        let vc = SFSafariViewController(url: url, configuration: config)
        vc.preferredControlTintColor = .orange
        return vc
    }

    func updateUIViewController(_ uiViewController: SFSafariViewController, context: Context) {}
}

struct StoryDetailView: View {
    let story: HNStory
    @StateObject private var viewModel = StoryDetailViewModel()
    @State private var showingSafari = false
    
    @Environment(\.modelContext) private var modelContext
    @Query private var savedStories: [SavedStory]
    
    var isSaved: Bool {
        savedStories.contains(where: { $0.id == story.id })
    }
    
    var body: some View {
        ZStack {
            Color(UIColor.systemBackground).ignoresSafeArea()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // Header Section
                    VStack(alignment: .leading, spacing: 12) {
                        Button(action: {
                            if story.url != nil {
                                showingSafari = true
                            }
                        }) {
                            Text(story.title ?? "Unknown Title")
                                .font(.title3)
                                .fontWeight(.bold)
                                .foregroundColor(.primary)
                                .multilineTextAlignment(.leading)
                        }
                        
                        HStack {
                            Image(systemName: "globe")
                                .font(.caption)
                            Text(story.domain)
                                .font(.caption)
                            Text("•")
                            Text("by \(story.by ?? "unknown")")
                                .font(.caption)
                            Text("•")
                            Text(story.formattedTime)
                                .font(.caption)
                        }
                        .foregroundColor(.secondary)
                        
                        HStack {
                            HStack(spacing: 4) {
                                Image(systemName: "arrowtriangle.up.fill")
                                Text("\(story.score ?? 0)")
                            }
                            .foregroundColor(.orange)
                            
                            HStack(spacing: 4) {
                                Image(systemName: "text.bubble")
                                Text("\(story.descendants ?? 0)")
                            }
                            .foregroundColor(.secondary)
                            .padding(.leading, 8)
                            
                            Spacer()
                            
                            if let urlString = story.url, let url = URL(string: urlString) {
                                Button(action: {
                                    showingSafari = true
                                }) {
                                    HStack {
                                        Text("Read Article")
                                        Image(systemName: "arrow.up.right.square")
                                    }
                                    .font(.subheadline)
                                    .fontWeight(.bold)
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 8)
                                    .background(Color.orange)
                                    .cornerRadius(8)
                                }
                                .sheet(isPresented: $showingSafari) {
                                    SafariView(url: url)
                                        .ignoresSafeArea()
                                }
                            }
                        }
                    }
                    .padding()
                    .background(Color(UIColor.secondarySystemBackground))
                    .cornerRadius(16)
                    
                    // Comments Header
                    HStack {
                        Text("Comments")
                            .font(.headline)
                            .foregroundColor(.primary)
                        Text("\(story.descendants ?? 0) comments")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                        HStack {
                            Text("Best ˅")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Image(systemName: "line.3.horizontal.decrease")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .padding(.top, 8)
                    
                    // Comments List
                    if viewModel.isLoading {
                        LazyVStack(alignment: .leading, spacing: 16) {
                            ForEach(0..<5, id: \.self) { index in
                                CommentRowView(comment: .placeholder, depth: 0)
                                    .redacted(reason: .placeholder)
                                    .shimmering()
                                Divider().background(Color.gray.opacity(0.3))
                            }
                        }
                        .padding(.top, 8)
                    } else if viewModel.comments.isEmpty {
                        Text("No comments to display.")
                            .foregroundColor(.secondary)
                            .padding(.top, 20)
                    } else {
                        LazyVStack(alignment: .leading, spacing: 16) {
                            ForEach(viewModel.comments) { comment in
                                CommentRowView(comment: comment, depth: 0)
                                Divider().background(Color.gray.opacity(0.3))
                            }
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text("Story Details")
                    .font(.headline)
                    .foregroundColor(.primary)
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(action: {
                    if isSaved {
                        if let saved = savedStories.first(where: { $0.id == story.id }) {
                            modelContext.delete(saved)
                        }
                    } else {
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
                        .foregroundColor(isSaved ? .orange : .secondary)
                }
            }

        }
        .task {
            ReadStoryManager.shared.markAsRead(story.id)
            await viewModel.loadComments(for: story)
            
            // Offline Caching Logic
            if !viewModel.comments.isEmpty {
                // Network succeeded, cache the comments if the story is saved
                if let saved = savedStories.first(where: { $0.id == story.id }) {
                    if let data = try? JSONEncoder().encode(viewModel.comments) {
                        saved.cachedCommentsData = data
                    }
                }
            } else {
                // Network failed or no comments returned, try loading from cache
                if let saved = savedStories.first(where: { $0.id == story.id }), let data = saved.cachedCommentsData {
                    if let cachedComments = try? JSONDecoder().decode([HNComment].self, from: data) {
                        viewModel.comments = cachedComments
                    }
                }
            }
        }
    }
}
