import SwiftUI

struct PromiseInputView: View {
    @ObservedObject var viewModel: PoliticianDetailViewModel
    @Environment(\.dismiss) var dismiss
    @State private var promises: [String] = ["", "", ""]
    @State private var isAnalyzing = false

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Enter Campaign Promises or Statements")) {
                    ForEach(promises.indices, id: \.self) { index in
                        VStack(alignment: .leading) {
                            Text("Promise \(index + 1)")
                                .font(.caption)
                                .foregroundColor(.secondary)

                            TextEditor(text: $promises[index])
                                .frame(minHeight: 80)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8)
                                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                )
                        }
                    }

                    Button(action: { promises.append("") }) {
                        Label("Add Another Promise", systemImage: "plus.circle.fill")
                    }
                }

                Section {
                    Button(action: analyzePromises) {
                        if isAnalyzing {
                            HStack {
                                ProgressView()
                                    .padding(.trailing, 5)
                                Text("Analyzing...")
                            }
                        } else {
                            Text("Analyze Promises vs. Actions")
                                .fontWeight(.bold)
                        }
                    }
                    .disabled(isAnalyzing || promises.allSatisfy { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty })
                }
            }
            .navigationTitle("Analyze Promises")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }

    private func analyzePromises() {
        let validPromises = promises
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        guard !validPromises.isEmpty else { return }

        isAnalyzing = true

        Task {
            await viewModel.analyzePromises(promises: validPromises)
            await viewModel.analyzeBills()
            await viewModel.calculateHonestyScore()

            isAnalyzing = false
            dismiss()
        }
    }
}

struct PromiseComparisonView: View {
    let comparison: PromiseVsActionComparison

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Promise
                VStack(alignment: .leading, spacing: 10) {
                    Text("Promise")
                        .font(.headline)

                    Text(comparison.promise)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(10)

                    Text("Made on: \(comparison.promiseDate)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                // Consistency Rating
                HStack {
                    Text("Consistency:")
                        .font(.headline)

                    Spacer()

                    Text(comparison.consistency.rawValue)
                        .font(.title3)
                        .fontWeight(.bold)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(consistencyColor(comparison.consistency).opacity(0.2))
                        .foregroundColor(consistencyColor(comparison.consistency))
                        .cornerRadius(8)
                }

                // Analysis
                VStack(alignment: .leading, spacing: 10) {
                    Text("Analysis")
                        .font(.headline)

                    Text(comparison.analysis)
                        .font(.body)
                        .foregroundColor(.secondary)
                }

                // Actual Actions
                if !comparison.actualActions.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Actual Actions")
                            .font(.headline)

                        ForEach(comparison.actualActions, id: \.self) { action in
                            HStack(alignment: .top) {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                                Text(action)
                                    .font(.body)
                            }
                        }
                    }
                }

                // Related Votes
                if !comparison.votes.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Related Votes")
                            .font(.headline)

                        ForEach(comparison.votes) { vote in
                            VoteCard(vote: vote)
                        }
                    }
                }

                // Related Bills
                if !comparison.bills.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Related Bills")
                            .font(.headline)

                        ForEach(comparison.bills) { bill in
                            BillCard(bill: bill)
                        }
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Promise Analysis")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func consistencyColor(_ consistency: PromiseVsActionComparison.ConsistencyRating) -> Color {
        switch consistency {
        case .consistent: return .green
        case .mostlyConsistent: return .yellow
        case .inconsistent: return .orange
        case .directlyContradicts: return .red
        }
    }
}
