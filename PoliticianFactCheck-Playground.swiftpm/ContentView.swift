import SwiftUI

struct ContentView: View {
    @EnvironmentObject var apiKeyManager: APIKeyManager
    @State private var showingSettings = false

    var body: some View {
        if apiKeyManager.areKeysConfigured {
            MainTabView()
        } else {
            WelcomeView(showingSettings: $showingSettings)
        }
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            PoliticianSearchView()
                .tabItem {
                    Label("Search", systemImage: "magnifyingglass")
                }

            RankingsView()
                .tabItem {
                    Label("Rankings", systemImage: "chart.bar.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
    }
}
