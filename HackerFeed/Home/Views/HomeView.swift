import SwiftUI

struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(UIColor.systemBackground).ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Feed Type Selector
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 12) {
                            ForEach(HNFeedType.allCases, id: \.self) { type in
                                FeedTypeChip(
                                    title: type.title,
                                    isSelected: viewModel.selectedFeedType == type
                                ) {
                                    HapticManager.shared.playImpact(style: .light)
                                    viewModel.selectedFeedType = type
                                }
                            }
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 12)
                    }
                    
                    // Main Content
                    if viewModel.isLoading && viewModel.stories.isEmpty {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(0..<8, id: \.self) { index in
                                    StoryCardView(story: .placeholder, index: index + 1)
                                        .redacted(reason: .placeholder)
                                        .shimmering()
                                }
                            }
                            .padding(.horizontal)
                            .padding(.top, 12)
                        }
                    } else if let error = viewModel.errorMessage {
                        Spacer()
                        Text(error)
                            .foregroundColor(.red)
                            .multilineTextAlignment(.center)
                            .padding()
                        Spacer()
                    } else {
                        ScrollView {
                            LazyVStack(spacing: 12) {
                                ForEach(Array(viewModel.stories.enumerated()), id: \.element.id) { index, story in
                                    NavigationLink(destination: StoryDetailView(story: story)) {
                                        StoryCardView(story: story, index: index + 1)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    .onAppear {
                                        viewModel.loadMoreContent(currentItem: story)
                                    }
                                }
                                
                                if viewModel.isFetchingMore {
                                    ProgressView()
                                        .padding()
                                }
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 20)
                        }
                        .refreshable {
                            await viewModel.loadStories()
                        }
                    }
                }
            }
            .navigationTitle("Hacker Feed")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }
}

struct FeedTypeChip: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .fontWeight(isSelected ? .semibold : .regular)
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isSelected ? Color.orange : Color(UIColor.secondarySystemBackground))
                .cornerRadius(20)
        }
    }
}
