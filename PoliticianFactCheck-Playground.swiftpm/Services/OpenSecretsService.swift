import Foundation

class OpenSecretsService {
    private let apiKey: String

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    // Note: OpenSecrets API has been sunset. This is a placeholder implementation.
    // In production, you would need to:
    // 1. Use their bulk data downloads: https://www.opensecrets.org/open-data/bulk-data
    // 2. Or use alternative APIs like FEC API or ProPublica's campaign finance API
    // 3. Or scrape their website with proper rate limiting

    func fetchLobbyingData(politicianName: String) async throws -> [LobbyingData] {
        // Placeholder implementation
        // In a real app, you would either:
        // - Parse bulk data files
        // - Use FEC API
        // - Use a web scraping service

        return generateMockLobbyingData(for: politicianName)
    }

    func fetchContributions(politicianName: String) async throws -> [Contribution] {
        return generateMockContributions(for: politicianName)
    }

    func fetchLobbyingSummary(politicianName: String) async throws -> LobbyingSummary {
        let lobbying = try await fetchLobbyingData(politicianName: politicianName)
        let contributions = try await fetchContributions(politicianName: politicianName)

        let totalAmount = lobbying.reduce(0) { $0 + $1.amount } +
                         contributions.reduce(0) { $0 + $1.amount }

        // Group by industry
        var industryTotals: [String: Double] = [:]
        for item in lobbying {
            let industry = item.industry ?? "Unknown"
            industryTotals[industry, default: 0] += item.amount
        }
        for contribution in contributions {
            let industry = contribution.industry ?? "Unknown"
            industryTotals[industry, default: 0] += contribution.amount
        }

        let topIndustries = industryTotals.map { industry, amount in
            IndustryContribution(
                id: UUID().uuidString,
                industryName: industry,
                amount: amount,
                percentage: totalAmount > 0 ? (amount / totalAmount) : 0
            )
        }.sorted { $0.amount > $1.amount }
        .prefix(10)
        .map { $0 }

        // Top contributors
        var contributorTotals: [String: (amount: Double, industry: String?)] = [:]
        for item in lobbying {
            let existing = contributorTotals[item.organizationName] ?? (0, nil)
            contributorTotals[item.organizationName] = (existing.amount + item.amount, item.industry)
        }

        let topContributors = contributorTotals.map { name, data in
            ContributorSummary(
                id: UUID().uuidString,
                name: name,
                amount: data.amount,
                industry: data.industry
            )
        }.sorted { $0.amount > $1.amount }
        .prefix(10)
        .map { $0 }

        // Yearly breakdown
        var yearlyTotals: [String: Double] = [:]
        for item in lobbying {
            yearlyTotals[item.year, default: 0] += item.amount
        }

        let yearlyBreakdown = yearlyTotals.map { year, amount in
            YearlyAmount(id: year, year: year, amount: amount)
        }.sorted { $0.year > $1.year }

        return LobbyingSummary(
            totalAmount: totalAmount,
            topIndustries: topIndustries,
            topContributors: topContributors,
            yearlyBreakdown: yearlyBreakdown
        )
    }

    // MARK: - Mock Data (Replace with real API/data source)

    private func generateMockLobbyingData(for name: String) -> [LobbyingData] {
        let industries = ["Finance", "Healthcare", "Energy", "Technology", "Defense"]
        let organizations = [
            "Big Pharma Corp", "Tech Giants LLC", "Energy Consortium",
            "Financial Services Group", "Defense Contractors United"
        ]

        return (0..<5).map { i in
            LobbyingData(
                id: UUID().uuidString,
                organizationName: organizations[i],
                amount: Double.random(in: 50000...500000),
                year: String(2024 - i),
                industry: industries[i],
                source: "OpenSecrets"
            )
        }
    }

    private func generateMockContributions(for name: String) -> [Contribution] {
        return (0..<10).map { i in
            Contribution(
                id: UUID().uuidString,
                contributorName: "Contributor \(i + 1)",
                amount: Double.random(in: 1000...50000),
                date: "2024-\(String(format: "%02d", (i % 12) + 1))-01",
                type: i % 2 == 0 ? "Direct" : "PAC",
                industry: ["Finance", "Tech", "Healthcare", "Energy"][i % 4]
            )
        }
    }
}
