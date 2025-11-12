import SwiftUI

struct FactChecksTab: View {
    @ObservedObject var viewModel: PoliticianDetailViewModel

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            if viewModel.isLoadingFactChecks {
                ProgressView("Loading fact checks...")
                    .padding()
            } else {
                if let summary = viewModel.factCheckSummary {
                    FactCheckSummaryCard(summary: summary)
                }

                if !viewModel.factChecks.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Recent Fact Checks (\(viewModel.factChecks.count))")
                            .font(.headline)
                            .padding(.bottom, 5)

                        ForEach(viewModel.factChecks) { factCheck in
                            FactCheckCard(factCheck: factCheck)
                        }
                    }
                } else {
                    Text("No fact checks found")
                        .foregroundColor(.secondary)
                        .padding()
                }
            }
        }
    }
}

struct FactCheckSummaryCard: View {
    let summary: FactCheckSummary

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Honesty Rating")
                    .font(.headline)
                Spacer()
                Text(summary.displayRating + "/10")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(ratingColor(summary.honestyRating))
            }

            HStack {
                Text("Total Fact Checks:")
                    .font(.subheadline)
                Spacer()
                Text("\(summary.totalFactChecks)")
                    .font(.subheadline)
                    .fontWeight(.bold)
            }

            if !summary.rulingBreakdown.isEmpty {
                Text("Ruling Breakdown")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .padding(.top, 5)

                ForEach(Array(summary.rulingBreakdown.sorted(by: { $0.value > $1.value })), id: \.key) { ruling, count in
                    HStack {
                        Circle()
                            .fill(rulingColor(ruling))
                            .frame(width: 10, height: 10)

                        Text(ruling)
                            .font(.caption)

                        Spacer()

                        Text("\(count)")
                            .font(.caption)
                            .fontWeight(.bold)
                    }
                }
            }
        }
        .padding()
        .cardStyle()
    }

    private func ratingColor(_ rating: Double) -> Color {
        switch rating {
        case 8...10: return .green
        case 6..<8: return .yellow
        case 4..<6: return .orange
        default: return .red
        }
    }

    private func rulingColor(_ ruling: String) -> Color {
        switch ruling {
        case "True": return .green
        case "Mostly True": return Color.lightGreen
        case "Half True": return .yellow
        case "Barely True": return .orange
        case "Mostly False": return .red
        case "False": return Color.darkRed
        case "Pants on Fire": return Color.crimson
        default: return .gray
        }
    }
}

struct FactCheckCard: View {
    let factCheck: FactCheck

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(factCheck.rulingDate)
                    .font(.caption)
                    .foregroundColor(.secondary)

                Spacer()

                Text(factCheck.ruling.rawValue)
                    .font(.caption)
                    .fontWeight(.bold)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(rulingColor(factCheck.ruling).opacity(0.2))
                    .foregroundColor(rulingColor(factCheck.ruling))
                    .cornerRadius(8)
            }

            Text(factCheck.statement)
                .font(.subheadline)
                .fontWeight(.semibold)
                .lineLimit(5)

            if let context = factCheck.context {
                HStack(alignment: .top) {
                    Image(systemName: "info.circle")
                        .font(.caption)
                        .foregroundColor(.blue)
                    Text(context)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(3)
                }
            }

            if let explanation = factCheck.explanation {
                Text(explanation)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(4)
            }

            if let sourceUrl = factCheck.sourceUrl {
                Link(destination: URL(string: sourceUrl)!) {
                    HStack {
                        Image(systemName: "link")
                        Text("Source: \(factCheck.source)")
                    }
                    .font(.caption)
                    .foregroundColor(.blue)
                }
            }
        }
        .padding()
        .cardStyle()
    }

    private func rulingColor(_ ruling: FactCheck.Ruling) -> Color {
        switch ruling {
        case .true_: return .green
        case .mostlyTrue: return Color.lightGreen
        case .halfTrue: return .yellow
        case .barelyTrue: return .orange
        case .mostlyFalse: return .red
        case .false_: return Color.darkRed
        case .pantsOnFire: return Color.crimson
        case .noFlip: return .green
        case .halfFlip: return .yellow
        case .fullFlop: return .red
        }
    }
}

struct PromiseKeepingCard: View {
    let analysis: PromiseAnalysis

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Promise Keeping Rate")
                    .font(.headline)
                Spacer()
                Text(analysis.displayKeepRate)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(analysis.keepRate > 0.6 ? .green : .orange)
            }

            HStack(spacing: 20) {
                VStack {
                    Text("\(analysis.keptCount)")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.green)
                    Text("Kept")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                VStack {
                    Text("\(analysis.brokenCount)")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.red)
                    Text("Broken")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                VStack {
                    Text("\(analysis.inProgressCount)")
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                    Text("In Progress")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .frame(maxWidth: .infinity)

            if !analysis.promises.isEmpty {
                Text("Promises")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .padding(.top, 5)

                ForEach(analysis.promises.prefix(5)) { promise in
                    VStack(alignment: .leading, spacing: 5) {
                        HStack {
                            Text(promise.status.rawValue)
                                .font(.caption)
                                .fontWeight(.bold)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(statusColor(promise.status).opacity(0.2))
                                .foregroundColor(statusColor(promise.status))
                                .cornerRadius(6)

                            Spacer()
                        }

                        Text(promise.statement)
                            .font(.caption)
                            .lineLimit(3)

                        if let evidence = promise.evidence {
                            Text(evidence)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .italic()
                                .lineLimit(2)
                        }
                    }
                    .padding(10)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
                }
            }
        }
        .padding()
        .cardStyle()
    }

    private func statusColor(_ status: Promise.PromiseStatus) -> Color {
        switch status {
        case .kept: return .green
        case .broken: return .red
        case .inProgress: return .blue
        case .compromised: return .orange
        case .stalled: return .gray
        }
    }
}
