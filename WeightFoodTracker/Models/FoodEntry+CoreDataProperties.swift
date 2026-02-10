//
//  FoodEntry+CoreDataProperties.swift
//  WeightFoodTracker
//

import Foundation
import CoreData
import UIKit

extension FoodEntry {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<FoodEntry> {
        return NSFetchRequest<FoodEntry>(entityName: "FoodEntry")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var name: String?
    @NSManaged public var calories: Int32
    @NSManaged public var photoData: Data?
    @NSManaged public var date: Date?
    @NSManaged public var mealType: String?

    public var unwrappedId: UUID {
        id ?? UUID()
    }

    public var unwrappedName: String {
        name ?? "Unknown Food"
    }

    public var unwrappedDate: Date {
        date ?? Date()
    }

    public var unwrappedMealType: String {
        mealType ?? "snack"
    }

    public var photo: UIImage? {
        if let data = photoData {
            return UIImage(data: data)
        }
        return nil
    }
}

extension FoodEntry: Identifiable {

}

enum MealType: String, CaseIterable {
    case breakfast = "breakfast"
    case lunch = "lunch"
    case dinner = "dinner"
    case snack = "snack"

    var displayName: String {
        rawValue.capitalized
    }

    var icon: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "moon.fill"
        case .snack: return "leaf.fill"
        }
    }
}
