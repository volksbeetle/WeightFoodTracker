//
//  FoodRecognitionView.swift
//  WeightFoodTracker
//

import SwiftUI

struct FoodRecognitionView: View {
    let image: UIImage?
    let recognizedFood: String?
    let confidence: Double
    let estimatedCalories: Int?

    let onSave: (String, Int, MealType) -> Void
    let onCancel: () -> Void

    @State private var foodName: String = ""
    @State private var calories: Int = 0
    @State private var mealType: MealType = .lunch
    @State private var showManualEntry = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Image Preview
                    if let image = image {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(maxHeight: 200)
                            .cornerRadius(12)
                    }

                    // Recognition Result
                    if let food = recognizedFood {
                        recognitionResultCard(food: food)
                    }

                    // Food Details Form
                    foodDetailsForm

                    // Similar Foods
                    if !foodName.isEmpty {
                        similarFoodsSection
                    }
                }
                .padding()
            }
            .navigationTitle("Food Detected")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        onCancel()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        onSave(foodName, calories, mealType)
                    }
                    .bold()
                    .disabled(foodName.isEmpty || calories <= 0)
                }
            }
            .onAppear {
                setupInitialValues()
            }
        }
    }

    // MARK: - Recognition Result Card

    private func recognitionResultCard(food: String) -> some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: "sparkles")
                    .foregroundColor(.yellow)
                Text("AI Detection")
                    .font(.headline)
                Spacer()
                Text("\(Int(confidence * 100))% confidence")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            Divider()

            HStack {
                VStack(alignment: .leading) {
                    Text("Detected:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(food)
                        .font(.title3.bold())
                }

                Spacer()

                if let aiCalories = estimatedCalories, aiCalories > 0 {
                    VStack(alignment: .trailing) {
                        Text("Est. Calories:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(aiCalories) cal")
                            .font(.title3.bold())
                            .foregroundColor(.green)
                        Text("AI estimate")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                } else if let suggestedCalories = CalorieDatabase.getCalories(for: food) {
                    VStack(alignment: .trailing) {
                        Text("Est. Calories:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(suggestedCalories) cal")
                            .font(.title3.bold())
                            .foregroundColor(.green)
                        Text("Database estimate")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }

            if confidence < 0.5 {
                HStack {
                    Image(systemName: "exclamationmark.triangle")
                        .foregroundColor(.orange)
                    Text("Low confidence - please verify")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }

    // MARK: - Food Details Form

    private var foodDetailsForm: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Food Details")
                .font(.headline)

            VStack(alignment: .leading, spacing: 8) {
                Text("Name")
                    .font(.caption)
                    .foregroundColor(.secondary)
                TextField("Food name", text: $foodName)
                    .textFieldStyle(.roundedBorder)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Calories")
                    .font(.caption)
                    .foregroundColor(.secondary)
                HStack {
                    TextField("0", value: $calories, format: .number)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                    Text("cal")
                        .foregroundColor(.secondary)
                }

                // Quick adjust buttons
                HStack {
                    ForEach([-50, -25, 25, 50], id: \.self) { adjustment in
                        Button(action: {
                            calories = max(0, calories + adjustment)
                        }) {
                            Text(adjustment > 0 ? "+\(adjustment)" : "\(adjustment)")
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
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Meal Type")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Picker("Meal", selection: $mealType) {
                    ForEach(MealType.allCases, id: \.self) { type in
                        Label(type.displayName, systemImage: type.icon)
                            .tag(type)
                    }
                }
                .pickerStyle(.segmented)
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }

    // MARK: - Similar Foods Section

    private var similarFoodsSection: some View {
        let suggestions = CalorieDatabase.searchFoods(matching: foodName).prefix(4)

        return Group {
            if !suggestions.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Similar Foods")
                        .font(.headline)

                    ForEach(Array(suggestions), id: \.name) { item in
                        Button(action: {
                            foodName = item.name
                            calories = item.calories
                        }) {
                            HStack {
                                Text(item.name)
                                Spacer()
                                Text("\(item.calories) cal")
                                    .foregroundColor(.secondary)
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding()
                            .background(Color(.tertiarySystemBackground))
                            .cornerRadius(8)
                        }
                        .foregroundColor(.primary)
                    }
                }
            }
        }
    }

    // MARK: - Setup

    private func setupInitialValues() {
        if let food = recognizedFood {
            foodName = food
            if let aiCalories = estimatedCalories, aiCalories > 0 {
                calories = aiCalories
            } else if let suggestedCalories = CalorieDatabase.getCalories(for: food) {
                calories = suggestedCalories
            }
        }

        // Auto-select meal type based on time of day
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 10 {
            mealType = .breakfast
        } else if hour < 14 {
            mealType = .lunch
        } else if hour < 17 {
            mealType = .snack
        } else {
            mealType = .dinner
        }
    }
}

#Preview {
    FoodRecognitionView(
        image: nil,
        recognizedFood: "Apple",
        confidence: 0.85,
        estimatedCalories: 95,
        onSave: { _, _, _ in },
        onCancel: {}
    )
}
