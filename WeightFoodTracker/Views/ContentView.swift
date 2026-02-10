//
//  ContentView.swift
//  WeightFoodTracker
//

import SwiftUI

struct ContentView: View {
    @StateObject private var weightViewModel = WeightViewModel()
    @StateObject private var foodViewModel = FoodViewModel()

    var body: some View {
        TabView {
            DashboardView()
                .environmentObject(weightViewModel)
                .environmentObject(foodViewModel)
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar.fill")
                }

            WeightListView()
                .environmentObject(weightViewModel)
                .tabItem {
                    Label("Weight", systemImage: "scalemass.fill")
                }

            FoodLogView()
                .environmentObject(foodViewModel)
                .tabItem {
                    Label("Food", systemImage: "fork.knife")
                }

            CameraView()
                .environmentObject(foodViewModel)
                .tabItem {
                    Label("Scan", systemImage: "camera.fill")
                }
        }
    }
}

#Preview {
    ContentView()
        .environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
