//
//  WeightListView.swift
//  WeightFoodTracker
//

import SwiftUI

struct WeightListView: View {
    @EnvironmentObject var viewModel: WeightViewModel
    @State private var showAddWeight = false
    @State private var showGoalSheet = false

    var body: some View {
        NavigationStack {
            List {
                // Goal Section
                Section {
                    HStack {
                        VStack(alignment: .leading) {
                            Text("Goal Weight")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                            Text("\(viewModel.goalWeight.weightFormatted) kg")
                                .font(.title2.bold())
                        }

                        Spacer()

                        if let progress = viewModel.progressToGoal {
                            CircularProgressView(progress: progress)
                                .frame(width: 50, height: 50)
                        }
                    }
                    .contentShape(Rectangle())
                    .onTapGesture {
                        showGoalSheet = true
                    }
                }

                // Chart Section
                if !viewModel.weights.isEmpty {
                    Section("Trend") {
                        WeightChartView(weights: viewModel.monthlyWeights)
                            .frame(height: 200)
                            .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                    }
                }

                // History Section
                Section("History") {
                    if viewModel.weights.isEmpty {
                        EmptyStateView(
                            title: "No Weight Entries",
                            systemImage: "scalemass",
                            description: "Tap + to add your first weight entry"
                        )
                    } else {
                        ForEach(viewModel.weights) { weight in
                            WeightRowView(weight: weight)
                        }
                        .onDelete(perform: viewModel.deleteWeights)
                    }
                }
            }
            .navigationTitle("Weight")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showAddWeight = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddWeight) {
                AddWeightView()
                    .environmentObject(viewModel)
            }
            .sheet(isPresented: $showGoalSheet) {
                GoalWeightSheet(goalWeight: viewModel.goalWeight) { newGoal in
                    viewModel.setGoalWeight(newGoal)
                }
            }
        }
    }
}

// MARK: - Weight Row View

struct WeightRowView: View {
    let weight: Weight

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("\(weight.weight.weightFormatted) kg")
                    .font(.headline)
                Text(weight.unwrappedDate.shortDateString)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            if weight.unwrappedNotes.isNotEmpty {
                Image(systemName: "note.text")
                    .foregroundColor(.secondary)
            }

            Text(weight.unwrappedDate.timeString)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Circular Progress View

struct CircularProgressView: View {
    let progress: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.gray.opacity(0.2), lineWidth: 6)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    progress < 1 ? Color.blue : Color.green,
                    style: StrokeStyle(lineWidth: 6, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))

            Text("\(Int(progress * 100))%")
                .font(.caption2.bold())
        }
    }
}

// MARK: - Goal Weight Sheet

struct GoalWeightSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var goalWeight: Double
    let onSave: (Double) -> Void

    init(goalWeight: Double, onSave: @escaping (Double) -> Void) {
        _goalWeight = State(initialValue: goalWeight)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Set Your Goal Weight") {
                    HStack {
                        Text("Goal")
                        Spacer()
                        TextField("Weight", value: $goalWeight, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                        Text("kg")
                            .foregroundColor(.secondary)
                    }
                }

                Section {
                    Text("Setting a realistic goal helps you track your progress. A healthy weight loss rate is 0.5-1 kg per week.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Goal Weight")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        onSave(goalWeight)
                        dismiss()
                    }
                    .bold()
                }
            }
        }
        .presentationDetents([.medium])
    }
}

#Preview {
    WeightListView()
        .environmentObject(WeightViewModel(context: PersistenceController.preview.container.viewContext))
}
