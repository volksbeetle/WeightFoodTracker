//
//  PersistenceController.swift
//  WeightFoodTracker
//

import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        let viewContext = result.container.viewContext

        // Create sample weight entries
        for i in 0..<7 {
            let weight = Weight(context: viewContext)
            weight.id = UUID()
            weight.weight = 75.0 - Double(i) * 0.2
            weight.date = Calendar.current.date(byAdding: .day, value: -i, to: Date())
            weight.notes = i == 0 ? "Starting fresh!" : nil
        }

        // Create sample food entries
        let foods = [
            ("Apple", 95, "breakfast"),
            ("Chicken Salad", 350, "lunch"),
            ("Pasta", 450, "dinner"),
            ("Yogurt", 150, "snack")
        ]

        for (name, calories, mealType) in foods {
            let food = FoodEntry(context: viewContext)
            food.id = UUID()
            food.name = name
            food.calories = Int32(calories)
            food.date = Date()
            food.mealType = mealType
        }

        do {
            try viewContext.save()
        } catch {
            let nsError = error as NSError
            fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
        }
        return result
    }()

    let container: NSPersistentContainer

    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "WeightFoodTracker")

        if inMemory {
            container.persistentStoreDescriptions.first!.url = URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { storeDescription, error in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    func save() {
        let context = container.viewContext

        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nsError = error as NSError
                print("Error saving context: \(nsError), \(nsError.userInfo)")
            }
        }
    }
}
