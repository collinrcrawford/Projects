import SwiftUI

struct VotesTab: View {
    @ObservedObject var viewModel: PoliticianDetailViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            if viewModel.isLoadingVotes {
                ProgressView("Loading votes...")
                    .padding()
            } else if viewModel.votes.isEmpty {
                Text("No votes found")
                    .foregroundColor(.secondary)
                    .padding()
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Recent Votes (\(viewModel.votes.count))")
                        .font(.headline)
                        .padding(.bottom, 5)

                    ForEach(viewModel.votes.prefix(30)) { vote in
                        VoteCard(vote: vote)
                    }
                }
            }
        }
    }
}

struct VoteCard: View {
    let vote: Vote

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(vote.date)
                    .font(.caption)
                    .foregroundColor(.secondary)

                Spacer()

                if let position = vote.position {
                    Text(position.rawValue)
                        .font(.caption)
                        .fontWeight(.bold)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(positionColor(position).opacity(0.2))
                        .foregroundColor(positionColor(position))
                        .cornerRadius(8)
                }
            }

            Text(vote.question)
                .font(.subheadline)
                .fontWeight(.semibold)

            Text(vote.description)
                .font(.caption)
                .foregroundColor(.secondary)
                .lineLimit(3)

            HStack {
                Image(systemName: "doc.text")
                    .font(.caption)
                if let billNumber = vote.billNumber {
                    Text(billNumber)
                        .font(.caption)
                        .foregroundColor(.blue)
                }

                Spacer()

                Text("Result: \(vote.displayResult)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .cardStyle()
    }

    private func positionColor(_ position: Vote.VotePosition) -> Color {
        switch position {
        case .yes: return .green
        case .no: return .red
        case .notVoting: return .gray
        case .present: return .blue
        }
    }
}
