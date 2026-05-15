import SwiftUI

struct ActivityView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                Color(UIColor.systemBackground).ignoresSafeArea()
                
                VStack(spacing: 20) {
                    Image(systemName: "bell.badge")
                        .font(.system(size: 60))
                        .foregroundColor(.orange)
                    
                    Text("No Recent Activity")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Text("When people reply to your comments or upvote your posts, you'll see it here.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
            }
            .navigationTitle("Activity")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {}) {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                            .font(.system(size: 20))
                            .foregroundColor(.secondary)
                    }
                }
            }
            .toolbarBackground(.visible, for: .navigationBar)
        }
    }
}
