//
//  WeightFoodTrackerApp.swift
//  WeightFoodTracker
//
//  Main entry point for the Weight & Food Tracker app
//

import SwiftUI

@main
struct WeightFoodTrackerApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
