import SwiftUI

@main
struct PoliticianFactCheckApp: App {
    @StateObject private var apiKeyManager = APIKeyManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(apiKeyManager)
        }
    }
}
