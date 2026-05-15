import Foundation
import Combine

@MainActor
class HomeViewModel: ObservableObject {
    @Published var stories: [HNStory] = []
    @Published var isLoading = false
    @Published var isFetchingMore = false
    @Published var errorMessage: String?
    @Published var selectedFeedType: HNFeedType = .top {
        didSet {
            Task {
                await loadStories()
            }
        }
    }
    
    private let service = HNService.shared
    private var allStoryIDs: [Int] = []
    private var currentPage = 0
    private let pageSize = 15
    
    init() {
        Task {
            await loadStories()
        }
    }
    
    func loadStories() async {
        isLoading = true
        errorMessage = nil
        stories = []
        currentPage = 0
        
        do {
            allStoryIDs = try await service.fetchFeedIDs(type: selectedFeedType)
            let pageIDs = Array(allStoryIDs.prefix(pageSize))
            self.stories = try await service.fetchStories(ids: pageIDs)
            currentPage = 1
        } catch {
            self.errorMessage = "Failed to load stories: \(error.localizedDescription)"
        }
        
        isLoading = false
    }
    
    func loadMoreContent(currentItem: HNStory) {
        let thresholdIndex = stories.index(stories.endIndex, offsetBy: -3)
        if stories.firstIndex(where: { $0.id == currentItem.id }) == thresholdIndex {
            Task {
                await fetchNextPage()
            }
        }
    }
    
    private func fetchNextPage() async {
        guard !isFetchingMore else { return }
        
        let startIndex = currentPage * pageSize
        let endIndex = min(startIndex + pageSize, allStoryIDs.count)
        
        guard startIndex < endIndex else { return }
        
        isFetchingMore = true
        
        do {
            let nextIDs = Array(allStoryIDs[startIndex..<endIndex])
            let newStories = try await service.fetchStories(ids: nextIDs)
            self.stories.append(contentsOf: newStories)
            currentPage += 1
        } catch {
            print("Failed to fetch next page: \(error.localizedDescription)")
        }
        
        isFetchingMore = false
    }
}
