import Foundation
import SwiftUI

@MainActor
class PoliticianSearchViewModel: ObservableObject {
    @Published var politicians: [Politician] = []
    @Published var searchText: String = ""
    @Published var selectedChamber: ChamberFilter = .all
    @Published var isLoading = false
    @Published var errorMessage: String?

    private var proPublicaService: ProPublicaService?

    enum ChamberFilter: String, CaseIterable {
        case all = "All"
        case senate = "Senate"
        case house = "House"
    }

    func configure(apiKey: String) {
        self.proPublicaService = ProPublicaService(apiKey: apiKey)
    }

    func loadPoliticians() async {
        guard let service = proPublicaService else {
            errorMessage = "API not configured"
            return
        }

        isLoading = true
        errorMessage = nil

        do {
            var allPoliticians: [Politician] = []

            if selectedChamber == .all || selectedChamber == .senate {
                let senate = try await service.fetchMembers(chamber: "senate")
                allPoliticians.append(contentsOf: senate)
            }

            if selectedChamber == .all || selectedChamber == .house {
                let house = try await service.fetchMembers(chamber: "house")
                allPoliticians.append(contentsOf: house)
            }

            self.politicians = allPoliticians.sorted { $0.lastName < $1.lastName }
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func searchPoliticians() async {
        guard let service = proPublicaService else {
            errorMessage = "API not configured"
            return
        }

        guard !searchText.isEmpty else {
            await loadPoliticians()
            return
        }

        isLoading = true
        errorMessage = nil

        do {
            let chamber: String? = selectedChamber == .all ? nil : selectedChamber.rawValue.lowercased()
            self.politicians = try await service.searchMembers(query: searchText, chamber: chamber)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    var filteredPoliticians: [Politician] {
        politicians
    }
}
