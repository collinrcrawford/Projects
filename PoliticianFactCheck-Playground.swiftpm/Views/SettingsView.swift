import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var apiKeyManager: APIKeyManager
    @State private var showingClearConfirmation = false

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("API Keys"), footer: Text("Your API keys are stored securely in the iOS Keychain")) {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("ProPublica API Key")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        SecureField("Enter ProPublica API Key", text: $apiKeyManager.proPublicaKey)
                            .textFieldStyle(RoundedBorderTextFieldStyle())

                        Link("Get API Key", destination: URL(string: "https://www.propublica.org/datastore/api/propublica-congress-api")!)
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                    .padding(.vertical, 5)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("OpenSecrets API Key (Optional)")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        SecureField("Enter OpenSecrets API Key", text: $apiKeyManager.openSecretsKey)
                            .textFieldStyle(RoundedBorderTextFieldStyle())

                        Text("Note: OpenSecrets API has been sunset. Using mock data for lobbying information.")
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                    .padding(.vertical, 5)

                    VStack(alignment: .leading, spacing: 8) {
                        Text("Claude API Key")
                            .font(.caption)
                            .foregroundColor(.secondary)

                        SecureField("Enter Claude API Key", text: $apiKeyManager.claudeKey)
                            .textFieldStyle(RoundedBorderTextFieldStyle())

                        Link("Get API Key", destination: URL(string: "https://console.anthropic.com/")!)
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                    .padding(.vertical, 5)
                }

                Section(header: Text("Configuration Status")) {
                    HStack {
                        Text("ProPublica API")
                        Spacer()
                        Image(systemName: apiKeyManager.proPublicaKey.isEmpty ? "xmark.circle.fill" : "checkmark.circle.fill")
                            .foregroundColor(apiKeyManager.proPublicaKey.isEmpty ? .red : .green)
                    }

                    HStack {
                        Text("OpenSecrets API")
                        Spacer()
                        Image(systemName: apiKeyManager.openSecretsKey.isEmpty ? "xmark.circle.fill" : "checkmark.circle.fill")
                            .foregroundColor(apiKeyManager.openSecretsKey.isEmpty ? .orange : .green)
                        Text("(Optional)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Text("Claude API")
                        Spacer()
                        Image(systemName: apiKeyManager.claudeKey.isEmpty ? "xmark.circle.fill" : "checkmark.circle.fill")
                            .foregroundColor(apiKeyManager.claudeKey.isEmpty ? .red : .green)
                    }
                }

                Section(header: Text("About")) {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }

                    VStack(alignment: .leading, spacing: 10) {
                        Text("Data Sources")
                            .font(.subheadline)
                            .fontWeight(.semibold)

                        VStack(alignment: .leading, spacing: 5) {
                            Text("• ProPublica Congress API - Bills, Votes, Members")
                                .font(.caption)
                            Text("• OpenSecrets - Lobbying Data (Mock)")
                                .font(.caption)
                            Text("• PolitiFact - Fact Checks (Mock)")
                                .font(.caption)
                            Text("• Claude AI - Promise Analysis & Honesty Scoring")
                                .font(.caption)
                        }
                        .foregroundColor(.secondary)
                    }
                    .padding(.vertical, 5)
                }

                Section {
                    Button(role: .destructive, action: {
                        showingClearConfirmation = true
                    }) {
                        HStack {
                            Spacer()
                            Text("Clear All API Keys")
                            Spacer()
                        }
                    }
                }
            }
            .navigationTitle("Settings")
            .alert("Clear All API Keys?", isPresented: $showingClearConfirmation) {
                Button("Cancel", role: .cancel) { }
                Button("Clear", role: .destructive) {
                    apiKeyManager.clearAllKeys()
                }
            } message: {
                Text("This will remove all saved API keys from the Keychain. You'll need to re-enter them to use the app.")
            }
        }
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
            .environmentObject(APIKeyManager())
    }
}
