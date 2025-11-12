import SwiftUI

struct BillsTab: View {
    @ObservedObject var viewModel: PoliticianDetailViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            if viewModel.isLoadingBills {
                ProgressView("Loading bills...")
                    .padding()
            } else if viewModel.bills.isEmpty {
                Text("No bills found")
                    .foregroundColor(.secondary)
                    .padding()
            } else {
                VStack(alignment: .leading, spacing: 10) {
                    Text("Sponsored Bills (\(viewModel.bills.count))")
                        .font(.headline)
                        .padding(.bottom, 5)

                    ForEach(viewModel.bills.prefix(20)) { bill in
                        BillCard(bill: bill)
                    }
                }
            }
        }
    }
}

struct BillCard: View {
    let bill: Bill

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(bill.billNumber)
                    .font(.headline)
                    .foregroundColor(.blue)

                Spacer()

                if let isShady = bill.isShady, isShady {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundColor(.red)
                }
            }

            Text(bill.displayTitle)
                .font(.body)
                .lineLimit(3)

            if let date = bill.introducedDate {
                Text("Introduced: \(date)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            if let action = bill.latestMajorAction {
                HStack {
                    Image(systemName: "clock")
                        .font(.caption)
                    Text(action)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
            }

            if let shadyScore = bill.shadyScore {
                HStack {
                    Text("Shady Score:")
                        .font(.caption)
                        .fontWeight(.bold)
                    Text(String(format: "%.1f/10", shadyScore))
                        .font(.caption)
                        .foregroundColor(shadyScoreColor(shadyScore))
                }
            }

            if let reason = bill.shadyReason {
                Text(reason)
                    .font(.caption)
                    .foregroundColor(.orange)
                    .italic()
            }
        }
        .padding()
        .cardStyle()
    }

    private func shadyScoreColor(_ score: Double) -> Color {
        switch score {
        case 0..<3: return .green
        case 3..<6: return .yellow
        case 6..<8: return .orange
        default: return .red
        }
    }
}

struct ShadyBillsCard: View {
    let analysis: BillAnalysis

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Shady Bills Analysis")
                    .font(.headline)
                Spacer()
                Text(analysis.displayShadyPercentage)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(analysis.shadyBillPercentage > 0.2 ? .red : .orange)
            }

            if !analysis.shadyBills.isEmpty {
                Text("Identified Shady Bills:")
                    .font(.subheadline)
                    .fontWeight(.semibold)

                ForEach(analysis.shadyBills.prefix(5)) { bill in
                    VStack(alignment: .leading, spacing: 5) {
                        HStack {
                            Text(bill.billNumber)
                                .font(.caption)
                                .fontWeight(.bold)
                            Spacer()
                            Text(bill.displayScore)
                                .font(.caption)
                                .foregroundColor(.red)
                        }

                        Text(bill.title)
                            .font(.caption)
                            .lineLimit(2)

                        ForEach(bill.reasons, id: \.self) { reason in
                            HStack(alignment: .top, spacing: 5) {
                                Image(systemName: "exclamationmark.circle.fill")
                                    .font(.caption)
                                    .foregroundColor(.red)
                                Text(reason)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .padding(10)
                    .background(Color.red.opacity(0.1))
                    .cornerRadius(8)
                }
            }

            if !analysis.concerningPatterns.isEmpty {
                Text("Concerning Patterns:")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .padding(.top, 5)

                ForEach(analysis.concerningPatterns, id: \.self) { pattern in
                    HStack(alignment: .top) {
                        Image(systemName: "flag.fill")
                            .foregroundColor(.orange)
                        Text(pattern)
                            .font(.caption)
                    }
                }
            }
        }
        .padding()
        .cardStyle()
    }
}
