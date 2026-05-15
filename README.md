# HackerFeed

A premium, high-performance Hacker News reader built with **SwiftUI**, **SwiftData**, and **Swift 6**. This app focuses on a clean, modern aesthetic with robust offline capabilities.

## 📺 Video Walkthrough
[**Watch the 3-minute Video Walkthrough here**](https://drive.google.com/file/d/1UgN-HiKRXQpqjoAMAnhkqVvKYHArMJHo/view?usp=drivesdk)

---

## 🚀 Key Features

- **Home Feed:** Infinite scrolling with real-time pagination and category filters (Top, New, Best, Ask, Show).
- **Story Details:** Custom recursive threading for complex comment trees and nested replies.
- **Offline Persistence:** Full SwiftData integration for saving stories and personal notes.
- **Offline Comments:** Intelligent caching that serializes comment threads for reading without internet.
- **Advanced Search:** Real-time, in-memory filtering by title, author, or personal note content.
- **UI/UX Polish:** Custom animated splash screen, haptic feedback, and adaptive dark mode.

---

## 🛠 Setup & Performance

1. Open `HackerFeed.xcodeproj` in **Xcode 15+**.
2. Target **iOS 17+** and hit `Cmd + R` to build and run.

> **Performance Note:** Running the application via Xcode executes a **Debug build**. Debug builds attach the LLDB debugger and disable compiler optimizations, which can cause the initial render to feel slightly sluggish. For true 60fps performance, please run a **Release build**. Alternatively, if remaining in Debug mode, subsequent interactions after the first load will be perfectly smooth.

---

## 🤖 AI Usage & Architecture

I approached this project as the **Lead Architect**, using AI as a **Junior Pair-Programmer** to accelerate development while I maintained control over the data flow and system design.

- **AI Tools:** Google Gemini & ChatGPT.
- **Architectural Decisions:** Enforced **MVVM** pattern, mandated a centralized `AppConfig` for environment management, and chose **SwiftData** for lightweight local persistence.

### Technical Challenges & Manual Fixes:
While the AI assisted with boilerplate, I manually identified and resolved several complex edge cases:
- **Swift 6 Concurrency:** I detected a strict concurrency violation in the networking layer and refactored the data capturing logic to ensure 100% thread safety.
- **UI Event Bubbling:** I identified a bug where card navigation was intercepting button taps in the Saved tab. I resolved this using `BorderlessButtonStyle` to ensure independent interaction.
- **Data Serialization:** I designed the logic to serialize nested JSON comment structures into Data blobs for stable offline storage.
