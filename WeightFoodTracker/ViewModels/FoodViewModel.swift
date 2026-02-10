//
//  FoodViewModel.swift
//  WeightFoodTracker
//

import Foundation
import CoreData
import UIKit

class FoodViewModel: ObservableObject {
    private let viewContext: NSManagedObjectContext

    @Published var foodEntries: [FoodEntry] = []
    @Published var dailyCalorieGoal: Int = 2000

    init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.viewContext = context
        fetchFoodEntries()
        loadCalorieGoal()
    }

    func fetchFoodEntries() {
        let request: NSFetchRequest<FoodEntry> = FoodEntry.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \FoodEntry.date, ascending: false)]

        do {
            foodEntries = try viewContext.fetch(request)
        } catch {
            print("Error fetching food entries: \(error)")
            foodEntries = []
        }
    }

    func addFoodEntry(
        name: String,
        calories: Int,
        mealType: MealType,
        photo: UIImage? = nil,
        date: Date = Date()
    ) {
        let entry = FoodEntry(context: viewContext)
        entry.id = UUID()
        entry.name = name
        entry.calories = Int32(calories)
        entry.mealType = mealType.rawValue
        entry.date = date

        if let photo = photo {
            entry.photoData = photo.compressed(quality: 0.7)
        }

        save()
        fetchFoodEntries()
    }

    func updateFoodEntry(
        _ entry: FoodEntry,
        name: String? = nil,
        calories: Int? = nil,
        mealType: MealType? = nil,
        photo: UIImage? = nil
    ) {
        if let name = name {
            entry.name = name
        }
        if let calories = calories {
            entry.calories = Int32(calories)
        }
        if let mealType = mealType {
            entry.mealType = mealType.rawValue
        }
        if let photo = photo {
            entry.photoData = photo.compressed(quality: 0.7)
        }

        save()
        fetchFoodEntries()
    }

    func deleteFoodEntry(_ entry: FoodEntry) {
        viewContext.delete(entry)
        save()
        fetchFoodEntries()
    }

    func deleteFoodEntries(at offsets: IndexSet, from entries: [FoodEntry]) {
        for index in offsets {
            let entry = entries[index]
            viewContext.delete(entry)
        }
        save()
        fetchFoodEntries()
    }

    private func save() {
        do {
            try viewContext.save()
        } catch {
            print("Error saving food entry: \(error)")
        }
    }

    // MARK: - Calorie Goal

    func setDailyCalorieGoal(_ goal: Int) {
        dailyCalorieGoal = goal
        UserDefaults.standard.set(goal, forKey: "dailyCalorieGoal")
    }

    private func loadCalorieGoal() {
        let saved = UserDefaults.standard.integer(forKey: "dailyCalorieGoal")
        if saved > 0 {
            dailyCalorieGoal = saved
        }
    }

    // MARK: - Statistics

    func entriesForDate(_ date: Date) -> [FoodEntry] {
        let startOfDay = date.startOfDay
        let endOfDay = date.endOfDay

        return foodEntries.filter { entry in
            guard let entryDate = entry.date else { return false }
            return entryDate >= startOfDay && entryDate <= endOfDay
        }
    }

    var todaysEntries: [FoodEntry] {
        entriesForDate(Date())
    }

    var todaysCalories: Int {
        todaysEntries.reduce(0) { $0 + Int($1.calories) }
    }

    var caloriesRemaining: Int {
        dailyCalorieGoal - todaysCalories
    }

    var calorieProgress: Double {
        guard dailyCalorieGoal > 0 else { return 0 }
        return Double(todaysCalories) / Double(dailyCalorieGoal)
    }

    func caloriesForDate(_ date: Date) -> Int {
        entriesForDate(date).reduce(0) { $0 + Int($1.calories) }
    }

    func entriesForMealType(_ mealType: MealType, on date: Date = Date()) -> [FoodEntry] {
        entriesForDate(date).filter { $0.mealType == mealType.rawValue }
    }

    func caloriesForMealType(_ mealType: MealType, on date: Date = Date()) -> Int {
        entriesForMealType(mealType, on: date).reduce(0) { $0 + Int($1.calories) }
    }

    var weeklyCalories: [Date: Int] {
        var result: [Date: Int] = [:]
        for i in 0..<7 {
            let date = Date().daysAgo(i).startOfDay
            result[date] = caloriesForDate(date)
        }
        return result
    }

    var averageDailyCalories: Int {
        let total = weeklyCalories.values.reduce(0, +)
        let daysWithData = weeklyCalories.values.filter { $0 > 0 }.count
        guard daysWithData > 0 else { return 0 }
        return total / daysWithData
    }
}
