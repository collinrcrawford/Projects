import SwiftUI

struct LobbyingTab: View {
    @ObservedObject var viewModel: PoliticianDetailViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            if viewModel.isLoadingLobbying {
                ProgressView("Loading lobbying data...")
                    .padding()
            } else {
                if let summary = viewModel.lobbyingSummary {
                    LobbyingSummaryCard(summary: summary)
                }

                if !viewModel.lobbyingData.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Lobbying Organizations")
                            .font(.headline)
                            .padding(.bottom, 5)

                        ForEach(viewModel.lobbyingData) { data in
                            LobbyingDataCard(data: data)
                        }
                    }
                } else {
                    Text("No lobbying data found")
                        .foregroundColor(.secondary)
                        .padding()
                }
            }
        }
    }
}

struct LobbyingSummaryCard: View {
    let summary: LobbyingSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Total Lobbying Influence")
                    .font(.headline)
                Spacer()
                Text(summary.formattedTotal)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.orange)
            }

            if !summary.topIndustries.isEmpty {
                Text("Top Industries")
                    .font(.subheadline)
                    .fontWeight(.semibold)

                ForEach(summary.topIndustries.prefix(5)) { industry in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(industry.industryName)
                                .font(.caption)
                            Text(industry.formattedAmount)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }

                        Spacer()

                        Text(String(format: "%.1f%%", industry.percentage * 100))
                            .font(.caption)
                            .foregroundColor(.orange)
                    }
                    .padding(.vertical, 5)
                }
            }

            if !summary.topContributors.isEmpty {
                Text("Top Contributors")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .padding(.top, 10)

                ForEach(summary.topContributors.prefix(5)) { contributor in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(contributor.name)
                                .font(.caption)
                            if let industry = contributor.industry {
                                Text(industry)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }

                        Spacer()

                        Text(contributor.formattedAmount)
                            .font(.caption)
                            .fontWeight(.bold)
                    }
                    .padding(.vertical, 5)
                }
            }
        }
        .padding()
        .cardStyle()
    }
}

struct LobbyingDataCard: View {
    let data: LobbyingData

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text(data.organizationName)
                    .font(.subheadline)
                    .fontWeight(.semibold)

                if let industry = data.industry {
                    Text(industry)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Text("Year: \(data.year)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Text(data.formattedAmount)
                .font(.subheadline)
                .fontWeight(.bold)
                .foregroundColor(.orange)
        }
        .padding()
        .cardStyle()
    }
}
