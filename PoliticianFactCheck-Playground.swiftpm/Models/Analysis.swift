import Foundation

struct PoliticianAnalysis: Identifiable, Codable {
    let id: String
    let politicianId: String
    let politicianName: String
    let honestyScore: Double
    let analysisDate: Date
    let promiseAnalysis: PromiseAnalysis?
    let billAnalysis: BillAnalysis?
    let overallAssessment: String
    let keyFindings: [String]
    let redFlags: [String]

    var displayScore: String {
        String(format: "%.1f/10", honestyScore)
    }

    var scoreColor: String {
        switch honestyScore {
        case 8...10: return "green"
        case 6..<8: return "yellow"
        case 4..<6: return "orange"
        default: return "red"
        }
    }
}

struct PromiseAnalysis: Codable {
    let promises: [Promise]
    let keptCount: Int
    let brokenCount: Int
    let inProgressCount: Int
    let keepRate: Double

    var displayKeepRate: String {
        String(format: "%.1f%%", keepRate * 100)
    }
}

struct Promise: Identifiable, Codable {
    let id: String
    let statement: String
    let date: String
    let source: String
    let status: PromiseStatus
    let evidence: String?
    let relatedActions: [String]

    enum PromiseStatus: String, Codable {
        case kept = "Kept"
        case broken = "Broken"
        case inProgress = "In Progress"
        case compromised = "Compromised"
        case stalled = "Stalled"

        var color: String {
            switch self {
            case .kept: return "green"
            case .broken: return "red"
            case .inProgress: return "blue"
            case .compromised: return "orange"
            case .stalled: return "gray"
            }
        }
    }
}

struct BillAnalysis: Codable {
    let totalBillsSponsored: Int
    let shadyBills: [ShadyBill]
    let shadyBillPercentage: Double
    let concerningPatterns: [String]

    var displayShadyPercentage: String {
        String(format: "%.1f%%", shadyBillPercentage * 100)
    }
}

struct ShadyBill: Identifiable, Codable {
    let id: String
    let billNumber: String
    let title: String
    let shadyScore: Double
    let reasons: [String]
    let lobbyingConnections: [String]?

    var displayScore: String {
        String(format: "%.1f/10", shadyScore)
    }
}

struct PromiseVsActionComparison: Identifiable, Codable {
    let id: String
    let promise: String
    let promiseDate: String
    let actualActions: [String]
    let votes: [Vote]
    let bills: [Bill]
    let consistency: ConsistencyRating
    let analysis: String

    enum ConsistencyRating: String, Codable {
        case consistent = "Consistent"
        case mostlyConsistent = "Mostly Consistent"
        case inconsistent = "Inconsistent"
        case directlyContradicts = "Directly Contradicts"

        var color: String {
            switch self {
            case .consistent: return "green"
            case .mostlyConsistent: return "yellow"
            case .inconsistent: return "orange"
            case .directlyContradicts: return "red"
            }
        }

        var score: Double {
            switch self {
            case .consistent: return 1.0
            case .mostlyConsistent: return 0.7
            case .inconsistent: return 0.3
            case .directlyContradicts: return 0.0
            }
        }
    }
}

struct RankedPolitician: Identifiable, Codable {
    let id: String
    let politician: Politician
    let honestyScore: Double
    let rank: Int
    let factCheckScore: Double?
    let promiseKeepRate: Double?
    let shadyBillPercentage: Double?
    let lobbyingInfluence: Double?

    var displayScore: String {
        String(format: "%.1f", honestyScore)
    }
}
