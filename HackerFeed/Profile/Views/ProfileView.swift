import SwiftUI

struct ProfileView: View {
    @AppStorage("isDarkMode") private var isDarkMode = true
    @State private var showingAbout = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color(UIColor.systemBackground).ignoresSafeArea()
                
                VStack(spacing: 24) {
                    // Avatar
                    ZStack {
                        Circle()
                            .fill(Color(UIColor.secondarySystemBackground))
                            .frame(width: 100, height: 100)
                        
                        Image(systemName: "person.fill")
                            .font(.system(size: 50))
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 40)
                    
                    VStack(spacing: 8) {
                        Text("Guest User")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                        
                        Text("Karma: 1")
                            .font(.subheadline)
                            .foregroundColor(.orange)
                    }
                    
                    // Settings List
                    VStack(spacing: 0) {
                        // Dark Mode Toggle
                        HStack(spacing: 16) {
                            Image(systemName: "moon.fill")
                                .font(.system(size: 20))
                                .foregroundColor(.orange)
                                .frame(width: 24)
                            
                            Toggle("Dark Mode", isOn: $isDarkMode)
                                .font(.body)
                                .foregroundColor(.primary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        
                        Divider().padding(.leading, 48)
                        
                        // About Button
                        Button(action: { showingAbout = true }) {
                            ProfileRowView(icon: "info.circle", title: "About HackerFeed")
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .background(Color(UIColor.secondarySystemBackground))
                    .cornerRadius(16)
                    .padding(.horizontal)
                    .padding(.top, 20)
                    
                    Spacer()
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $showingAbout) {
                NavigationStack {
                    VStack(spacing: 20) {
                        Image(systemName: "chevron.left.forwardslash.chevron.right")
                            .font(.system(size: 60))
                            .foregroundColor(.orange)
                        Text("HackerFeed")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        Text("Version 1.0\nCreated by Bhavesh for the iOS Developer Test.")
                            .multilineTextAlignment(.center)
                            .foregroundColor(.gray)
                        Spacer()
                    }
                    .padding(.top, 60)
                    .navigationTitle("About HackerFeed")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Done") { showingAbout = false }
                        }
                    }
                }
                .presentationDetents([.medium])
            }
        }
    }
}

struct ProfileRowView: View {
    let icon: String
    let title: String
    var value: String? = nil
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.orange)
                .frame(width: 24)
            
            Text(title)
                .font(.body)
                .foregroundColor(.primary)
            
            Spacer()
            
            if let value = value {
                Text(value)
                    .font(.subheadline)
                    .foregroundColor(.gray)
            } else {
                Image(systemName: "chevron.right")
                    .font(.system(size: 14))
                    .foregroundColor(.gray)
            }
        }
        .padding()
    }
}
