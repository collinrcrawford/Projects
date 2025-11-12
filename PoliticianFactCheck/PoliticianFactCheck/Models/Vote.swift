import Foundation

struct Vote: Identifiable, Codable {
    let id: String
    let chamber: String
    let rollCall: Int
    let session: String
    let congress: Int
    let date: String
    let time: String?
    let question: String
    let description: String
    let voteResult: String
    let billNumber: String?
    let position: VotePosition?

    enum VotePosition: String, Codable {
        case yes = "Yes"
        case no = "No"
        case notVoting = "Not Voting"
        case present = "Present"
    }

    var displayResult: String {
        voteResult.capitalized
    }
}

// ProPublica Votes API Response
struct VotesResponse: Codable {
    let status: String
    let results: VotesResults
}

struct VotesResults: Codable {
    let votes: [VoteData]
}

struct VoteData: Codable {
    let chamber: String
    let rollCall: Int
    let session: String
    let congress: Int
    let date: String
    let time: String?
    let question: String
    let description: String
    let result: String
    let billNumber: String?

    enum CodingKeys: String, CodingKey {
        case chamber, session, congress, date, time, question, description, result
        case rollCall = "roll_call"
        case billNumber = "bill_number"
    }

    func toVote(position: Vote.VotePosition? = nil) -> Vote {
        Vote(
            id: "\(congress)-\(chamber)-\(rollCall)",
            chamber: chamber,
            rollCall: rollCall,
            session: session,
            congress: congress,
            date: date,
            time: time,
            question: question,
            description: description,
            voteResult: result,
            billNumber: billNumber,
            position: position
        )
    }
}

struct MemberVotesResponse: Codable {
    let status: String
    let results: [MemberVoteResults]
}

struct MemberVoteResults: Codable {
    let memberId: String
    let votes: [MemberVoteData]

    enum CodingKeys: String, CodingKey {
        case votes
        case memberId = "member_id"
    }
}

struct MemberVoteData: Codable {
    let chamber: String
    let rollCall: Int
    let session: String
    let congress: Int
    let date: String
    let question: String
    let description: String
    let result: String
    let position: String
    let billNumber: String?

    enum CodingKeys: String, CodingKey {
        case chamber, session, congress, date, question, description, result, position
        case rollCall = "roll_call"
        case billNumber = "bill_number"
    }

    func toVote() -> Vote {
        Vote(
            id: "\(congress)-\(chamber)-\(rollCall)",
            chamber: chamber,
            rollCall: rollCall,
            session: session,
            congress: congress,
            date: date,
            time: nil,
            question: question,
            description: description,
            voteResult: result,
            billNumber: billNumber,
            position: Vote.VotePosition(rawValue: position)
        )
    }
}
