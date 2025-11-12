import Foundation

class ProPublicaService {
    private let apiKey: String
    private let baseURL = "https://api.propublica.org/congress/v1"

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    // MARK: - Members

    func fetchMembers(chamber: String, congress: Int = 118) async throws -> [Politician] {
        let endpoint = "/\(congress)/\(chamber)/members.json"
        let response: MembersResponse = try await performRequest(endpoint: endpoint)

        guard let results = response.results.first else {
            return []
        }

        let chamberEnum: Politician.Chamber = chamber == "senate" ? .senate : .house
        return results.members.map { $0.toPolitician(chamber: chamberEnum) }
    }

    func searchMembers(query: String, chamber: String? = nil) async throws -> [Politician] {
        var allMembers: [Politician] = []

        if chamber == nil || chamber == "senate" {
            let senateMembers = try await fetchMembers(chamber: "senate")
            allMembers.append(contentsOf: senateMembers)
        }

        if chamber == nil || chamber == "house" {
            let houseMembers = try await fetchMembers(chamber: "house")
            allMembers.append(contentsOf: houseMembers)
        }

        let lowercasedQuery = query.lowercased()
        return allMembers.filter { politician in
            politician.fullName.lowercased().contains(lowercasedQuery) ||
            politician.state.lowercased().contains(lowercasedQuery)
        }
    }

    // MARK: - Bills

    func fetchMemberBills(memberId: String, type: String = "introduced") async throws -> [Bill] {
        let endpoint = "/members/\(memberId)/bills/\(type).json"
        let response: BillsResponse = try await performRequest(endpoint: endpoint)

        guard let results = response.results.first else {
            return []
        }

        return results.bills.map { $0.toBill() }
    }

    func fetchRecentBills(chamber: String, type: String = "introduced") async throws -> [Bill] {
        let endpoint = "/118/\(chamber)/bills/\(type).json"
        let response: BillsResponse = try await performRequest(endpoint: endpoint)

        guard let results = response.results.first else {
            return []
        }

        return results.bills.map { $0.toBill() }
    }

    // MARK: - Votes

    func fetchMemberVotes(memberId: String) async throws -> [Vote] {
        let endpoint = "/members/\(memberId)/votes.json"
        let response: MemberVotesResponse = try await performRequest(endpoint: endpoint)

        guard let results = response.results.first else {
            return []
        }

        return results.votes.map { $0.toVote() }
    }

    func fetchRecentVotes(chamber: String) async throws -> [Vote] {
        let endpoint = "/118/\(chamber)/votes/recent.json"
        let response: VotesResponse = try await performRequest(endpoint: endpoint)

        return response.results.votes.map { $0.toVote() }
    }

    // MARK: - Network Request

    private func performRequest<T: Decodable>(endpoint: String) async throws -> T {
        guard let url = URL(string: baseURL + endpoint) else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.setValue(apiKey, forHTTPHeaderField: "X-API-Key")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            throw APIError.httpError(statusCode: httpResponse.statusCode)
        }

        do {
            let decoder = JSONDecoder()
            return try decoder.decode(T.self, from: data)
        } catch {
            print("Decoding error: \(error)")
            throw APIError.decodingError(error)
        }
    }
}

enum APIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingError(Error)
    case missingAPIKey

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid response from server"
        case .httpError(let statusCode):
            return "HTTP error: \(statusCode)"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .missingAPIKey:
            return "API key is missing"
        }
    }
}
