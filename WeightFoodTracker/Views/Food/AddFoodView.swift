//
//  AddFoodView.swift
//  WeightFoodTracker
//

import SwiftUI

struct AddFoodView: View {
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var viewModel: FoodViewModel

    @State private var foodName: String = ""
    @State private var calories: Int = 0
    @State private var mealType: MealType = .lunch
    @State private var date: Date
    @State private var searchResults: [(name: String, calories: Int)] = []
    @State private var showImagePicker = false
    @State private var selectedImage: UIImage?
    @State private var sourceType: UIImagePickerController.SourceType = .photoLibrary

    init(selectedDate: Date = Date()) {
        _date = State(initialValue: selectedDate)
    }

    var body: some View {
        NavigationStack {
            Form {
                // Photo Section
                Section("Photo (Optional)") {
                    if let image = selectedImage {
                        HStack {
                            Image(uiImage: image)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: 100, height: 100)
                                .cornerRadius(12)

                            Spacer()

                            Button("Remove") {
                                selectedImage = nil
                            }
                            .foregroundColor(.red)
                        }
                    } else {
                        HStack {
                            Button(action: {
                                sourceType = .camera
                                showImagePicker = true
                            }) {
                                Label("Camera", systemImage: "camera")
                            }
                            .disabled(!UIImagePickerController.isSourceTypeAvailable(.camera))

                            Spacer()

                            Button(action: {
                                sourceType = .photoLibrary
                                showImagePicker = true
                            }) {
                                Label("Photos", systemImage: "photo")
                            }
                        }
                    }
                }

                // Food Details Section
                Section("Food Details") {
                    TextField("Food name", text: $foodName)
                        .onChange(of: foodName) { newValue in
                            if newValue.count >= 2 {
                                searchResults = CalorieDatabase.searchFoods(matching: newValue)
                            } else {
                                searchResults = []
                            }
                        }

                    HStack {
                        Text("Calories")
                        Spacer()
                        TextField("0", value: $calories, format: .number)
                            .keyboardType(.numberPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 100)
                        Text("cal")
                            .foregroundColor(.secondary)
                    }

                    Picker("Meal", selection: $mealType) {
                        ForEach(MealType.allCases, id: \.self) { type in
                            Label(type.displayName, systemImage: type.icon)
                                .tag(type)
                        }
                    }
                }

                // Search Results
                if !searchResults.isEmpty {
                    Section("Suggestions") {
                        ForEach(searchResults.prefix(5), id: \.name) { result in
                            Button(action: {
                                foodName = result.name
                                calories = result.calories
                                searchResults = []
                            }) {
                                HStack {
                                    Text(result.name)
                                    Spacer()
                                    Text("\(result.calories) cal")
                                        .foregroundColor(.secondary)
                                }
                            }
                            .foregroundColor(.primary)
                        }
                    }
                }

                // Date & Time
                Section("Date & Time") {
                    DatePicker("Date", selection: $date, displayedComponents: [.date, .hourAndMinute])
                }

                // Quick Calories
                Section("Quick Add Calories") {
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 8) {
                        ForEach([50, 100, 150, 200, 250, 300, 400, 500], id: \.self) { value in
                            Button(action: {
                                calories += value
                            }) {
                                Text("+\(value)")
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 6)
                                    .background(Color.green.opacity(0.1))
                                    .foregroundColor(.green)
                                    .cornerRadius(6)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .navigationTitle("Add Food")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Save") {
                        saveFood()
                    }
                    .bold()
                    .disabled(foodName.isEmpty || calories <= 0)
                }
            }
            .sheet(isPresented: $showImagePicker) {
                ImagePicker(image: $selectedImage, sourceType: sourceType)
            }
        }
    }

    private func saveFood() {
        viewModel.addFoodEntry(
            name: foodName,
            calories: calories,
            mealType: mealType,
            photo: selectedImage,
            date: date
        )
        dismiss()
    }
}

#Preview {
    AddFoodView()
        .environmentObject(FoodViewModel(context: PersistenceController.preview.container.viewContext))
}
