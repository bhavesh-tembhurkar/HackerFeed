import Foundation
import Combine

@MainActor
class StoryDetailViewModel: ObservableObject {
    @Published var comments: [HNComment] = []
    @Published var isLoading = false
    
    private let service = HNService.shared
    
    func loadComments(for story: HNStory) async {
        isLoading = true
        
        var kidsToFetch = story.kids
        
        // If the story came from Saved tab, it might not have the kids array loaded yet
        if kidsToFetch == nil {
            if let fullStory = try? await service.fetchStory(id: story.id) {
                kidsToFetch = fullStory.kids
            }
        }
        
        guard let kids = kidsToFetch, !kids.isEmpty else {
            isLoading = false
            return
        }
        // Fetch top level comments (limit to top 15 for performance)
        let topKids = Array(kids.prefix(15))
        self.comments = await service.fetchComments(ids: topKids)
        isLoading = false
    }
}
