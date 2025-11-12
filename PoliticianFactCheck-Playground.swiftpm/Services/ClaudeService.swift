import Foundation

class ClaudeService {
    private let apiKey: String
    private let baseURL = "https://api.anthropic.com/v1/messages"
    private let model = "claude-3-5-sonnet-20241022"

    init(apiKey: String) {
        self.apiKey = apiKey
    }

    // MARK: - Analysis Methods

    func analyzePromiseVsActions(
        politician: Politician,
        promises: [String],
        votes: [Vote],
        bills: [Bill]
    ) async throws -> PromiseAnalysis {
        let prompt = buildPromiseAnalysisPrompt(
            politicianName: politician.fullName,
            promises: promises,
            votes: votes,
            bills: bills
        )

        let response = try await sendMessage(prompt: prompt)
        return try parsePromiseAnalysis(response: response)
    }

    func analyzeBillsForShadiness(bills: [Bill], lobbyingData: [LobbyingData]) async throws -> BillAnalysis {
        let prompt = buildBillAnalysisPrompt(bills: bills, lobbyingData: lobbyingData)
        let response = try await sendMessage(prompt: prompt)
        return try parseBillAnalysis(response: response, bills: bills)
    }

    func calculateHonestyScore(
        politician: Politician,
        factChecks: [FactCheck],
        promiseAnalysis: PromiseAnalysis?,
        billAnalysis: BillAnalysis?,
        lobbyingSummary: LobbyingSummary?
    ) async throws -> PoliticianAnalysis {
        let prompt = buildHonestyScorePrompt(
            politician: politician,
            factChecks: factChecks,
            promiseAnalysis: promiseAnalysis,
            billAnalysis: billAnalysis,
            lobbyingSummary: lobbyingSummary
        )

        let response = try await sendMessage(prompt: prompt)
        return try parseHonestyAnalysis(response: response, politician: politician)
    }

    func comparePromiseToActions(
        promise: String,
        promiseDate: String,
        votes: [Vote],
        bills: [Bill]
    ) async throws -> PromiseVsActionComparison {
        let prompt = buildPromiseComparisonPrompt(
            promise: promise,
            promiseDate: promiseDate,
            votes: votes,
            bills: bills
        )

        let response = try await sendMessage(prompt: prompt)
        return try parsePromiseComparison(response: response, promise: promise, promiseDate: promiseDate, votes: votes, bills: bills)
    }

    // MARK: - Prompt Building

    private func buildPromiseAnalysisPrompt(
        politicianName: String,
        promises: [String],
        votes: [Vote],
        bills: [Bill]
    ) -> String {
        var prompt = """
        Analyze whether politician \(politicianName) has kept their campaign promises based on their voting record and bills.

        PROMISES:
        """

        for (index, promise) in promises.enumerated() {
            prompt += "\n\(index + 1). \(promise)"
        }

        prompt += "\n\nVOTING RECORD:"
        for vote in votes.prefix(20) {
            prompt += "\n- \(vote.date): \(vote.question) - Voted \(vote.position?.rawValue ?? "Unknown")"
        }

        prompt += "\n\nBILLS SPONSORED/CO-SPONSORED:"
        for bill in bills.prefix(20) {
            prompt += "\n- \(bill.billNumber): \(bill.displayTitle)"
        }

        prompt += """

        \n\nFor each promise, determine:
        1. Status: Kept, Broken, In Progress, Compromised, or Stalled
        2. Evidence from votes and bills
        3. Related actions

        Respond in JSON format:
        {
          "promises": [
            {
              "statement": "promise text",
              "status": "Kept|Broken|In Progress|Compromised|Stalled",
              "evidence": "explanation",
              "relatedActions": ["action1", "action2"]
            }
          ]
        }
        """

        return prompt
    }

    private func buildBillAnalysisPrompt(bills: [Bill], lobbyingData: [LobbyingData]) -> String {
        var prompt = """
        Analyze the following bills for potential shadiness, conflicts of interest, or concerning patterns.

        BILLS:
        """

        for bill in bills.prefix(30) {
            prompt += "\n- \(bill.billNumber): \(bill.displayTitle)"
            if let summary = bill.summary {
                prompt += "\n  Summary: \(summary)"
            }
        }

        prompt += "\n\nLOBBYING CONNECTIONS:"
        for lobbying in lobbyingData {
            prompt += "\n- \(lobbying.organizationName): \(lobbying.formattedAmount) (\(lobbying.industry ?? "Unknown"))"
        }

        prompt += """

        \n\nIdentify bills that:
        1. Benefit major donors/lobbying organizations
        2. Have conflicts of interest
        3. Are misleadingly titled
        4. Harm constituents while benefiting special interests

        For each shady bill, provide:
        - Shady score (0-10, where 10 is extremely shady)
        - Specific reasons
        - Lobbying connections if any

        Respond in JSON format:
        {
          "shadyBills": [
            {
              "billNumber": "HR 123",
              "title": "bill title",
              "shadyScore": 7.5,
              "reasons": ["reason1", "reason2"],
              "lobbyingConnections": ["connection1"]
            }
          ],
          "concerningPatterns": ["pattern1", "pattern2"]
        }
        """

        return prompt
    }

    private func buildHonestyScorePrompt(
        politician: Politician,
        factChecks: [FactCheck],
        promiseAnalysis: PromiseAnalysis?,
        billAnalysis: BillAnalysis?,
        lobbyingSummary: LobbyingSummary?
    ) -> String {
        var prompt = """
        Calculate an overall honesty score (1-10) for \(politician.fullName) based on the following data:

        FACT CHECKS:
        """

        for check in factChecks {
            prompt += "\n- \(check.ruling.rawValue): \(check.statement)"
        }

        if let promiseAnalysis = promiseAnalysis {
            prompt += """

            \nPROMISE KEEPING RATE: \(promiseAnalysis.displayKeepRate)
            - Kept: \(promiseAnalysis.keptCount)
            - Broken: \(promiseAnalysis.brokenCount)
            - In Progress: \(promiseAnalysis.inProgressCount)
            """
        }

        if let billAnalysis = billAnalysis {
            prompt += """

            \nBILL ANALYSIS:
            - Total Bills: \(billAnalysis.totalBillsSponsored)
            - Shady Bills: \(billAnalysis.shadyBills.count) (\(billAnalysis.displayShadyPercentage))
            """
        }

        if let lobbying = lobbyingSummary {
            prompt += """

            \nLOBBYING INFLUENCE:
            - Total: \(lobbying.formattedTotal)
            - Top Industries: \(lobbying.topIndustries.prefix(3).map { $0.industryName }.joined(separator: ", "))
            """
        }

        prompt += """

        \n\nCalculate:
        1. Overall honesty score (1-10)
        2. Overall assessment (2-3 sentences)
        3. Key findings (3-5 bullet points)
        4. Red flags (major concerns)

        Respond in JSON format:
        {
          "honestyScore": 6.5,
          "overallAssessment": "assessment text",
          "keyFindings": ["finding1", "finding2"],
          "redFlags": ["flag1", "flag2"]
        }
        """

        return prompt
    }

    private func buildPromiseComparisonPrompt(
        promise: String,
        promiseDate: String,
        votes: [Vote],
        bills: [Bill]
    ) -> String {
        var prompt = """
        Compare this campaign promise to actual actions:

        PROMISE (made on \(promiseDate)):
        \(promise)

        VOTES:
        """

        for vote in votes {
            prompt += "\n- \(vote.date): \(vote.question) - \(vote.position?.rawValue ?? "Unknown")"
        }

        prompt += "\n\nBILLS:"
        for bill in bills {
            prompt += "\n- \(bill.billNumber): \(bill.displayTitle)"
        }

        prompt += """

        \n\nDetermine:
        1. Consistency rating: Consistent, Mostly Consistent, Inconsistent, or Directly Contradicts
        2. Actual actions taken
        3. Detailed analysis

        Respond in JSON format:
        {
          "consistency": "Consistent|Mostly Consistent|Inconsistent|Directly Contradicts",
          "actualActions": ["action1", "action2"],
          "analysis": "detailed analysis text"
        }
        """

        return prompt
    }

    // MARK: - Claude API Communication

    private func sendMessage(prompt: String) async throws -> String {
        guard let url = URL(string: baseURL) else {
            throw APIError.invalidURL
        }

        let requestBody: [String: Any] = [
            "model": model,
            "max_tokens": 4096,
            "messages": [
                [
                    "role": "user",
                    "content": prompt
                ]
            ]
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("application/json", forHTTPHeaderField: "content-type")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.invalidResponse
        }

        guard httpResponse.statusCode == 200 else {
            throw APIError.httpError(statusCode: httpResponse.statusCode)
        }

        let json = try JSONSerialization.jsonObject(with: data) as? [String: Any]
        guard let content = json?["content"] as? [[String: Any]],
              let text = content.first?["text"] as? String else {
            throw APIError.decodingError(NSError(domain: "ClaudeService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid response format"]))
        }

        return text
    }

    // MARK: - Response Parsing

    private func parsePromiseAnalysis(response: String) throws -> PromiseAnalysis {
        // Extract JSON from response
        let jsonString = extractJSON(from: response)
        guard let data = jsonString.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let promisesArray = json["promises"] as? [[String: Any]] else {
            throw APIError.decodingError(NSError(domain: "ClaudeService", code: -1))
        }

        var promises: [Promise] = []
        var keptCount = 0
        var brokenCount = 0
        var inProgressCount = 0

        for promiseDict in promisesArray {
            let statement = promiseDict["statement"] as? String ?? ""
            let statusString = promiseDict["status"] as? String ?? "In Progress"
            let evidence = promiseDict["evidence"] as? String
            let actions = promiseDict["relatedActions"] as? [String] ?? []

            let status = Promise.PromiseStatus(rawValue: statusString) ?? .inProgress

            let promise = Promise(
                id: UUID().uuidString,
                statement: statement,
                date: "",
                source: "Campaign",
                status: status,
                evidence: evidence,
                relatedActions: actions
            )
            promises.append(promise)

            switch status {
            case .kept: keptCount += 1
            case .broken: brokenCount += 1
            case .inProgress, .compromised, .stalled: inProgressCount += 1
            }
        }

        let total = promises.count
        let keepRate = total > 0 ? Double(keptCount) / Double(total) : 0

        return PromiseAnalysis(
            promises: promises,
            keptCount: keptCount,
            brokenCount: brokenCount,
            inProgressCount: inProgressCount,
            keepRate: keepRate
        )
    }

    private func parseBillAnalysis(response: String, bills: [Bill]) throws -> BillAnalysis {
        let jsonString = extractJSON(from: response)
        guard let data = jsonString.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw APIError.decodingError(NSError(domain: "ClaudeService", code: -1))
        }

        let shadyBillsArray = json["shadyBills"] as? [[String: Any]] ?? []
        let concerningPatterns = json["concerningPatterns"] as? [String] ?? []

        let shadyBills = shadyBillsArray.map { dict -> ShadyBill in
            ShadyBill(
                id: UUID().uuidString,
                billNumber: dict["billNumber"] as? String ?? "",
                title: dict["title"] as? String ?? "",
                shadyScore: dict["shadyScore"] as? Double ?? 0,
                reasons: dict["reasons"] as? [String] ?? [],
                lobbyingConnections: dict["lobbyingConnections"] as? [String]
            )
        }

        let shadyPercentage = bills.isEmpty ? 0 : Double(shadyBills.count) / Double(bills.count)

        return BillAnalysis(
            totalBillsSponsored: bills.count,
            shadyBills: shadyBills,
            shadyBillPercentage: shadyPercentage,
            concerningPatterns: concerningPatterns
        )
    }

    private func parseHonestyAnalysis(response: String, politician: Politician) throws -> PoliticianAnalysis {
        let jsonString = extractJSON(from: response)
        guard let data = jsonString.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw APIError.decodingError(NSError(domain: "ClaudeService", code: -1))
        }

        return PoliticianAnalysis(
            id: UUID().uuidString,
            politicianId: politician.id,
            politicianName: politician.fullName,
            honestyScore: json["honestyScore"] as? Double ?? 5.0,
            analysisDate: Date(),
            promiseAnalysis: nil,
            billAnalysis: nil,
            overallAssessment: json["overallAssessment"] as? String ?? "",
            keyFindings: json["keyFindings"] as? [String] ?? [],
            redFlags: json["redFlags"] as? [String] ?? []
        )
    }

    private func parsePromiseComparison(
        response: String,
        promise: String,
        promiseDate: String,
        votes: [Vote],
        bills: [Bill]
    ) throws -> PromiseVsActionComparison {
        let jsonString = extractJSON(from: response)
        guard let data = jsonString.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw APIError.decodingError(NSError(domain: "ClaudeService", code: -1))
        }

        let consistencyString = json["consistency"] as? String ?? "Inconsistent"
        let consistency = PromiseVsActionComparison.ConsistencyRating(rawValue: consistencyString) ?? .inconsistent

        return PromiseVsActionComparison(
            id: UUID().uuidString,
            promise: promise,
            promiseDate: promiseDate,
            actualActions: json["actualActions"] as? [String] ?? [],
            votes: votes,
            bills: bills,
            consistency: consistency,
            analysis: json["analysis"] as? String ?? ""
        )
    }

    private func extractJSON(from text: String) -> String {
        // Try to extract JSON from code blocks
        if let range = text.range(of: "```json\\s*([\\s\\S]*?)```", options: .regularExpression) {
            let match = String(text[range])
            return match.replacingOccurrences(of: "```json", with: "")
                       .replacingOccurrences(of: "```", with: "")
                       .trimmingCharacters(in: .whitespacesAndNewlines)
        }

        // Try to find JSON object
        if let startIndex = text.firstIndex(of: "{"),
           let endIndex = text.lastIndex(of: "}") {
            return String(text[startIndex...endIndex])
        }

        return text
    }
}
