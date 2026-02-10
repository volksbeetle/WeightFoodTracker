//
//  DashboardView.swift
//  WeightFoodTracker
//

import SwiftUI
import Charts

struct DashboardView: View {
    @EnvironmentObject var weightViewModel: WeightViewModel
    @EnvironmentObject var foodViewModel: FoodViewModel

    @State private var showAddWeight = false
    @State private var showAddFood = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Today's Summary
                    todaySummaryCard

                    // Quick Actions
                    quickActionsCard

                    // Calorie Progress
                    calorieProgressCard

                    // Weight Trend
                    weightTrendCard

                    // Weekly Stats
                    weeklyStatsCard
                }
                .padding()
            }
            .navigationTitle("Dashboard")
            .sheet(isPresented: $showAddWeight) {
                AddWeightView()
                    .environmentObject(weightViewModel)
            }
            .sheet(isPresented: $showAddFood) {
                AddFoodView()
                    .environmentObject(foodViewModel)
            }
        }
    }

    // MARK: - Today's Summary Card

    private var todaySummaryCard: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Today's Summary")
                    .font(.headline)
                Spacer()
                Text(Date().shortDateString)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            HStack(spacing: 20) {
                // Current Weight
                VStack {
                    Image(systemName: "scalemass.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                    if let weight = weightViewModel.latestWeight {
                        Text("\(weight.weightFormatted)")
                            .font(.title2.bold())
                        Text("kg")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    } else {
                        Text("--")
                            .font(.title2.bold())
                    }
                }
                .frame(maxWidth: .infinity)

                Divider()
                    .frame(height: 60)

                // Calories Consumed
                VStack {
                    Image(systemName: "flame.fill")
                        .font(.title2)
                        .foregroundColor(.orange)
                    Text("\(foodViewModel.todaysCalories)")
                        .font(.title2.bold())
                    Text("/ \(foodViewModel.dailyCalorieGoal) cal")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)

                Divider()
                    .frame(height: 60)

                // Remaining
                VStack {
                    Image(systemName: foodViewModel.caloriesRemaining >= 0 ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(foodViewModel.caloriesRemaining >= 0 ? .green : .red)
                    Text("\(abs(foodViewModel.caloriesRemaining))")
                        .font(.title2.bold())
                    Text(foodViewModel.caloriesRemaining >= 0 ? "remaining" : "over")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
            }
        }
        .cardStyle()
    }

    // MARK: - Quick Actions Card

    private var quickActionsCard: some View {
        HStack(spacing: 16) {
            Button(action: { showAddWeight = true }) {
                VStack {
                    Image(systemName: "plus.circle.fill")
                        .font(.title)
                    Text("Add Weight")
                        .font(.caption)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue.opacity(0.1))
                .foregroundColor(.blue)
                .cornerRadius(12)
            }

            Button(action: { showAddFood = true }) {
                VStack {
                    Image(systemName: "fork.knife.circle.fill")
                        .font(.title)
                    Text("Log Food")
                        .font(.caption)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.green.opacity(0.1))
                .foregroundColor(.green)
                .cornerRadius(12)
            }

            NavigationLink(destination: CameraView().environmentObject(foodViewModel)) {
                VStack {
                    Image(systemName: "camera.circle.fill")
                        .font(.title)
                    Text("Scan Food")
                        .font(.caption)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.orange.opacity(0.1))
                .foregroundColor(.orange)
                .cornerRadius(12)
            }
        }
    }

    // MARK: - Calorie Progress Card

    private var calorieProgressCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Calorie Progress")
                .font(.headline)

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 24)

                    RoundedRectangle(cornerRadius: 8)
                        .fill(progressColor)
                        .frame(width: min(geometry.size.width * foodViewModel.calorieProgress, geometry.size.width), height: 24)
                }
            }
            .frame(height: 24)

            // Meal breakdown
            HStack {
                ForEach(MealType.allCases, id: \.self) { mealType in
                    let calories = foodViewModel.caloriesForMealType(mealType)
                    VStack {
                        Image(systemName: mealType.icon)
                            .foregroundColor(.secondary)
                        Text("\(calories)")
                            .font(.caption.bold())
                        Text(mealType.displayName)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .cardStyle()
    }

    private var progressColor: Color {
        let progress = foodViewModel.calorieProgress
        if progress < 0.75 {
            return .green
        } else if progress < 1.0 {
            return .yellow
        } else {
            return .red
        }
    }

    // MARK: - Weight Trend Card

    private var weightTrendCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Weight Trend")
                    .font(.headline)
                Spacer()
                if let change = weightViewModel.weightChange {
                    HStack(spacing: 4) {
                        Image(systemName: change >= 0 ? "arrow.up" : "arrow.down")
                        Text("\(abs(change).weightFormatted) kg")
                    }
                    .font(.caption)
                    .foregroundColor(change >= 0 ? .red : .green)
                }
            }

            if weightViewModel.weeklyWeights.isEmpty {
                Text("No weight data yet")
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding()
            } else {
                WeightChartView(weights: weightViewModel.weeklyWeights)
                    .frame(height: 150)
            }
        }
        .cardStyle()
    }

    // MARK: - Weekly Stats Card

    private var weeklyStatsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Weekly Stats")
                .font(.headline)

            HStack {
                VStack(alignment: .leading) {
                    Text("Avg. Calories")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(foodViewModel.averageDailyCalories)")
                        .font(.title3.bold())
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading) {
                    Text("Avg. Weight")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    if let avg = weightViewModel.averageWeight {
                        Text("\(avg.weightFormatted) kg")
                            .font(.title3.bold())
                    } else {
                        Text("--")
                            .font(.title3.bold())
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                VStack(alignment: .leading) {
                    Text("Entries")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(foodViewModel.todaysEntries.count) today")
                        .font(.title3.bold())
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .cardStyle()
    }
}

#Preview {
    DashboardView()
        .environmentObject(WeightViewModel(context: PersistenceController.preview.container.viewContext))
        .environmentObject(FoodViewModel(context: PersistenceController.preview.container.viewContext))
}
