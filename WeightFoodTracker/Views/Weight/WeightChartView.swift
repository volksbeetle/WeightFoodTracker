//
//  WeightChartView.swift
//  WeightFoodTracker
//

import SwiftUI
import Charts

struct WeightChartView: View {
    let weights: [Weight]

    var body: some View {
        if weights.isEmpty {
            EmptyStateView(
                title: "No Data",
                systemImage: "chart.line.uptrend.xyaxis",
                description: "Add weight entries to see your trend"
            )
        } else {
            Chart {
                ForEach(sortedWeights) { weight in
                    LineMark(
                        x: .value("Date", weight.unwrappedDate),
                        y: .value("Weight", weight.weight)
                    )
                    .foregroundStyle(Color.blue.gradient)
                    .interpolationMethod(.catmullRom)

                    AreaMark(
                        x: .value("Date", weight.unwrappedDate),
                        y: .value("Weight", weight.weight)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.blue.opacity(0.3), Color.blue.opacity(0.0)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .interpolationMethod(.catmullRom)

                    PointMark(
                        x: .value("Date", weight.unwrappedDate),
                        y: .value("Weight", weight.weight)
                    )
                    .foregroundStyle(Color.blue)
                    .symbolSize(30)
                }
            }
            .chartYScale(domain: yAxisDomain)
            .chartXAxis {
                AxisMarks(values: .stride(by: .day, count: xAxisStride)) { value in
                    AxisGridLine()
                    AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let weight = value.as(Double.self) {
                            Text("\(weight.weightFormatted)")
                        }
                    }
                }
            }
        }
    }

    private var sortedWeights: [Weight] {
        weights.sorted { ($0.date ?? Date()) < ($1.date ?? Date()) }
    }

    private var yAxisDomain: ClosedRange<Double> {
        let values = weights.map { $0.weight }
        guard let min = values.min(), let max = values.max() else {
            return 60...80
        }

        let padding = (max - min) * 0.1
        let minPadding = Swift.max(padding, 1.0) // At least 1kg padding

        return (min - minPadding)...(max + minPadding)
    }

    private var xAxisStride: Int {
        let count = weights.count
        if count <= 7 {
            return 1
        } else if count <= 14 {
            return 2
        } else {
            return Swift.max(count / 7, 1)
        }
    }
}

// MARK: - Calorie Chart View

struct CalorieChartView: View {
    let data: [Date: Int]
    let goal: Int

    var body: some View {
        Chart {
            // Goal line
            RuleMark(y: .value("Goal", goal))
                .foregroundStyle(Color.orange.opacity(0.7))
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [5, 5]))
                .annotation(position: .top, alignment: .trailing) {
                    Text("Goal")
                        .font(.caption2)
                        .foregroundColor(.orange)
                }

            ForEach(sortedData, id: \.date) { item in
                BarMark(
                    x: .value("Date", item.date, unit: .day),
                    y: .value("Calories", item.calories)
                )
                .foregroundStyle(item.calories <= goal ? Color.green.gradient : Color.red.gradient)
                .cornerRadius(4)
            }
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .day)) { value in
                AxisValueLabel(format: .dateTime.weekday(.abbreviated))
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading)
        }
    }

    private var sortedData: [(date: Date, calories: Int)] {
        data.map { (date: $0.key, calories: $0.value) }
            .sorted { $0.date < $1.date }
    }
}

#Preview {
    VStack {
        WeightChartView(weights: [])
            .frame(height: 200)
            .padding()

        CalorieChartView(
            data: [
                Date().daysAgo(6): 1800,
                Date().daysAgo(5): 2100,
                Date().daysAgo(4): 1950,
                Date().daysAgo(3): 2200,
                Date().daysAgo(2): 1700,
                Date().daysAgo(1): 2000,
                Date(): 1500
            ],
            goal: 2000
        )
        .frame(height: 200)
        .padding()
    }
}
