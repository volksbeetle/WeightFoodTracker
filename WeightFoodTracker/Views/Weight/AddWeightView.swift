//
//  AddWeightView.swift
//  WeightFoodTracker
//

import SwiftUI

struct AddWeightView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var viewModel: WeightViewModel

    @State private var weight: Double = 70.0
    @State private var date: Date = Date()
    @State private var notes: String = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Weight") {
                    HStack {
                        Text("Weight")
                        Spacer()
                        TextField("Weight", value: $weight, format: .number.precision(.fractionLength(1)))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                        Text("kg")
                            .foregroundColor(.secondary)
                    }

                    // Quick adjust buttons
                    HStack {
                        ForEach([-1.0, -0.5, 0.5, 1.0], id: \.self) { adjustment in
                            Button(action: {
                                weight = max(0, weight + adjustment)
                            }) {
                                Text(adjustment > 0 ? "+\(adjustment.weightFormatted)" : "\(adjustment.weightFormatted)")
                                    .font(.caption)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(Color.blue.opacity(0.1))
                                    .foregroundColor(.blue)
                                    .cornerRadius(8)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                }

                Section("Date & Time") {
                    DatePicker("Date", selection: $date, displayedComponents: [.date, .hourAndMinute])
                }

                Section("Notes (Optional)") {
                    TextField("Add notes...", text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                // Recent weights for reference
                if !viewModel.weights.isEmpty {
                    Section("Recent Weights") {
                        ForEach(viewModel.weights.prefix(3)) { recentWeight in
                            HStack {
                                Text(recentWeight.unwrappedDate.shortDateString)
                                    .foregroundColor(.secondary)
                                Spacer()
                                Text("\(recentWeight.weight.weightFormatted) kg")
                                    .bold()
                            }
                            .font(.caption)
                        }
                    }
                }
            }
            .navigationTitle("Add Weight")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        saveWeight()
                    }
                    .bold()
                    .disabled(weight <= 0)
                }
            }
            .onAppear {
                // Pre-fill with last weight if available
                if let lastWeight = viewModel.latestWeight {
                    weight = lastWeight
                }
            }
        }
    }

    private func saveWeight() {
        viewModel.addWeight(weight, date: date, notes: notes.isEmpty ? nil : notes)
        dismiss()
    }
}

#Preview {
    AddWeightView()
        .environmentObject(WeightViewModel(context: PersistenceController.preview.container.viewContext))
}
