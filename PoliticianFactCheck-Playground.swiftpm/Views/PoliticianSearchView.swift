import SwiftUI

struct PoliticianSearchView: View {
    @StateObject private var viewModel = PoliticianSearchViewModel()
    @EnvironmentObject var apiKeyManager: APIKeyManager

    var body: some View {
        NavigationView {
            VStack {
                // Search Bar
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.gray)
                    TextField("Search politicians...", text: $viewModel.searchText)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .onChange(of: viewModel.searchText) { _ in
                            Task {
                                await viewModel.searchPoliticians()
                            }
                        }
                }
                .padding()

                // Chamber Filter
                Picker("Chamber", selection: $viewModel.selectedChamber) {
                    ForEach(PoliticianSearchViewModel.ChamberFilter.allCases, id: \.self) { chamber in
                        Text(chamber.rawValue).tag(chamber)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)
                .onChange(of: viewModel.selectedChamber) { _ in
                    Task {
                        if viewModel.searchText.isEmpty {
                            await viewModel.loadPoliticians()
                        } else {
                            await viewModel.searchPoliticians()
                        }
                    }
                }

                if viewModel.isLoading {
                    ProgressView()
                        .padding()
                } else if let error = viewModel.errorMessage {
                    Text("Error: \(error)")
                        .foregroundColor(.red)
                        .padding()
                } else {
                    List(viewModel.filteredPoliticians) { politician in
                        NavigationLink(destination: PoliticianDetailView(politician: politician)) {
                            PoliticianRow(politician: politician)
                        }
                    }
                }
            }
            .navigationTitle("Politicians")
            .onAppear {
                viewModel.configure(apiKey: apiKeyManager.proPublicaKey)
                Task {
                    await viewModel.loadPoliticians()
                }
            }
        }
    }
}

struct PoliticianRow: View {
    let politician: Politician

    var body: some View {
        HStack(spacing: 15) {
            // Profile Image
            AsyncImage(url: URL(string: politician.imageUrl ?? "")) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                Image(systemName: "person.circle.fill")
                    .resizable()
                    .foregroundColor(.gray)
            }
            .frame(width: 60, height: 60)
            .clipShape(Circle())

            VStack(alignment: .leading, spacing: 5) {
                Text(politician.fullName)
                    .font(.headline)

                HStack {
                    Text(politician.displayParty)
                        .font(.subheadline)
                        .foregroundColor(partyColor(politician.party))

                    Text("•")
                        .foregroundColor(.gray)

                    Text(politician.state)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Text(politician.chamber.rawValue.capitalized)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding(.vertical, 5)
    }

    private func partyColor(_ party: String) -> Color {
        switch party {
        case "D": return .blue
        case "R": return .red
        case "I": return .purple
        default: return .gray
        }
    }
}
