import Foundation

struct Politician: Identifiable, Codable, Hashable {
    let id: String
    let firstName: String
    let lastName: String
    let party: String
    let state: String
    let chamber: Chamber
    let title: String
    let imageUrl: String?
    let twitter: String?
    let facebook: String?
    let website: String?
    let office: String?
    let phone: String?

    var fullName: String {
        "\(firstName) \(lastName)"
    }

    var displayParty: String {
        switch party {
        case "D": return "Democrat"
        case "R": return "Republican"
        case "I": return "Independent"
        default: return party
        }
    }

    enum Chamber: String, Codable {
        case senate
        case house
    }
}

// ProPublica API Response Models
struct MembersResponse: Codable {
    let status: String
    let results: [MemberResults]
}

struct MemberResults: Codable {
    let congress: String
    let chamber: String
    let members: [MemberData]
}

struct MemberData: Codable {
    let id: String
    let firstName: String
    let lastName: String
    let party: String
    let state: String
    let title: String
    let shortTitle: String
    let apiUri: String
    let twitterAccount: String?
    let facebookAccount: String?
    let youtubeAccount: String?
    let website: String?
    let office: String?
    let phone: String?

    enum CodingKeys: String, CodingKey {
        case id, party, state, title, office, phone, website
        case firstName = "first_name"
        case lastName = "last_name"
        case shortTitle = "short_title"
        case apiUri = "api_uri"
        case twitterAccount = "twitter_account"
        case facebookAccount = "facebook_account"
        case youtubeAccount = "youtube_account"
    }

    func toPolitician(chamber: Politician.Chamber) -> Politician {
        Politician(
            id: id,
            firstName: firstName,
            lastName: lastName,
            party: party,
            state: state,
            chamber: chamber,
            title: shortTitle,
            imageUrl: "https://theunitedstates.io/images/congress/225x275/\(id).jpg",
            twitter: twitterAccount,
            facebook: facebookAccount,
            website: website,
            office: office,
            phone: phone
        )
    }
}
