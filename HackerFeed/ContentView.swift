//
//  ContentView.swift
//  HackerFeed
//
//  Created by Bhavesh Tembhurkar on 5/15/26.
//

import SwiftUI

struct ContentView: View {
    @AppStorage("isDarkMode") private var isDarkMode = true
    @State private var isSplashScreenActive = true
    
    var body: some View {
        ZStack {
            if isSplashScreenActive {
                SplashScreenView()
            } else {
                TabView {
                    HomeView()
                        .tabItem {
                            Image(systemName: "house")
                            Text("Home")
                        }
                    
                    SavedView()
                        .tabItem {
                            Image(systemName: "bookmark")
                            Text("Saved")
                        }
                    
                    ActivityView()
                        .tabItem {
                            Image(systemName: "bell")
                            Text("Activity")
                        }
                    
                    ProfileView()
                        .tabItem {
                            Image(systemName: "person")
                            Text("Profile")
                        }
                }
                .tint(.orange) // Accent color for the tabs
                .preferredColorScheme(isDarkMode ? .dark : .light)
                .transition(.opacity) // Fades in smoothly
            }
        }
        .onAppear {
            // Keep the splash screen for 2.5 seconds, then animate it away
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                withAnimation(.easeInOut(duration: 0.5)) {
                    self.isSplashScreenActive = false
                }
            }
        }
    }
}
