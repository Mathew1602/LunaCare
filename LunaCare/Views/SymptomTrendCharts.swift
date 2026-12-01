//
//  SymptomTrendCharts.swift
//  LunaCare
//
//  Monthly symptom charts for the Symptom Calendar: one symptom's severity over time,
//  and how often each symptom was logged.
//

import SwiftUI
import Charts

struct SymptomTrendPoint: Identifiable {
    let day: Date
    let severity: Int
    var id: Date { day }
}

struct SymptomFrequency: Identifiable {
    let name: String
    let days: Int
    let averageSeverity: Double
    var id: String { name }
}

// MARK: - Severity over time

struct SymptomTrendChart: View {
    let points: [SymptomTrendPoint]
    let range: ClosedRange<Date>
    /// Dot colour per severity, passed in so the chart matches the calendar's palette.
    let color: (Double) -> Color
    /// Tapping the chart selects the nearest logged day.
    let onSelect: (Date) -> Void

    @State private var rawSelection: Date?

    /// Coral at the top (severe) fading to mint at the bottom (mild): the reverse of the mood chart.
    private let fill = LinearGradient(
        colors: [
            Color(red: 0.95, green: 0.45, blue: 0.42).opacity(0.35),
            Color(red: 1.00, green: 0.75, blue: 0.55).opacity(0.22),
            Color(red: 0.50, green: 0.80, blue: 0.70).opacity(0.30)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    var body: some View {
        Chart(points) { point in
            AreaMark(
                x: .value("Day", point.day, unit: .day),
                yStart: .value("Base", 0),
                yEnd: .value("Severity", point.severity)
            )
            .interpolationMethod(.catmullRom)
            .foregroundStyle(fill)
            .alignsMarkStylesWithPlotArea()

            LineMark(
                x: .value("Day", point.day, unit: .day),
                y: .value("Severity", point.severity)
            )
            .interpolationMethod(.catmullRom)
            .foregroundStyle(Color(.systemIndigo))
            .lineStyle(StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))

            PointMark(
                x: .value("Day", point.day, unit: .day),
                y: .value("Severity", point.severity)
            )
            .symbolSize(28)
            .foregroundStyle(color(Double(point.severity)))
            .accessibilityLabel(point.day.formatted(.dateTime.month().day()))
            .accessibilityValue("Severity \(point.severity) of 10")
        }
        .chartXScale(domain: range)
        .chartYScale(domain: 0...10)
        .chartYAxis {
            AxisMarks(position: .leading, values: [2, 6, 9]) { value in
                AxisValueLabel {
                    if let level = value.as(Int.self) {
                        Text(level <= 2 ? "Low" : level <= 6 ? "Med" : "High")
                            .font(.caption2)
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

// MARK: - How often each symptom was logged

struct SymptomFrequencyChart: View {
    let items: [SymptomFrequency]
    /// Bar colour from the symptom's average severity.
    let color: (Double) -> Color

    var body: some View {
        Chart(items) { item in
            BarMark(
                x: .value("Days", item.days),
                y: .value("Symptom", item.name)
            )
            .cornerRadius(6)
            .foregroundStyle(color(item.averageSeverity))
            .annotation(position: .trailing) {
                Text(item.days == 1 ? "1 day" : "\(item.days) days")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .chartXAxis(.hidden)
        .chartYAxis {
            AxisMarks { AxisValueLabel().font(.caption) }
        }
        .frame(height: CGFloat(items.count) * 34 + 8)
    }
}
