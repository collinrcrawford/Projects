import SwiftUI

struct PoliticianDetailView: View {
    @StateObject private var viewModel: PoliticianDetailViewModel
    @EnvironmentObject var apiKeyManager: APIKeyManager
    @State private var selectedTab = 0
    @State private var showingPromiseInput = false

    init(politician: Politician) {
        _viewModel = StateObject(wrappedValue: PoliticianDetailViewModel(politician: politician))
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Header
                PoliticianHeaderView(politician: viewModel.politician)

                // Honesty Score Card
                if let analysis = viewModel.analysis {
                    HonestyScoreCard(analysis: analysis)
                }

                // Action Buttons
                HStack(spacing: 15) {
                    Button(action: { showingPromiseInput = true }) {
                        Label("Analyze Promises", systemImage: "doc.text.magnifyingglass")
                            .font(.subheadline)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }

                    Button(action: { Task { await viewModel.loadAllData() } }) {
                        Label("Refresh Data", systemImage: "arrow.clockwise")
                            .font(.subheadline)
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                }
                .padding(.horizontal)

                // Tab View
                Picker("", selection: $selectedTab) {
                    Text("Overview").tag(0)
                    Text("Bills").tag(1)
                    Text("Votes").tag(2)
                    Text("Lobbying").tag(3)
                    Text("Fact Checks").tag(4)
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)

                // Tab Content
                Group {
                    switch selectedTab {
                    case 0:
                        OverviewTab(viewModel: viewModel)
                    case 1:
                        BillsTab(viewModel: viewModel)
                    case 2:
                        VotesTab(viewModel: viewModel)
                    case 3:
                        LobbyingTab(viewModel: viewModel)
                    case 4:
                        FactChecksTab(viewModel: viewModel)
                    default:
                        EmptyView()
                    }
                }
                .padding(.horizontal)
            }
        }
        .navigationTitle(viewModel.politician.fullName)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            viewModel.configure(
                proPublicaKey: apiKeyManager.proPublicaKey,
                openSecretsKey: apiKeyManager.openSecretsKey,
                claudeKey: apiKeyManager.claudeKey
            )
            Task {
                await viewModel.loadAllData()
            }
        }
        .sheet(isPresented: $showingPromiseInput) {
            PromiseInputView(viewModel: viewModel)
        }
    }
}

struct PoliticianHeaderView: View {
    let politician: Politician

    var body: some View {
        VStack(spacing: 15) {
            AsyncImage(url: URL(string: politician.imageUrl ?? "")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .foregroundColor(.gray)
            }
            .frame(width: 120, height: 120)
            .clipShape(Circle())

            Text(politician.fullName)
                .font(.title)
                .fontWeight(.bold)

            HStack {
                Label(politician.displayParty, systemImage: "person.2.fill")
                Text("•")
                Label(politician.state, systemImage: "mappin.circle.fill")
                Text("•")
                Label(politician.chamber.rawValue.capitalized, systemImage: "building.columns.fill")
            }
            .font(.subheadline)
            .foregroundColor(.secondary)

            if let office = politician.office {
                Text(office)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(Color(.systemBackground))
        .cornerRadius(15)
        .shadow(radius: 5)
        .padding(.horizontal)
    }
}

struct HonestyScoreCard: View {
    let analysis: PoliticianAnalysis

    var body: some View {
        VStack(spacing: 15) {
            HStack {
                Text("Honesty Score")
                    .font(.headline)
                Spacer()
                Text(analysis.displayScore)
                    .font(.system(size: 40, weight: .bold))
                    .foregroundColor(scoreColor(analysis.honestyScore))
            }

            Text(analysis.overallAssessment)
                .font(.body)
                .foregroundColor(.secondary)

            if !analysis.redFlags.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Red Flags")
                        .font(.headline)
                        .foregroundColor(.red)

                    ForEach(analysis.redFlags, id: \.self) { flag in
                        HStack(alignment: .top) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.red)
                            Text(flag)
                                .font(.caption)
                        }
                    }
                }
            }
        }
        .padding()
        .cardStyle()
        .padding(.horizontal)
    }

    private func scoreColor(_ score: Double) -> Color {
        switch score {
        case 8...10: return .green
        case 6..<8: return .yellow
        case 4..<6: return .orange
        default: return .red
        }
    }
}

struct OverviewTab: View {
    @ObservedObject var viewModel: PoliticianDetailViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            if let promiseAnalysis = viewModel.promiseAnalysis {
                PromiseKeepingCard(analysis: promiseAnalysis)
            }

            if let billAnalysis = viewModel.billAnalysis {
                ShadyBillsCard(analysis: billAnalysis)
            }

            if let factCheckSummary = viewModel.factCheckSummary {
                FactCheckSummaryCard(summary: factCheckSummary)
            }

            if viewModel.isAnalyzing {
                ProgressView("Analyzing...")
                    .padding()
            }
        }
    }
}
