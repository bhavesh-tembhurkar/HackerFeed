//
//  HackerFeedApp.swift
//  HackerFeed
//
//  Created by Bhavesh Tembhurkar on 5/15/26.
//

import SwiftUI
import SwiftData

@main
struct HackerFeedApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: SavedStory.self)
    }
}
