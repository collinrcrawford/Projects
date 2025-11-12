import Foundation
import SwiftUI

@MainActor
class RankingsViewModel: ObservableObject {
    @Published var rankedPoliticians: [RankedPolitician] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var filterParty: String = "All"
    @Published var filterChamber: String = "All"
    @Published var sortBy: SortOption = .honestyScore

    enum SortOption: String, CaseIterable {
        case honestyScore = "Honesty Score"
        case factCheckScore = "Fact Check Score"
        case promiseKeepRate = "Promise Keep Rate"
        case shadyBills = "Shady Bills (Low to High)"
    }

    var filteredRankings: [RankedPolitician] {
        var filtered = rankedPoliticians

        if filterParty != "All" {
            filtered = filtered.filter { $0.politician.displayParty == filterParty }
        }

        if filterChamber != "All" {
            filtered = filtered.filter { $0.politician.chamber.rawValue.capitalized == filterChamber }
        }

        switch sortBy {
        case .honestyScore:
            filtered.sort { $0.honestyScore > $1.honestyScore }
        case .factCheckScore:
            filtered.sort { ($0.factCheckScore ?? 0) > ($1.factCheckScore ?? 0) }
        case .promiseKeepRate:
            filtered.sort { ($0.promiseKeepRate ?? 0) > ($1.promiseKeepRate ?? 0) }
        case .shadyBills:
            filtered.sort { ($0.shadyBillPercentage ?? 1) < ($1.shadyBillPercentage ?? 1) }
        }

        // Update ranks
        for (index, _) in filtered.enumerated() {
            filtered[index] = RankedPolitician(
                id: filtered[index].id,
                politician: filtered[index].politician,
                honestyScore: filtered[index].honestyScore,
                rank: index + 1,
                factCheckScore: filtered[index].factCheckScore,
                promiseKeepRate: filtered[index].promiseKeepRate,
                shadyBillPercentage: filtered[index].shadyBillPercentage,
                lobbyingInfluence: filtered[index].lobbyingInfluence
            )
        }

        return filtered
    }

    func loadRankings(politicians: [Politician]) async {
        // This would typically load saved analyses from a database
        // For now, we'll generate sample data
        isLoading = true

        // Simulate network delay
        try? await Task.sleep(nanoseconds: 1_000_000_000)

        rankedPoliticians = politicians.enumerated().map { index, politician in
            RankedPolitician(
                id: politician.id,
                politician: politician,
                honestyScore: Double.random(in: 3...9),
                rank: index + 1,
                factCheckScore: Double.random(in: 0.3...0.9),
                promiseKeepRate: Double.random(in: 0.2...0.8),
                shadyBillPercentage: Double.random(in: 0.05...0.4),
                lobbyingInfluence: Double.random(in: 100000...5000000)
            )
        }.sorted { $0.honestyScore > $1.honestyScore }

        // Update ranks after sorting
        for (index, _) in rankedPoliticians.enumerated() {
            rankedPoliticians[index] = RankedPolitician(
                id: rankedPoliticians[index].id,
                politician: rankedPoliticians[index].politician,
                honestyScore: rankedPoliticians[index].honestyScore,
                rank: index + 1,
                factCheckScore: rankedPoliticians[index].factCheckScore,
                promiseKeepRate: rankedPoliticians[index].promiseKeepRate,
                shadyBillPercentage: rankedPoliticians[index].shadyBillPercentage,
                lobbyingInfluence: rankedPoliticians[index].lobbyingInfluence
            )
        }

        isLoading = false
    }

    func addRanking(politician: Politician, analysis: PoliticianAnalysis, promiseAnalysis: PromiseAnalysis?, billAnalysis: BillAnalysis?) {
        let ranked = RankedPolitician(
            id: politician.id,
            politician: politician,
            honestyScore: analysis.honestyScore,
            rank: 0,
            factCheckScore: nil,
            promiseKeepRate: promiseAnalysis?.keepRate,
            shadyBillPercentage: billAnalysis?.shadyBillPercentage,
            lobbyingInfluence: nil
        )

        // Remove existing ranking if present
        rankedPoliticians.removeAll { $0.politician.id == politician.id }

        // Add new ranking
        rankedPoliticians.append(ranked)

        // Re-sort and update ranks
        rankedPoliticians.sort { $0.honestyScore > $1.honestyScore }
        for (index, _) in rankedPoliticians.enumerated() {
            rankedPoliticians[index] = RankedPolitician(
                id: rankedPoliticians[index].id,
                politician: rankedPoliticians[index].politician,
                honestyScore: rankedPoliticians[index].honestyScore,
                rank: index + 1,
                factCheckScore: rankedPoliticians[index].factCheckScore,
                promiseKeepRate: rankedPoliticians[index].promiseKeepRate,
                shadyBillPercentage: rankedPoliticians[index].shadyBillPercentage,
                lobbyingInfluence: rankedPoliticians[index].lobbyingInfluence
            )
        }
    }
}
