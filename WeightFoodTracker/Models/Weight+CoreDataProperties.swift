//
//  Weight+CoreDataProperties.swift
//  WeightFoodTracker
//

import Foundation
import CoreData

extension Weight {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Weight> {
        return NSFetchRequest<Weight>(entityName: "Weight")
    }

    @NSManaged public var id: UUID?
    @NSManaged public var weight: Double
    @NSManaged public var date: Date?
    @NSManaged public var notes: String?

    public var unwrappedId: UUID {
        id ?? UUID()
    }

    public var unwrappedDate: Date {
        date ?? Date()
    }

    public var unwrappedNotes: String {
        notes ?? ""
    }
}

extension Weight: Identifiable {

}
