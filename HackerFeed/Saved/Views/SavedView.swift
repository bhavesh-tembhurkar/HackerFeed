import SwiftUI
import SwiftData

struct SavedView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \SavedStory.dateSaved, order: .reverse) private var savedStories: [SavedStory]
    
    @State private var selectedFilter = "All Saved"
    @State private var searchText = ""
    let filters = ["All Saved", "Unread", "Articles", "Ask HN", "Show HN", "Jobs"]
    
    var filteredStories: [SavedStory] {
        var results = savedStories
        
        // 1. Apply Search Filter
        if !searchText.isEmpty {
            results = results.filter {
                $0.title.localizedCaseInsensitiveContains(searchText) ||
                $0.personalNote.localizedCaseInsensitiveContains(searchText) ||
                $0.author.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // 2. Apply Chip Filter
        switch selectedFilter {
        case "Unread":
            results = results.filter { !ReadStoryManager.shared.isRead($0.id) }
        case "Articles":
            results = results.filter { $0.url.hasPrefix("http") && !$0.url.contains("news.ycombinator.com") }
        case "Ask HN":
            results = results.filter { $0.title.localizedCaseInsensitiveContains("Ask HN") }
        case "Show HN":
            results = results.filter { $0.title.localizedCaseInsensitiveContains("Show HN") }
        case "Jobs":
            // Jobs usually don't have descendants (comments) or have specific domains
            results = results.filter { $0.title.localizedCaseInsensitiveContains("hiring") || $0.url.contains("greenhouse.io") || $0.url.contains("jobs") }
        default:
            break // "All Saved"
        }
        
        return results
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(UIColor.systemBackground).ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Filter Chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(filters, id: \.self) { filter in
                                SavedFilterChip(
                                    title: filter,
                                    isSelected: selectedFilter == filter
                                ) {
                                    selectedFilter = filter
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 12)
                    }
                    
                    // List header
                    HStack {
                        Text("\(filteredStories.count) saved stories")
                            .font(.caption)
                            .foregroundColor(.gray)
                        Spacer()
                        Text("Recently Saved ˅")
                            .font(.caption)
                            .foregroundColor(.gray)
                        Image(systemName: "arrow.up.arrow.down")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    .padding(.horizontal)
                    .padding(.bottom, 8)
                    
                    if filteredStories.isEmpty {
                        Spacer()
                        VStack(spacing: 16) {
                            Image(systemName: "bookmark.slash")
                                .font(.system(size: 40))
                                .foregroundColor(.secondary)
                            Text("No saved stories yet")
                                .font(.headline)
                                .foregroundColor(.primary)
                            Text("Tap the bookmark icon on any story to save it here.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 40)
                        }
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(filteredStories) { story in
                                    NavigationLink(destination: StoryDetailView(story: story.asHNStory)) {
                                        SavedStoryCardView(story: story)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 20)
                        }
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack {
                        Text("HackerFeed")
                            .font(.headline)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        Text("Your saved stories and personal notes")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
            .searchable(text: $searchText, placement: .navigationBarDrawer(displayMode: .always), prompt: "Search stories and notes...")
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }
}

struct SavedFilterChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 4) {
                if isSelected {
                    Image(systemName: "bookmark.fill")
                        .font(.system(size: 10))
                }
                Text(title)
                    .font(.subheadline)
                    .fontWeight(isSelected ? .semibold : .regular)
            }
            .foregroundColor(isSelected ? .white : .primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(isSelected ? Color.orange : Color(UIColor.secondarySystemBackground))
            .cornerRadius(20)
        }
    }
}
