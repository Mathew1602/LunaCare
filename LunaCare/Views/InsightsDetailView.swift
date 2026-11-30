//
//  InsightsDetailView.swift
//  LunaCare
//
//  Restored & updated by Fernanda Battig on 2025-11-07
//


import SwiftUI
import Charts

struct InsightsDetailView: View {
    @EnvironmentObject var vm: InsightsViewModel

    let category: InsightCategory
    let insights: [WeeklyInsight]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                headerSection

                VStack(alignment: .leading, spacing: 18) {
                    Text("Week-to-week trends")
                        .font(.headline)

                    ForEach(insights) { item in
                        InsightBreakdownCard(insight: item)
                    }
                }

                if !adverseInsights.isEmpty && !category.recoveryTips.isEmpty {
                    RecoveryGuideSection(category: category, adverseInsights: adverseInsights)
                }

                Spacer(minLength: 20)
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 32)
        }
        .navigationTitle("Insight Details")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var adverseInsights: [WeeklyInsight] {
        insights.filter(RecommendationEngine.needsRecoveryGuide)
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("\(category.icon) \(category.rawValue)")
                .font(.system(.title, design: .rounded).bold())

            Text(category.description)
                .font(.system(size: 14))
                .foregroundColor(.secondary)
        }
    }
}


// MARK: - Insight Breakdown Card

private struct InsightBreakdownCard: View {
    @EnvironmentObject var vm: InsightsViewModel

    let insight: WeeklyInsight

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {

            HStack {
                Text(insight.metric.capitalized)
                    .font(.headline)

                Spacer()

                Label(insight.direction.capitalized, systemImage: directionSymbol)
                    .font(.subheadline.bold())
                    .foregroundColor(directionColor)
            }

            MetricWeeklyChart(insight: insight)
                .frame(height: 150)

            HStack {
                Text("Previous 7 days: \(String(format: "%.2f", insight.prev7Avg))")
                Spacer()
                Text("Current 7 days: \(String(format: "%.2f", insight.last7Avg))")
            }
            .font(.caption.monospacedDigit())
            .foregroundColor(.secondary)

            Text(insight.text)
                .font(.footnote)
                .foregroundColor(.secondary)

            if let coverage = vm.coverage(for: insight.metric) {
                Label(
                    "\(coverage.previousWeekDays)/7 days previous · \(coverage.lastWeekDays)/7 days current",
                    systemImage: coverage.isSufficient ? "checkmark.circle" : "exclamationmark.circle"
                )
                .font(.caption2)
                .foregroundColor(coverage.isSufficient ? .green : .secondary)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color(.systemGray6).opacity(0.75))
        )
    }

    private var directionSymbol: String {
        switch insight.direction {
        case "higher": return "arrow.up.right"
        case "lower": return "arrow.down.right"
        default: return "arrow.right"
        }
    }

    private var directionColor: Color {
        guard let metric = InsightMetric.allCases.first(where: {
            $0.label.caseInsensitiveCompare(insight.metric) == .orderedSame
        }), let higherIsBetter = metric.higherIsBetter else {
            return .secondary
        }

        if insight.direction == "about the same" {
            return .secondary
        }
        let isImprovement = (insight.direction == "higher" && higherIsBetter) ||
            (insight.direction == "lower" && !higherIsBetter)
        return isImprovement ? .green : .orange
    }
}

private struct MetricWeeklyChart: View {
    let insight: WeeklyInsight

    var body: some View {
        Chart {
            LineMark(
                x: .value("Week", "Previous"),
                y: .value("Average", insight.prev7Avg)
            )
            .foregroundStyle(.purple)
            .symbol(.circle)
            LineMark(
                x: .value("Week", "Last"),
                y: .value("Average", insight.last7Avg)
            )
            .foregroundStyle(.purple)
            .symbol(.circle)
        }
        .chartLegend(.hidden)
        .chartXAxis {
            AxisMarks(values: ["Previous", "Last"]) { value in
                AxisValueLabel()
            }
        }
        .chartYAxis {
            AxisMarks(position: .leading)
        }
        .chartYScale(domain: chartDomain)
    }

    private var chartDomain: ClosedRange<Double> {
        let low = min(insight.prev7Avg, insight.last7Avg)
        let high = max(insight.prev7Avg, insight.last7Avg)
        let padding = max((high - low) * 0.25, abs(high) * 0.03, 0.1)
        return (low - padding)...(high + padding)
    }
}

//Recovery guide preivews
struct RecoveryGuideSection: View {
    let category: InsightCategory
    let adverseInsights: [WeeklyInsight]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Label("Recovery guide", systemImage: "leaf")
                    .font(.headline)
                    .foregroundColor(category.tint)
                Text(reasonText)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            CitedTipCards(tips: category.recoveryTips, sources: category.recoverySources, tint: category.tint)

            if !category.relatedNewbornTopics.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Related newborn tips")
                        .font(.subheadline.weight(.semibold))
                    ForEach(category.relatedNewbornTopics) { topic in
                        NavigationLink {
                            NewbornTipDetailView(category: topic)
                        } label: {
                            HStack(spacing: 10) {
                                Image(systemName: topic.icon)
                                    .foregroundColor(Color(.systemIndigo))
                                    .frame(width: 24)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(topic.rawValue)
                                        .font(.subheadline)
                                        .foregroundColor(.primary)
                                    Text(topic.summary)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                Spacer(minLength: 0)
                                Image(systemName: "chevron.right")
                                    .font(.caption.weight(.bold))
                                    .foregroundColor(.secondary)
                            }
                            .padding(12)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color(.systemGray6))
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            TipSourcesList(sources: category.recoverySources)

            Text("General information based on published guidance — not medical advice. Contact your healthcare provider with any concerns, or call 9-1-1 in an emergency.")
                .font(.caption2)
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(.secondarySystemGroupedBackground))
        )
        .overlay {
            RoundedRectangle(cornerRadius: 18)
                .stroke(category.tint.opacity(0.2), lineWidth: 1)
        }
    }

    private var reasonText: String {
        let changes = adverseInsights.map { "your \($0.metric) was \($0.direction)" }
        return "Because " + ListFormatter.localizedString(byJoining: changes) + " than the previous week, here are some ideas that may help."
    }
}

struct CitedTipCards: View {
    let tips: [RecoveryTip]
    let sources: [TipSource]
    let tint: Color

    var body: some View {
        ForEach(tips) { tip in
            VStack(alignment: .leading, spacing: 6) {
                Text(tip.title)
                    .font(.subheadline.weight(.semibold))
                Text(tip.body)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Text(citationLabel(for: tip))
                    .font(.caption2)
                    .foregroundColor(Color(.systemIndigo))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(tint.opacity(0.08))
            )
        }
    }

    private func citationLabel(for tip: RecoveryTip) -> String {
        let numbers = sources.enumerated()
            .filter { tip.sourceIDs.contains($0.element.id) }
            .map { "[\($0.offset + 1)]" }
        return "Source " + numbers.joined(separator: " ")
    }
}

struct TipSourcesList: View {
    let sources: [TipSource]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Sources")
                .font(.subheadline.weight(.semibold))
            ForEach(Array(sources.enumerated()), id: \.element.id) { index, source in
                Link(destination: source.url) {
                    HStack(alignment: .top, spacing: 8) {
                        Text("[\(index + 1)]")
                            .font(.caption.monospacedDigit())
                            .foregroundColor(.secondary)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(source.publisher)
                                .font(.caption.weight(.semibold))
                                .foregroundColor(.primary)
                            Text(source.title)
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.leading)
                        }
                        Spacer(minLength: 0)
                        Image(systemName: "arrow.up.right.square")
                            .font(.caption)
                            .foregroundColor(Color(.systemIndigo))
                    }
                }
            }
        }
    }
}

#if DEBUG
@MainActor
private func detailPreview(_ category: InsightCategory, _ insights: [WeeklyInsight]) -> some View {
    NavigationStack {
        InsightsDetailView(category: category, insights: insights)
    }
    .environmentObject(InsightsViewModel.preview(insights: insights))
}

#Preview("Sleep tips") {
    detailPreview(.sleep, InsightsPreviewData.sleepAdverse)
}

#Preview("Mood tips") {
    detailPreview(.mood, InsightsPreviewData.moodAdverse)
}

#Preview("Activity tips") {
    detailPreview(.activity, InsightsPreviewData.activityAdverse)
}

#Preview("Symptoms tips") {
    detailPreview(.symptoms, InsightsPreviewData.symptomsAdverse)
}

#Preview("Heart tips") {
    detailPreview(.heart, InsightsPreviewData.heartAdverse)
}

#Preview("Activity minor dip – no guide") {
    detailPreview(.activity, InsightsPreviewData.activityMinor)
}

#Preview("Activity improving – no guide") {
    detailPreview(.activity, InsightsPreviewData.activityImproving)
}

#Preview("Recovery guide only") {
    NavigationStack {
        ScrollView {
            RecoveryGuideSection(category: .sleep, adverseInsights: InsightsPreviewData.sleepAdverse)
                .padding()
        }
    }
}
#endif
