//
//  FoodLogView.swift
//  WeightFoodTracker
//

import SwiftUI

struct FoodLogView: View {
    @EnvironmentObject var viewModel: FoodViewModel
    @State private var showAddFood = false
    @State private var selectedDate = Date()
    @State private var showCalorieGoalSheet = false

    var body: some View {
        NavigationStack {
            List {
                // Daily Summary Section
                Section {
                    dailySummaryCard
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)

                // Date Picker
                Section {
                    DatePicker(
                        "Date",
                        selection: $selectedDate,
                        displayedComponents: .date
                    )
                    .datePickerStyle(.compact)
                }

                // Meal Sections
                ForEach(MealType.allCases, id: \.self) { mealType in
                    let entries = viewModel.entriesForMealType(mealType, on: selectedDate)
                    if !entries.isEmpty {
                        Section {
                            ForEach(entries) { entry in
                                NavigationLink(destination: FoodDetailView(entry: entry).environmentObject(viewModel)) {
                                    FoodEntryRowView(entry: entry)
                                }
                            }
                            .onDelete { offsets in
                                viewModel.deleteFoodEntries(at: offsets, from: entries)
                            }
                        } header: {
                            mealTypeHeader(mealType, calories: viewModel.caloriesForMealType(mealType, on: selectedDate))
                        }
                    }
                }

                // Empty state
                if viewModel.entriesForDate(selectedDate).isEmpty {
                    Section {
                        EmptyStateView(
                            title: "No Food Entries",
                            systemImage: "fork.knife",
                            description: "Tap + to log your meals"
                        )
                    }
                }
            }
            .navigationTitle("Food Log")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(action: { showCalorieGoalSheet = true }) {
                        Image(systemName: "target")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { showAddFood = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showAddFood) {
                AddFoodView(selectedDate: selectedDate)
                    .environmentObject(viewModel)
            }
            .sheet(isPresented: $showCalorieGoalSheet) {
                CalorieGoalSheet(calorieGoal: viewModel.dailyCalorieGoal) { newGoal in
                    viewModel.setDailyCalorieGoal(newGoal)
                }
            }
        }
    }

    // MARK: - Daily Summary Card

    private var dailySummaryCard: some View {
        let calories = viewModel.caloriesForDate(selectedDate)
        let remaining = viewModel.dailyCalorieGoal - calories
        let progress = Double(calories) / Double(viewModel.dailyCalorieGoal)

        return VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading) {
                    Text("\(calories)")
                        .font(.largeTitle.bold())
                    Text("of \(viewModel.dailyCalorieGoal) cal")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                Spacer()

                ZStack {
                    Circle()
                        .stroke(Color.gray.opacity(0.2), lineWidth: 10)
                        .frame(width: 80, height: 80)

                    Circle()
                        .trim(from: 0, to: min(progress, 1.0))
                        .stroke(
                            progressColor(progress),
                            style: StrokeStyle(lineWidth: 10, lineCap: .round)
                        )
                        .frame(width: 80, height: 80)
                        .rotationEffect(.degrees(-90))

                    VStack {
                        Text("\(Int(min(progress, 1.0) * 100))%")
                            .font(.headline.bold())
                    }
                }
            }

            HStack {
                Label("\(remaining >= 0 ? remaining : 0) remaining", systemImage: "flame")
                    .font(.caption)
                    .foregroundColor(remaining >= 0 ? .green : .red)

                Spacer()

                if remaining < 0 {
                    Label("\(abs(remaining)) over", systemImage: "exclamationmark.triangle")
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
        }
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.1), radius: 5)
        .padding(.horizontal)
        .padding(.vertical, 8)
    }

    private func progressColor(_ progress: Double) -> Color {
        if progress < 0.75 {
            return .green
        } else if progress < 1.0 {
            return .yellow
        } else {
            return .red
        }
    }

    // MARK: - Meal Type Header

    private func mealTypeHeader(_ mealType: MealType, calories: Int) -> some View {
        HStack {
            Image(systemName: mealType.icon)
            Text(mealType.displayName)
            Spacer()
            Text("\(calories) cal")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Food Entry Row View

struct FoodEntryRowView: View {
    let entry: FoodEntry

    var body: some View {
        HStack(spacing: 12) {
            // Thumbnail
            if let photo = entry.photo {
                Image(uiImage: photo)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 50, height: 50)
                    .cornerRadius(8)
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 50, height: 50)
                    .overlay(
                        Image(systemName: "fork.knife")
                            .foregroundColor(.gray)
                    )
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(entry.unwrappedName)
                    .font(.headline)
                Text(entry.unwrappedDate.timeString)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Spacer()

            Text("\(entry.calories) cal")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Calorie Goal Sheet

struct CalorieGoalSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var calorieGoal: Int
    let onSave: (Int) -> Void

    init(calorieGoal: Int, onSave: @escaping (Int) -> Void) {
        _calorieGoal = State(initialValue: calorieGoal)
        self.onSave = onSave
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Daily Calorie Goal") {
                    HStack {
                        Text("Goal")
                        Spacer()
                        TextField("Calories", value: $calorieGoal, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                        Text("cal")
                            .foregroundColor(.secondary)
                    }
                }

                Section("Quick Presets") {
                    ForEach([1500, 1800, 2000, 2200, 2500], id: \.self) { preset in
                        Button(action: { calorieGoal = preset }) {
                            HStack {
                                Text("\(preset) calories")
                                Spacer()
                                if calorieGoal == preset {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.blue)
                                }
                            }
                        }
                        .foregroundColor(.primary)
                    }
                }

                Section {
                    Text("Your daily calorie goal depends on factors like age, gender, activity level, and weight goals. Consult a healthcare provider for personalized advice.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("Calorie Goal")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        onSave(calorieGoal)
                        dismiss()
                    }
                    .bold()
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

#Preview {
    FoodLogView()
        .environmentObject(FoodViewModel(context: PersistenceController.preview.container.viewContext))
}
