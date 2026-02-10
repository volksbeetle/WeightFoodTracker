//
//  FoodDetailView.swift
//  WeightFoodTracker
//

import SwiftUI

struct FoodDetailView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var viewModel: FoodViewModel

    let entry: FoodEntry

    @State private var isEditing = false
    @State private var editedName: String = ""
    @State private var editedCalories: Int = 0
    @State private var editedMealType: MealType = .lunch
    @State private var showDeleteConfirmation = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Photo
                if let photo = entry.photo {
                    Image(uiImage: photo)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxHeight: 300)
                        .cornerRadius(16)
                        .shadow(radius: 5)
                } else {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 200)
                        .overlay(
                            VStack {
                                Image(systemName: "fork.knife")
                                    .font(.largeTitle)
                                    .foregroundColor(.gray)
                                Text("No Photo")
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        )
                }

                // Details Card
                VStack(alignment: .leading, spacing: 16) {
                    if isEditing {
                        editingView
                    } else {
                        displayView
                    }
                }
                .padding()
                .background(Color(.systemBackground))
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.1), radius: 5)

                // Delete Button
                if !isEditing {
                    Button(action: { showDeleteConfirmation = true }) {
                        Label("Delete Entry", systemImage: "trash")
                            .foregroundColor(.red)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(12)
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Food Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(isEditing ? "Done" : "Edit") {
                    if isEditing {
                        saveChanges()
                    }
                    isEditing.toggle()
                }
            }
        }
        .onAppear {
            editedName = entry.unwrappedName
            editedCalories = Int(entry.calories)
            editedMealType = MealType(rawValue: entry.unwrappedMealType) ?? .lunch
        }
        .confirmationDialog(
            "Delete this food entry?",
            isPresented: $showDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete", role: .destructive) {
                viewModel.deleteFoodEntry(entry)
                dismiss()
            }
            Button("Cancel", role: .cancel) {}
        }
    }

    // MARK: - Display View

    private var displayView: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Name
            VStack(alignment: .leading, spacing: 4) {
                Text("Food")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(entry.unwrappedName)
                    .font(.title2.bold())
            }

            Divider()

            // Calories
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Calories")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    HStack(alignment: .firstTextBaseline) {
                        Text("\(entry.calories)")
                            .font(.title.bold())
                        Text("cal")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                }

                Spacer()

                // Meal Type
                VStack(alignment: .trailing, spacing: 4) {
                    Text("Meal")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    let mealType = MealType(rawValue: entry.unwrappedMealType) ?? .snack
                    Label(mealType.displayName, systemImage: mealType.icon)
                        .font(.headline)
                }
            }

            Divider()

            // Date & Time
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Date")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(entry.unwrappedDate.shortDateString)
                        .font(.headline)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 4) {
                    Text("Time")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(entry.unwrappedDate.timeString)
                        .font(.headline)
                }
            }
        }
    }

    // MARK: - Editing View

    private var editingView: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Name
            VStack(alignment: .leading, spacing: 4) {
                Text("Food Name")
                    .font(.caption)
                    .foregroundColor(.secondary)
                TextField("Food name", text: $editedName)
                    .textFieldStyle(.roundedBorder)
            }

            // Calories
            VStack(alignment: .leading, spacing: 4) {
                Text("Calories")
                    .font(.caption)
                    .foregroundColor(.secondary)
                HStack {
                    TextField("0", value: $editedCalories, format: .number)
                        .keyboardType(.numberPad)
                        .textFieldStyle(.roundedBorder)
                    Text("cal")
                        .foregroundColor(.secondary)
                }
            }

            // Meal Type
            VStack(alignment: .leading, spacing: 4) {
                Text("Meal Type")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Picker("Meal", selection: $editedMealType) {
                    ForEach(MealType.allCases, id: \.self) { type in
                        Label(type.displayName, systemImage: type.icon)
                            .tag(type)
                    }
                }
                .pickerStyle(.segmented)
            }
        }
    }

    private func saveChanges() {
        viewModel.updateFoodEntry(
            entry,
            name: editedName,
            calories: editedCalories,
            mealType: editedMealType
        )
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    let entry = FoodEntry(context: context)
    entry.id = UUID()
    entry.name = "Chicken Salad"
    entry.calories = 350
    entry.mealType = "lunch"
    entry.date = Date()

    return NavigationStack {
        FoodDetailView(entry: entry)
            .environmentObject(FoodViewModel(context: context))
    }
}
