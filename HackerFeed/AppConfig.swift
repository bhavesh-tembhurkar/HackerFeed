import Foundation

struct AppConfig {
    // Toggle this to switch between Production and Testing servers
    static let isProduction: Bool = true
    
    // The base URL dynamically changes based on the boolean above
    static var baseURL: String {
        if isProduction {
            return "https://hacker-news.firebaseio.com/v0"
        } else {
            // Example Testing Server URL
            return "https://testing-api.hacker-news.com/v0"
        }
    }
}
