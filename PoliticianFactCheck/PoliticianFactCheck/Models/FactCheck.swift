import Foundation

struct FactCheck: Identifiable, Codable {
    let id: String
    let statement: String
    let ruling: Ruling
    let rulingDate: String
    let source: String
    let sourceUrl: String?
    let context: String?
    let explanation: String?

    enum Ruling: String, Codable {
        case true_ = "True"
        case mostlyTrue = "Mostly True"
        case halfTrue = "Half True"
        case barelyTrue = "Barely True"
        case mostlyFalse = "Mostly False"
        case false_ = "False"
        case pantsOnFire = "Pants on Fire"
        case noFlip = "No Flip"
        case halfFlip = "Half Flip"
        case fullFlop = "Full Flop"

        var color: String {
            switch self {
            case .true_: return "green"
            case .mostlyTrue: return "lightGreen"
            case .halfTrue: return "yellow"
            case .barelyTrue: return "orange"
            case .mostlyFalse: return "red"
            case .false_: return "darkRed"
            case .pantsOnFire: return "crimson"
            case .noFlip: return "green"
            case .halfFlip: return "yellow"
            case .fullFlop: return "red"
            }
        }

        var score: Double {
            switch self {
            case .true_: return 1.0
            case .mostlyTrue: return 0.8
            case .halfTrue: return 0.5
            case .barelyTrue: return 0.3
            case .mostlyFalse: return 0.2
            case .false_: return 0.0
            case .pantsOnFire: return -0.2
            case .noFlip: return 1.0
            case .halfFlip: return 0.5
            case .fullFlop: return 0.0
            }
        }
    }
}

struct FactCheckSummary: Codable {
    let totalFactChecks: Int
    let rulingBreakdown: [String: Int]
    let averageScore: Double
    let honestyRating: Double

    var displayRating: String {
        String(format: "%.1f", honestyRating)
    }
}

// PolitiFact API Response Models (simplified - PolitiFact doesn't have a public API)
// This would need to be adapted based on actual data source
struct PolitiFactStatement: Codable {
    let id: String
    let statement: String
    let ruling: String
    let date: String
    let speaker: String
    let context: String?
    let url: String?
}
