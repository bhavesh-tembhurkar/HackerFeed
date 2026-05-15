import SwiftUI
import SwiftData

struct SavedStoryCardView: View {
    let story: SavedStory
    @Environment(\.modelContext) private var modelContext
    @State private var isShowingNoteEditor = false
    @State private var draftNote = ""
    
    let rankColors: [Color] = [.orange, .orange, .orange, .blue, .purple, .green, .pink, .yellow, .cyan, .mint]
    
    var rankColor: Color {
        rankColors[story.id % rankColors.count]
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Main Story Info
            HStack(spacing: 16) {
                // Score
                VStack(spacing: 8) {
                    Image(systemName: "arrowtriangle.up.fill")
                        .font(.system(size: 10))
                        .foregroundColor(rankColor)
                    
                    Text("\(story.score)")
                        .font(.caption)
                        .foregroundColor(rankColor)
                }
                .frame(width: 40)
                
                // Content
                VStack(alignment: .leading, spacing: 8) {
                    Text(story.title)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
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
                        Text("by \(story.author)")
                            .font(.caption2)
                            .foregroundColor(.gray)
                        
                        Text("•")
                            .font(.caption2)
                            .foregroundColor(.gray)
                        
                        Text(story.formattedTimePosted)
                            .font(.caption2)
                            .foregroundColor(.gray)
                        
                        Spacer()
                        
                        HStack(spacing: 4) {
                            Image(systemName: "text.bubble")
                                .font(.system(size: 10))
                            Text("\(story.commentCount)")
                                .font(.caption2)
                        }
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(UIColor.secondarySystemBackground))
                        .cornerRadius(8)
                    }
                }
                
                // Unsave Button
                VStack {
                    Button(action: {
                        modelContext.delete(story)
                    }) {
                        Image(systemName: "bookmark.fill")
                            .foregroundColor(.orange)
                            .font(.system(size: 18))
                    }
                    .buttonStyle(BorderlessButtonStyle())
                    Spacer()
                }
            }
            .padding(12)
            
            // Personal Note Section
            if !story.personalNote.isEmpty {
                Button(action: {
                    draftNote = story.personalNote
                    isShowingNoteEditor = true
                }) {
                    HStack {
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Image(systemName: "square.and.pencil")
                                    .font(.system(size: 12))
                                    .foregroundColor(.orange)
                                Text("Personal Note")
                                    .font(.caption2)
                                    .fontWeight(.bold)
                                    .foregroundColor(rankColor)
                                Spacer()
                                Text(story.formattedDateSaved)
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            
                            Text(story.personalNote)
                                .font(.caption)
                                .foregroundColor(.primary)
                                .fixedSize(horizontal: false, vertical: true)
                                .multilineTextAlignment(.leading)
                        }
                    }
                    .padding(12)
                    .background(rankColor.opacity(0.1))
                    .cornerRadius(12)
                    .padding(.horizontal, 12)
                    .padding(.bottom, 12)
                }
                .buttonStyle(BorderlessButtonStyle())
            } else {
                // Add Note Button
                Button(action: {
                    draftNote = ""
                    isShowingNoteEditor = true
                }) {
                    HStack {
                        Image(systemName: "plus.circle")
                        Text("Add Personal Note")
                    }
                    .font(.caption)
                    .foregroundColor(.gray)
                    .padding(.bottom, 12)
                    .padding(.leading, 68)
                }
                .buttonStyle(BorderlessButtonStyle())
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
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
        .sheet(isPresented: $isShowingNoteEditor) {
            NavigationStack {
                Form {
                    Section(header: Text("Personal Note")) {
                        TextEditor(text: $draftNote)
                            .frame(height: 100)
                    }
                    
                    if !story.personalNote.isEmpty {
                        Section {
                            Button(role: .destructive, action: {
                                story.personalNote = ""
                                try? modelContext.save()
                                isShowingNoteEditor = false
                            }) {
                                HStack {
                                    Spacer()
                                    Text("Delete Note")
                                    Spacer()
                                }
                            }
                        }
                    }
                }
                .navigationTitle("Edit Note")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { isShowingNoteEditor = false }
                    }
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Save") {
                            story.personalNote = draftNote
                            try? modelContext.save()
                            isShowingNoteEditor = false
                        }
                    }
                }
            }
            .presentationDetents([.medium])
        }
    }
}
