import Foundation
import SwiftUI

@MainActor
class PoliticianDetailViewModel: ObservableObject {
    @Published var politician: Politician
    @Published var bills: [Bill] = []
    @Published var votes: [Vote] = []
    @Published var lobbyingData: [LobbyingData] = []
    @Published var lobbyingSummary: LobbyingSummary?
    @Published var factChecks: [FactCheck] = []
    @Published var factCheckSummary: FactCheckSummary?
    @Published var analysis: PoliticianAnalysis?
    @Published var promiseAnalysis: PromiseAnalysis?
    @Published var billAnalysis: BillAnalysis?

    @Published var isLoadingBills = false
    @Published var isLoadingVotes = false
    @Published var isLoadingLobbying = false
    @Published var isLoadingFactChecks = false
    @Published var isAnalyzing = false
    @Published var errorMessage: String?

    private var proPublicaService: ProPublicaService?
    private var openSecretsService: OpenSecretsService?
    private var politiFactService: PolitiFactService?
    private var claudeService: ClaudeService?

    init(politician: Politician) {
        self.politician = politician
    }

    func configure(
        proPublicaKey: String,
        openSecretsKey: String,
        claudeKey: String
    ) {
        self.proPublicaService = ProPublicaService(apiKey: proPublicaKey)
        self.openSecretsService = OpenSecretsService(apiKey: openSecretsKey)
        self.politiFactService = PolitiFactService()
        self.claudeService = ClaudeService(apiKey: claudeKey)
    }

    func loadAllData() async {
        await loadBills()
        await loadVotes()
        await loadLobbyingData()
        await loadFactChecks()
    }

    func loadBills() async {
        guard let service = proPublicaService else { return }

        isLoadingBills = true
        do {
            self.bills = try await service.fetchMemberBills(memberId: politician.id)
        } catch {
            errorMessage = "Failed to load bills: \(error.localizedDescription)"
        }
        isLoadingBills = false
    }

    func loadVotes() async {
        guard let service = proPublicaService else { return }

        isLoadingVotes = true
        do {
            self.votes = try await service.fetchMemberVotes(memberId: politician.id)
        } catch {
            errorMessage = "Failed to load votes: \(error.localizedDescription)"
        }
        isLoadingVotes = false
    }

    func loadLobbyingData() async {
        guard let service = openSecretsService else { return }

        isLoadingLobbying = true
        do {
            self.lobbyingData = try await service.fetchLobbyingData(politicianName: politician.fullName)
            self.lobbyingSummary = try await service.fetchLobbyingSummary(politicianName: politician.fullName)
        } catch {
            errorMessage = "Failed to load lobbying data: \(error.localizedDescription)"
        }
        isLoadingLobbying = false
    }

    func loadFactChecks() async {
        guard let service = politiFactService else { return }

        isLoadingFactChecks = true
        do {
            self.factChecks = try await service.fetchFactChecks(politicianName: politician.fullName)
            self.factCheckSummary = try await service.fetchFactCheckSummary(politicianName: politician.fullName)
        } catch {
            errorMessage = "Failed to load fact checks: \(error.localizedDescription)"
        }
        isLoadingFactChecks = false
    }

    func analyzePromises(promises: [String]) async {
        guard let service = claudeService else { return }

        isAnalyzing = true
        do {
            self.promiseAnalysis = try await service.analyzePromiseVsActions(
                politician: politician,
                promises: promises,
                votes: votes,
                bills: bills
            )
        } catch {
            errorMessage = "Failed to analyze promises: \(error.localizedDescription)"
        }
        isAnalyzing = false
    }

    func analyzeBills() async {
        guard let service = claudeService else { return }

        isAnalyzing = true
        do {
            self.billAnalysis = try await service.analyzeBillsForShadiness(
                bills: bills,
                lobbyingData: lobbyingData
            )
        } catch {
            errorMessage = "Failed to analyze bills: \(error.localizedDescription)"
        }
        isAnalyzing = false
    }

    func calculateHonestyScore() async {
        guard let service = claudeService else { return }

        isAnalyzing = true
        do {
            self.analysis = try await service.calculateHonestyScore(
                politician: politician,
                factChecks: factChecks,
                promiseAnalysis: promiseAnalysis,
                billAnalysis: billAnalysis,
                lobbyingSummary: lobbyingSummary
            )
        } catch {
            errorMessage = "Failed to calculate honesty score: \(error.localizedDescription)"
        }
        isAnalyzing = false
    }

    func performFullAnalysis(promises: [String]) async {
        await loadAllData()
        await analyzePromises(promises: promises)
        await analyzeBills()
        await calculateHonestyScore()
    }
}
