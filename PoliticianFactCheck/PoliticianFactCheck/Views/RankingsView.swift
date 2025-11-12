import SwiftUI

struct RankingsView: View {
    @StateObject private var viewModel = RankingsViewModel()
    @StateObject private var searchViewModel = PoliticianSearchViewModel()
    @EnvironmentObject var apiKeyManager: APIKeyManager

    var body: some View {
        NavigationView {
            VStack {
                if viewModel.isLoading {
                    ProgressView("Loading rankings...")
                        .padding()
                } else if viewModel.rankedPoliticians.isEmpty {
                    VStack(spacing: 20) {
                        Image(systemName: "chart.bar.fill")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)

                        Text("No Rankings Yet")
                            .font(.title2)
                            .fontWeight(.bold)

                        Text("Analyze politicians to see them ranked here")
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)

                        Button(action: loadSampleRankings) {
                            Text("Load Sample Rankings")
                                .padding()
                                .background(Color.blue)
                                .foregroundColor(.white)
                                .cornerRadius(10)
                        }
                    }
                    .padding()
                } else {
                    VStack(spacing: 0) {
                        // Filters
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 15) {
                                Menu {
                                    Button("All Parties") { viewModel.filterParty = "All" }
                                    Button("Democrat") { viewModel.filterParty = "Democrat" }
                                    Button("Republican") { viewModel.filterParty = "Republican" }
                                    Button("Independent") { viewModel.filterParty = "Independent" }
                                } label: {
                                    Label(viewModel.filterParty == "All" ? "All Parties" : viewModel.filterParty, systemImage: "line.3.horizontal.decrease.circle")
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(Color.blue.opacity(0.1))
                                        .cornerRadius(8)
                                }

                                Menu {
                                    Button("All Chambers") { viewModel.filterChamber = "All" }
                                    Button("Senate") { viewModel.filterChamber = "Senate" }
                                    Button("House") { viewModel.filterChamber = "House" }
                                } label: {
                                    Label(viewModel.filterChamber == "All" ? "All Chambers" : viewModel.filterChamber, systemImage: "building.columns")
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(Color.blue.opacity(0.1))
                                        .cornerRadius(8)
                                }

                                Menu {
                                    ForEach(RankingsViewModel.SortOption.allCases, id: \.self) { option in
                                        Button(option.rawValue) { viewModel.sortBy = option }
                                    }
                                } label: {
                                    Label(viewModel.sortBy.rawValue, systemImage: "arrow.up.arrow.down")
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 8)
                                        .background(Color.blue.opacity(0.1))
                                        .cornerRadius(8)
                                }
                            }
                            .padding(.horizontal)
                        }
                        .padding(.vertical, 10)

                        // Rankings List
                        List(viewModel.filteredRankings) { ranked in
                            NavigationLink(destination: PoliticianDetailView(politician: ranked.politician)) {
                                RankingRow(ranked: ranked)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Rankings")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        Task {
                            await loadSampleRankings()
                        }
                    }) {
                        Image(systemName: "arrow.clockwise")
                    }
                }
            }
        }
        .onAppear {
            searchViewModel.configure(apiKey: apiKeyManager.proPublicaKey)
            Task {
                await loadSampleRankings()
            }
        }
    }

    private func loadSampleRankings() {
        Task {
            await searchViewModel.loadPoliticians()
            await viewModel.loadRankings(politicians: searchViewModel.politicians)
        }
    }
}

struct RankingRow: View {
    let ranked: RankedPolitician

    var body: some View {
        HStack(spacing: 15) {
            // Rank Badge
            ZStack {
                Circle()
                    .fill(rankColor(ranked.rank))
                    .frame(width: 40, height: 40)

                Text("\(ranked.rank)")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }

            // Politician Info
            VStack(alignment: .leading, spacing: 5) {
                Text(ranked.politician.fullName)
                    .font(.headline)

                HStack {
                    Text(ranked.politician.displayParty)
                        .font(.caption)
                        .foregroundColor(partyColor(ranked.politician.party))

                    Text("•")
                        .foregroundColor(.gray)

                    Text(ranked.politician.state)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Spacer()

            // Score
            VStack(alignment: .trailing, spacing: 3) {
                Text(ranked.displayScore)
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(scoreColor(ranked.honestyScore))

                Text("Honesty")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 5)
    }

    private func rankColor(_ rank: Int) -> Color {
        switch rank {
        case 1: return Color(red: 1.0, green: 0.84, blue: 0.0) // Gold
        case 2: return Color(red: 0.75, green: 0.75, blue: 0.75) // Silver
        case 3: return Color(red: 0.80, green: 0.50, blue: 0.20) // Bronze
        default: return .blue
        }
    }

    private func partyColor(_ party: String) -> Color {
        switch party {
        case "D": return .blue
        case "R": return .red
        case "I": return .purple
        default: return .gray
        }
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
