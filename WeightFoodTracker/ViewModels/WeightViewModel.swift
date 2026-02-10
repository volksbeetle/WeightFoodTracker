//
//  WeightViewModel.swift
//  WeightFoodTracker
//

import Foundation
import CoreData
import Combine

class WeightViewModel: ObservableObject {
    private let viewContext: NSManagedObjectContext

    @Published var weights: [Weight] = []
    @Published var goalWeight: Double = 70.0

    init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.viewContext = context
        fetchWeights()
        loadGoalWeight()
    }

    func fetchWeights() {
        let request: NSFetchRequest<Weight> = Weight.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Weight.date, ascending: false)]

        do {
            weights = try viewContext.fetch(request)
        } catch {
            print("Error fetching weights: \(error)")
            weights = []
        }
    }

    func addWeight(_ weightValue: Double, date: Date = Date(), notes: String? = nil) {
        let weight = Weight(context: viewContext)
        weight.id = UUID()
        weight.weight = weightValue
        weight.date = date
        weight.notes = notes

        save()
        fetchWeights()
    }

    func updateWeight(_ weight: Weight, newValue: Double, newDate: Date? = nil, newNotes: String? = nil) {
        weight.weight = newValue
        if let date = newDate {
            weight.date = date
        }
        if let notes = newNotes {
            weight.notes = notes
        }

        save()
        fetchWeights()
    }

    func deleteWeight(_ weight: Weight) {
        viewContext.delete(weight)
        save()
        fetchWeights()
    }

    func deleteWeights(at offsets: IndexSet) {
        for index in offsets {
            let weight = weights[index]
            viewContext.delete(weight)
        }
        save()
        fetchWeights()
    }

    private func save() {
        do {
            try viewContext.save()
        } catch {
            print("Error saving weight: \(error)")
        }
    }

    // MARK: - Goal Weight

    func setGoalWeight(_ goal: Double) {
        goalWeight = goal
        UserDefaults.standard.set(goal, forKey: "goalWeight")
    }

    private func loadGoalWeight() {
        let saved = UserDefaults.standard.double(forKey: "goalWeight")
        if saved > 0 {
            goalWeight = saved
        }
    }

    // MARK: - Statistics

    var latestWeight: Double? {
        weights.first?.weight
    }

    var weightChange: Double? {
        guard weights.count >= 2 else { return nil }
        return weights[0].weight - weights[1].weight
    }

    var averageWeight: Double? {
        guard !weights.isEmpty else { return nil }
        let total = weights.reduce(0.0) { $0 + $1.weight }
        return total / Double(weights.count)
    }

    var progressToGoal: Double? {
        guard let latest = latestWeight else { return nil }
        let startWeight = weights.last?.weight ?? latest
        let targetDiff = startWeight - goalWeight
        let currentDiff = startWeight - latest

        guard targetDiff != 0 else { return 1.0 }
        return min(max(currentDiff / targetDiff, 0), 1.0)
    }

    func weightsForPeriod(days: Int) -> [Weight] {
        let startDate = Date().daysAgo(days)
        return weights.filter { ($0.date ?? Date()) >= startDate }
    }

    var weeklyWeights: [Weight] {
        weightsForPeriod(days: 7)
    }

    var monthlyWeights: [Weight] {
        weightsForPeriod(days: 30)
    }
}
