import Foundation

class PolitiFactService {
    // Note: PolitiFact doesn't have a public API
    // This is a placeholder implementation
    // In production, you would need to:
    // 1. Use web scraping with proper rate limiting
    // 2. Use their RSS feeds
    // 3. Partner with them for API access

    func fetchFactChecks(politicianName: String) async throws -> [FactCheck] {
        // Placeholder - would implement web scraping or RSS parsing
        return generateMockFactChecks(for: politicianName)
    }

    func fetchFactCheckSummary(politicianName: String) async throws -> FactCheckSummary {
        let factChecks = try await fetchFactChecks(politicianName: politicianName)

        var rulingBreakdown: [String: Int] = [:]
        var totalScore: Double = 0

        for check in factChecks {
            rulingBreakdown[check.ruling.rawValue, default: 0] += 1
            totalScore += check.ruling.score
        }

        let averageScore = factChecks.isEmpty ? 0 : totalScore / Double(factChecks.count)
        let honestyRating = (averageScore + 1) / 2 * 10 // Convert -0.2 to 1.0 scale to 0-10

        return FactCheckSummary(
            totalFactChecks: factChecks.count,
            rulingBreakdown: rulingBreakdown,
            averageScore: averageScore,
            honestyRating: honestyRating
        )
    }

    // MARK: - Mock Data (Replace with real scraping/API)

    private func generateMockFactChecks(for name: String) -> [FactCheck] {
        let rulings: [FactCheck.Ruling] = [
            .true_, .mostlyTrue, .halfTrue, .barelyTrue, .mostlyFalse, .false_, .pantsOnFire
        ]

        let statements = [
            "We created millions of jobs during my term",
            "Crime rates have decreased significantly",
            "Healthcare costs are down",
            "We've invested heavily in infrastructure",
            "My opponent voted against veterans' benefits",
            "The economy is stronger than ever",
            "We've reduced the deficit",
            "Education funding has increased"
        ]

        return (0..<8).map { i in
            FactCheck(
                id: UUID().uuidString,
                statement: statements[i],
                ruling: rulings[i % rulings.count],
                rulingDate: "2024-\(String(format: "%02d", (i % 12) + 1))-15",
                source: "PolitiFact",
                sourceUrl: "https://www.politifact.com",
                context: "Campaign rally speech",
                explanation: "Analysis of the claim shows that while partially true, the full context reveals some exaggeration."
            )
        }
    }
}
