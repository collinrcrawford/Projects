import Foundation

struct Bill: Identifiable, Codable {
    let id: String
    let billId: String
    let billSlug: String
    let billType: String
    let number: String
    let title: String
    let shortTitle: String?
    let sponsorId: String
    let sponsorName: String
    let sponsorParty: String
    let sponsorState: String
    let introducedDate: String
    let latestMajorActionDate: String?
    let latestMajorAction: String?
    let summary: String?
    let isShady: Bool?
    let shadyReason: String?
    let shadyScore: Double?

    var displayTitle: String {
        shortTitle ?? title
    }

    var billNumber: String {
        "\(billType.uppercased()) \(number)"
    }
}

// ProPublica Bills API Response
struct BillsResponse: Codable {
    let status: String
    let results: [BillResults]
}

struct BillResults: Codable {
    let congress: String
    let chamber: String
    let bills: [BillData]
}

struct BillData: Codable {
    let billId: String
    let billSlug: String
    let billType: String
    let number: String
    let title: String
    let shortTitle: String?
    let sponsorId: String
    let sponsorName: String
    let sponsorParty: String
    let sponsorState: String
    let introducedDate: String
    let latestMajorActionDate: String?
    let latestMajorAction: String?
    let summary: String?

    enum CodingKeys: String, CodingKey {
        case number, title, summary
        case billId = "bill_id"
        case billSlug = "bill_slug"
        case billType = "bill_type"
        case shortTitle = "short_title"
        case sponsorId = "sponsor_id"
        case sponsorName = "sponsor_name"
        case sponsorParty = "sponsor_party"
        case sponsorState = "sponsor_state"
        case introducedDate = "introduced_date"
        case latestMajorActionDate = "latest_major_action_date"
        case latestMajorAction = "latest_major_action"
    }

    func toBill() -> Bill {
        Bill(
            id: billId,
            billId: billId,
            billSlug: billSlug,
            billType: billType,
            number: number,
            title: title,
            shortTitle: shortTitle,
            sponsorId: sponsorId,
            sponsorName: sponsorName,
            sponsorParty: sponsorParty,
            sponsorState: sponsorState,
            introducedDate: introducedDate,
            latestMajorActionDate: latestMajorActionDate,
            latestMajorAction: latestMajorAction,
            summary: summary,
            isShady: nil,
            shadyReason: nil,
            shadyScore: nil
        )
    }
}
