//
//  InsightsOverviewView.swift
//  LunaCare
//
//  Created by Fernanda Battig on 2025-10-19.
//



import SwiftUI
import Charts

// MARK: - Palette
private extension Color {
    static let lcLavender      = Color(red: 0.74, green: 0.68, blue: 0.95)
    static let lcLavenderSoft  = Color(red: 0.96, green: 0.95, blue: 0.99)
    static let lcCardShadow    = Color.black.opacity(0.08)
}

// MARK: - Categories

enum InsightCategory: String, CaseIterable, Hashable {
    case heart       = "Heart & Recovery"
    case sleep       = "Sleep Quality"
    case mood        = "Mood & Stress"
    case activity    = "Daily Movement"
    case symptoms    = "Symptoms"
    case body        = "Body Measurements"

    var description: String {
        switch self {
        case .heart:   return "How well your body is recovering and balancing stress."
        case .sleep:   return "Your rest, continuity, and nightly restoration."
        case .mood:    return "Emotional regulation and stress patterns across the week."
        case .activity:return "Activity balance supporting circulation and metabolism."
        case .symptoms:return "Changes in your manually recorded symptom check-ins."
        case .body:    return "Changes in body measurements recorded in Apple Health."
        }
    }

    var icon: String {
        switch self {
        case .heart: return "❤️"
        case .sleep: return "🌙"
        case .mood: return "🧠"
        case .activity: return "🚶‍♀️"
        case .symptoms: return "📝"
        case .body: return "⚖️"
        }
    }

    var tint: Color {
        switch self {
        case .heart: return Color(red: 0.82, green: 0.35, blue: 0.48)
        case .sleep: return Color(red: 0.48, green: 0.40, blue: 0.78)
        case .mood: return Color(red: 0.80, green: 0.56, blue: 0.31)
        case .activity: return Color(red: 0.25, green: 0.61, blue: 0.48)
        case .symptoms: return Color(red: 0.78, green: 0.48, blue: 0.38)
        case .body: return Color(red: 0.34, green: 0.53, blue: 0.68)
        }
    }

    func matches(_ metric: String) -> Bool {
        let lower = metric.lowercased()

        switch self {
        case .heart:
            return [
                "resting heart rate", "average heart rate", "walking heart rate",
                "heart rate variability", "respiratory rate", "blood oxygen", "vo2 max"
            ].contains(lower)
        case .sleep:
            return [
                "sleep hours", "deep sleep hours", "rem sleep hours", "core sleep hours",
                "sleep efficiency", "wake after sleep onset"
            ].contains(lower)
        case .mood:
            return lower == "mood score"
        case .activity:
            return [
                "steps", "walking distance", "flights climbed", "active energy",
                "basal energy", "exercise minutes", "stand hours"
            ].contains(lower)
        case .symptoms:
            return [
                "fatigue", "bleeding", "hair loss", "appetite issues", "sleep trouble"
            ].contains(lower)
        case .body:
            return lower == "weight"
        }
    }
}

// MARK: - View

private struct ManualMetricDailyAverage: Identifiable {
    let date: Date
    let average: Double

    var id: Date { date }
}

struct InsightsOverviewView: View {
    @EnvironmentObject var vm: InsightsViewModel
    @State private var selectedManualMetric = InsightMetric.mood.label

    var body: some View {
        ScrollView {
            VStack(spacing: 22) {
                header

                if !vm.isLoading, let score = vm.ppdRiskScore {
                    NavigationLink {
                        PPDRiskDetailView(score: score)
                    } label: {
                        InsightRiskScoreCard(score: score, tier: PPDRiskTier(score: score))
                    }
                    .buttonStyle(.plain)
                }

                if !vm.isLoading, let error = vm.errorMessage {
                    Label(error, systemImage: "exclamationmark.triangle")
                        .font(.footnote)
                        .foregroundColor(.orange)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                if vm.isLoading {
                    ProgressView("Analyzing your data…")
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 48)

                } else {
                    if !vm.insights.isEmpty {
                        summaryCard
                    }

                    if !vm.metricCoverage.isEmpty {
                        dataCoverageCard
                    }

                    if !vm.recentManualCheckIns.isEmpty {
                        recentManualCheckInsCard
                    }

                    if vm.insights.isEmpty && !vm.hasAlerts && !vm.hasRiskScore {
                        emptyState
                    }

                    ForEach(InsightCategory.allCases, id: \.self) { category in
                        let filtered = vm.insights.filter { category.matches($0.metric) }

                        if !filtered.isEmpty {
                            InsightCategorySection(
                                category: category,
                                insights: filtered
                            )
                            .environmentObject(vm)
                        }
                    }

                    if !vm.insights.isEmpty {
                        actions
                    }
                }

                if !vm.isLoading, let message = vm.riskAssessmentMessage {
                    Label(message, systemImage: "info.circle")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(14)
                        .background(Color.lcLavenderSoft)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .task { await vm.loadInsights(includeRiskAssessment: true) }
        .refreshable { await vm.loadInsights(includeRiskAssessment: true) }
        .onChange(of: vm.recentManualMetricLabels) { _, labels in
            if !labels.contains(selectedManualMetric), let first = labels.first {
                selectedManualMetric = first
            }
        }
        .navigationTitle("Insights")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                alertsToolbarLink
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Insights")
                        .font(.system(.largeTitle, design: .rounded, weight: .bold))
                    Text("Your health patterns, week by week.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                Spacer(minLength: 8)
                Image(systemName: "waveform.path.ecg")
                    .font(.title2.weight(.semibold))
                    .foregroundStyle(Color.lcLavender)
                    .frame(width: 48, height: 48)
                    .background(Color.lcLavenderSoft, in: RoundedRectangle(cornerRadius: 16))
            }

            HStack(spacing: 8) {
                Label("Apple Health", systemImage: "applewatch")
                Label("Mood & symptoms", systemImage: "heart.text.square")
            }
            .font(.caption.weight(.medium))
            .foregroundColor(.secondary)

            if vm.isGuestMode {
                Label("Local data only", systemImage: "internaldrive")
                    .font(.caption2.weight(.medium))
                    .foregroundColor(.secondary)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color(.systemGray6), in: Capsule())
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.top, 12)
    }

    private var alertsToolbarLink: some View {
        NavigationLink {
            HealthAlertsView()
                .environmentObject(vm)
        } label: {
            Image(systemName: vm.hasAlerts && vm.alertCount == 0 ? "bell.badge" : "bell")
                .symbolRenderingMode(.palette)
                .foregroundStyle(vm.hasAlerts && vm.alertCount == 0 ? Color.red : Color.primary, Color.primary)
                .overlay(alignment: .topTrailing) {
                    if vm.alertCount > 0 {
                        Text("\(vm.alertCount)")
                            .font(.caption2.weight(.bold).monospacedDigit())
                            .foregroundColor(.white)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 1)
                            .background(Color.red, in: Capsule())
                            .offset(x: 10, y: -8)
                    }
                }
        }
        .disabled(vm.isLoading)
        .accessibilityLabel(vm.alertCount > 0 ? "Alerts, \(vm.alertCount) active" : "Alerts")
    }

    private var summaryCard: some View {
        HStack(spacing: 14) {
            Image(systemName: "chart.xyaxis.line")
                .font(.title2.weight(.semibold))
                .foregroundColor(.white)
                .frame(width: 48, height: 48)
                .background(
                    LinearGradient(
                        colors: [Color.lcLavender, Color.purple.opacity(0.8)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    in: RoundedRectangle(cornerRadius: 15)
                )

            VStack(alignment: .leading, spacing: 4) {
                Text("\(vm.insights.count) trends ready")
                    .font(.headline)
                Text("Compared with the previous 7-day period")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer(minLength: 0)
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
                .font(.title3)
        }
        .padding(16)
        .background(.background, in: RoundedRectangle(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .stroke(Color.lcLavender.opacity(0.18), lineWidth: 1)
        }
        .shadow(color: .lcCardShadow, radius: 12, y: 5)
    }

    private var dataCoverageCard: some View {
        return VStack(alignment: .leading, spacing: 10) {
            Label("Data coverage", systemImage: "calendar.badge.clock")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(Color.lcLavender)

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label("Apple Health & device metrics", systemImage: "heart.text.square")
                        .font(.caption.weight(.semibold))
                    Spacer()
                    Text("\(vm.readyHealthMetricCount)/\(vm.availableHealthMetricCount) ready")
                        .font(.caption.weight(.bold).monospacedDigit())
                        .foregroundColor(.secondary)
                }
                if vm.availableHealthMetricCount > 0 {
                    ProgressView(
                        value: Double(vm.readyHealthMetricCount),
                        total: Double(vm.availableHealthMetricCount)
                    )
                    .tint(Color.lcLavender)
                    DisclosureGroup("Available metrics") {
                        VStack(alignment: .leading, spacing: 7) {
                            ForEach(vm.healthMetricCoverage) { item in
                                MetricCoverageRow(item: item)
                            }
                        }
                        .padding(.top, 8)
                    }
                    .font(.caption)
                } else {
                    Text("No health-device metrics recorded in these 14 days.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            Divider()

            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Label("Mood & symptom check-ins", systemImage: "face.smiling")
                        .font(.caption.weight(.semibold))
                    Spacer()
                    Text("\(vm.readyManualMetricCount)/\(vm.availableManualMetricCount) ready")
                        .font(.caption.weight(.bold).monospacedDigit())
                        .foregroundColor(.secondary)
                }
                if vm.manualCheckInCoverage.isEmpty {
                    Text("No mood or symptom check-ins recorded in these 14 days.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    ForEach(vm.manualCheckInCoverage) { item in
                        MetricCoverageRow(item: item)
                    }
                }
            }

            Text("Only metric types with recorded data in these 14 days are included in each total. A trend needs valid readings on at least 5 distinct days in both 7-day periods; today's check-ins count in the current period.")
                .font(.caption)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(15)
        .background(.background, in: RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.lcLavender.opacity(0.15), lineWidth: 1)
        }
    }

    private var recentManualCheckInsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Recent check-ins", systemImage: "chart.bar.xaxis")
                .font(.headline)

            Text("Daily averages for the last 14 days. Only days you logged are plotted; no values are filled in for missing days.")
                .font(.caption)
                .foregroundColor(.secondary)

            Picker("Check-in metric", selection: $selectedManualMetric) {
                ForEach(vm.recentManualMetricLabels, id: \.self) { metric in
                    Text(metric.capitalized).tag(metric)
                }
            }
            .pickerStyle(.menu)
            .tint(Color.lcLavender)

            if selectedMetricDailyAverages.isEmpty {
                Text("No entries for this metric in the last 14 days.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, minHeight: 110)
            } else {
                Chart(selectedMetricDailyAverages) { point in
                    BarMark(
                        x: .value("Day", point.date, unit: .day),
                        y: .value("Daily average", point.average)
                    )
                    .foregroundStyle(Color.lcLavender.gradient)
                    .cornerRadius(4)
                }
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 5)) {
                        AxisValueLabel(format: .dateTime.month(.abbreviated).day())
                    }
                }
                .frame(height: 150)
            }

            DisclosureGroup("Day-by-day history") {
                VStack(spacing: 0) {
                    ForEach(last14Days, id: \.self) { date in
                        let readings = readings(on: date)
                        HStack(alignment: .top, spacing: 12) {
                            Text(date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()))
                                .font(.caption.weight(.semibold))
                                .frame(width: 105, alignment: .leading)
                            if readings.isEmpty {
                                Text("No check-ins recorded")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            } else {
                                VStack(alignment: .leading, spacing: 3) {
                                    ForEach(readings) { reading in
                                        Text("\(reading.metric.capitalized): \(reading.value, specifier: "%.0f")")
                                            .font(.caption)
                                    }
                                }
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(.vertical, 7)
                        if date != last14Days.last {
                            Divider()
                        }
                    }
                }
                .padding(.top, 8)
            }
            .font(.subheadline.weight(.medium))
        }
        .padding(16)
        .background(.background, in: RoundedRectangle(cornerRadius: 18))
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .stroke(Color.lcLavender.opacity(0.15), lineWidth: 1)
        }
    }

    private var selectedMetricDailyAverages: [ManualMetricDailyAverage] {
        vm.recentManualCheckIns.compactMap { day in
            let values = day.readings
                .filter { $0.metric == selectedManualMetric }
                .map(\.value)
            guard !values.isEmpty else { return nil }
            return ManualMetricDailyAverage(
                date: day.date,
                average: values.reduce(0, +) / Double(values.count)
            )
        }
        .sorted { $0.date < $1.date }
    }

    private var last14Days: [Date] {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: Date())
        return (0..<14).compactMap {
            calendar.date(byAdding: .day, value: -$0, to: today)
        }
    }

    private func readings(on date: Date) -> [ManualCheckInReading] {
        vm.recentManualCheckIns.first(where: { $0.date == date })?.readings ?? []
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 30, weight: .medium))
                .foregroundColor(Color.lcLavender)
                .frame(width: 68, height: 68)
                .background(Color.lcLavenderSoft, in: Circle())

            VStack(spacing: 7) {
                Text("Your trends are taking shape")
                    .font(.headline)
                Text("Insights appear when a metric has data on at least 5 days in each of two 7-day periods. Today's check-ins count in the current period.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if vm.recentManualCheckIns.isEmpty {
                Label("Sync Apple Health or keep logging check-ins", systemImage: "arrow.triangle.2.circlepath")
                    .font(.caption.weight(.medium))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.top, 2)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.horizontal, 22)
        .padding(.vertical, 30)
        .background(.background, in: RoundedRectangle(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .stroke(Color.lcLavender.opacity(0.2), style: StrokeStyle(lineWidth: 1, dash: [6]))
        }
        .padding(.top, 8)
    }

    private var actions: some View {
        NavigationLink {
            RecommendationsView()
                .environmentObject(vm)
        } label: {
            Text("View Recommendations")
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(Color.lcLavender)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .shadow(color: .lcCardShadow, radius: 10, y: 6)
        }
    }
}

struct MetricCoverageRow: View {
    let item: InsightCoverageItem

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: item.coverage.isSufficient ? "checkmark.circle" : "calendar")
                .foregroundColor(item.coverage.isSufficient ? .green : .secondary)
            Text(item.metric.label.capitalized)
                .lineLimit(1)
            Spacer(minLength: 4)
            Text("\(item.coverage.lastWeekDays)/7 current · \(item.coverage.previousWeekDays)/7 previous")
                .monospacedDigit()
                .foregroundColor(.secondary)
        }
        .font(.caption)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Category Section

private struct InsightCategorySection: View {
    @EnvironmentObject var vm: InsightsViewModel

    let category: InsightCategory
    let insights: [WeeklyInsight]

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(spacing: 12) {
                Text(category.icon)
                    .font(.title3)
                    .frame(width: 42, height: 42)
                    .background(category.tint.opacity(0.14), in: RoundedRectangle(cornerRadius: 14))

                VStack(alignment: .leading, spacing: 3) {
                    Text(category.rawValue)
                        .font(.headline)
                    Text(category.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
                Text("\(insights.count)")
                    .font(.caption.weight(.bold))
                    .foregroundColor(category.tint)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(category.tint.opacity(0.12), in: Capsule())
            }

            ForEach(insights) { insight in
                NavigationLink {
                    InsightsDetailView(
                        category: category,
                        insights: insights
                    ).environmentObject(vm)
                } label: {
                    InsightCard(insight: insight, tint: category.tint)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(.secondarySystemGroupedBackground))
                .shadow(color: .lcCardShadow.opacity(0.6), radius: 10, y: 4)
        )
    }
}

// MARK: - Sparkline Card

private struct InsightCard: View {
    @EnvironmentObject var vm: InsightsViewModel

    let insight: WeeklyInsight
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text(insight.metric.capitalized)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.primary)
                Spacer(minLength: 8)
                Label(insight.direction.capitalized, systemImage: directionSymbol)
                    .font(.caption2.weight(.semibold))
                    .foregroundColor(tint)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 5)
                    .background(tint.opacity(0.12), in: Capsule())
            }

            HStack(alignment: .center, spacing: 12) {
                weeklyValue(title: "Previous week", value: insight.prev7Avg)
                Image(systemName: "arrow.right")
                    .font(.caption.weight(.bold))
                    .foregroundColor(Color(uiColor: .tertiaryLabel))
                weeklyValue(title: "Last week", value: insight.last7Avg)
                Spacer(minLength: 0)
                MiniChart(last: insight.last7Avg, prev: insight.prev7Avg, tint: tint)
                    .frame(width: 64)
            }

            Text(insight.text)
                .font(.caption)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            if let coverage = vm.coverage(for: insight.metric) {
                Label(
                    "Data coverage: \(coverage.previousWeekDays)/7 days previous, \(coverage.lastWeekDays)/7 days current",
                    systemImage: coverage.isSufficient ? "checkmark.circle" : "exclamationmark.circle"
                )
                .font(.caption2.weight(.medium))
                .foregroundColor(coverage.isSufficient ? tint : .secondary)
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemBackground))
        )
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color(.separator).opacity(0.18), lineWidth: 1)
        }
    }

    private var directionSymbol: String {
        switch insight.direction {
        case "higher": return "arrow.up.right"
        case "lower": return "arrow.down.right"
        default: return "arrow.right"
        }
    }

    private func weeklyValue(title: String, value: Double) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
            Text(String(format: "%.1f", value))
                .font(.system(.title3, design: .rounded, weight: .semibold))
                .monospacedDigit()
                .foregroundColor(.primary)
        }
    }
}

// MARK: - Tiny Chart

private struct MiniChart: View {
    let last: Double
    let prev: Double
    let tint: Color

    var body: some View {
        Chart {
            LineMark(x: .value("Week", 0), y: .value("Average", prev))
                .foregroundStyle(tint)
                .symbol(.circle)
            LineMark(x: .value("Week", 1), y: .value("Average", last))
                .foregroundStyle(tint)
                .symbol(.circle)
        }
        .chartLegend(.hidden)
        .chartXAxis(.hidden)
        .chartYAxis(.hidden)
        .chartYScale(domain: chartDomain)
        .frame(height: 38)
    }

    private var chartDomain: ClosedRange<Double> {
        let low = min(prev, last)
        let high = max(prev, last)
        let padding = max(max((high - low) * 0.3, abs(high) * 0.03), 0.1)
        return (low - padding)...(high + padding)
    }
}

private struct InsightRiskScoreCard: View {
    let score: Double
    let tier: PPDRiskTier

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("PPD model score", systemImage: "brain.head.profile")
                    .font(.subheadline.bold())
                    .foregroundColor(.primary)
                Spacer()
                Text(tier.title)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(tier.color, in: Capsule())
                Text("\(PPDRiskTier.percent(score))%")
                    .font(.system(.title3, design: .rounded, weight: .bold))
                    .foregroundColor(tier.color)
            }

            ProgressView(value: score, total: 1)
                .tint(tier.color)

            Text("\(tier.summary) Open to view details.")
                .font(.caption)
                .foregroundColor(.secondary)

            Text("Raw model output—not verified confidence or a diagnosis.")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.lcLavenderSoft)
                .shadow(color: .lcCardShadow, radius: 8, y: 4)
        )
    }
}

#if DEBUG
@MainActor
private func overviewPreview(_ vm: InsightsViewModel) -> some View {
    NavigationStack {
        InsightsOverviewView()
    }
    .environmentObject(vm)
    .environmentObject(AuthViewModel())
    .environmentObject(AppEnvironment.shared)
}

#Preview("Populated") {
    overviewPreview(.preview())
}

#Preview("High risk") {
    overviewPreview(.preview(ppdRiskScore: 0.82))
}

#Preview("Empty") {
    overviewPreview(.preview(insights: [], ppdRiskScore: nil))
}
#endif
