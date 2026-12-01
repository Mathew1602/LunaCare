//
//  MoodTrendChart.swift
//  LunaCare
//
//  Smooth line chart of daily mood over a soft green (good) to coral (hard) background.
//

import SwiftUI
import Charts

struct MoodTrendPoint: Identifiable {
    let day: Date
    let mood: Mood
    var id: Date { day }
}

struct MoodTrendChart: View {
    let points: [MoodTrendPoint]
    let range: ClosedRange<Date>
    /// Dot colour per mood, passed in so the chart matches the calendar's palette.
    let color: (Mood) -> Color
    /// Tapping the chart selects the nearest logged day.
    let onSelect: (Date) -> Void

    @State private var rawSelection: Date?

    private static let lowest = 0.5
    private static let highest = 5.5

    /// Green at the top (good days) fading to coral at the bottom (hard days).
    private let fill = LinearGradient(
        colors: [
            Color(red: 0.50, green: 0.80, blue: 0.55).opacity(0.40),
            Color(red: 0.50, green: 0.66, blue: 0.95).opacity(0.18),
            Color(red: 0.95, green: 0.45, blue: 0.42).opacity(0.35)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    var body: some View {
        Chart(points) { point in
            AreaMark(
                x: .value("Day", point.day, unit: .day),
                yStart: .value("Base", Self.lowest),
                yEnd: .value("Mood", Double(point.mood.level))
            )
            .interpolationMethod(.catmullRom)
            .foregroundStyle(fill)
            .alignsMarkStylesWithPlotArea()

            LineMark(
                x: .value("Day", point.day, unit: .day),
                y: .value("Mood", point.mood.level)
            )
            .interpolationMethod(.catmullRom)
            .foregroundStyle(Color(.systemIndigo))
            .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))

            PointMark(
                x: .value("Day", point.day, unit: .day),
                y: .value("Mood", point.mood.level)
            )
            .symbolSize(28)
            .foregroundStyle(color(point.mood))
            .accessibilityLabel(point.day.formatted(.dateTime.month().day()))
            .accessibilityValue(point.mood.label)
        }
        .chartXScale(domain: range)
        .chartYScale(domain: Self.lowest...Self.highest)
        .chartYAxis {
            AxisMarks(position: .leading, values: [1, 3, 5]) { value in
                AxisValueLabel {
                    if let level = value.as(Int.self),
                       let mood = Mood.allCases.first(where: { $0.level == level }) {
                        Text(mood.rawValue).font(.system(size: 12))
                    }
                }
            }
        }
        .chartXAxis {
            AxisMarks(values: .stride(by: .day, count: 7)) {
                AxisValueLabel(format: .dateTime.month(.abbreviated).day())
            }
        }
        .chartXSelection(value: $rawSelection)
        .onChange(of: rawSelection) { _, date in
            guard let date, let nearest = nearestDay(to: date) else { return }
            onSelect(nearest)
        }
        .frame(height: 170)
    }

    private func nearestDay(to date: Date) -> Date? {
        points.min { abs($0.day.timeIntervalSince(date)) < abs($1.day.timeIntervalSince(date)) }?.day
    }
}
