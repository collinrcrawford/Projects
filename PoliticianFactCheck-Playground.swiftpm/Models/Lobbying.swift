import Foundation

struct LobbyingData: Identifiable, Codable {
    let id: String
    let organizationName: String
    let amount: Double
    let year: String
    let industry: String?
    let source: String

    var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "$\(amount)"
    }
}

struct Contribution: Identifiable, Codable {
    let id: String
    let contributorName: String
    let amount: Double
    let date: String
    let type: String
    let industry: String?

    var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "$\(amount)"
    }
}

struct LobbyingSummary: Codable {
    let totalAmount: Double
    let topIndustries: [IndustryContribution]
    let topContributors: [ContributorSummary]
    let yearlyBreakdown: [YearlyAmount]

    var formattedTotal: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: totalAmount)) ?? "$\(totalAmount)"
    }
}

struct IndustryContribution: Identifiable, Codable {
    let id: String
    let industryName: String
    let amount: Double
    let percentage: Double

    var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "$\(amount)"
    }
}

struct ContributorSummary: Identifiable, Codable {
    let id: String
    let name: String
    let amount: Double
    let industry: String?

    var formattedAmount: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: amount)) ?? "$\(amount)"
    }
}

struct YearlyAmount: Identifiable, Codable {
    let id: String
    let year: String
    let amount: Double
}
