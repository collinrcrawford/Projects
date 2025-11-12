import SwiftUI

struct WelcomeView: View {
    @Binding var showingSettings: Bool

    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: "checkmark.shield.fill")
                .font(.system(size: 80))
                .foregroundColor(.blue)

            Text("Politician Fact Checker")
                .font(.largeTitle)
                .fontWeight(.bold)

            Text("Track politicians' honesty by comparing campaign promises to actual actions, analyzing voting records, and identifying shady bills.")
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal)

            VStack(alignment: .leading, spacing: 15) {
                FeatureRow(icon: "magnifyingglass", text: "Search and track politicians")
                FeatureRow(icon: "chart.bar.fill", text: "Compare promises vs. actions")
                FeatureRow(icon: "doc.text.fill", text: "Analyze bills and votes")
                FeatureRow(icon: "dollarsign.circle.fill", text: "Track lobbying influences")
                FeatureRow(icon: "checkmark.circle.fill", text: "AI-powered fact checking")
            }
            .padding()

            NavigationLink(destination: SettingsView()) {
                Text("Configure API Keys to Get Started")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.blue)
                    .cornerRadius(12)
            }
            .padding(.horizontal)
        }
        .padding()
    }
}

struct FeatureRow: View {
    let icon: String
    let text: String

    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 30)
            Text(text)
                .font(.body)
        }
    }
}
