//
//  MoodDistributionChart.swift
//  LunaCare
//
//  Donut chart of how often each mood was logged, with the most common mood in the centre.
//

import SwiftUI
import Charts

struct MoodShare: Identifiable {
    let mood: Mood
    let count: Int
    let fraction: Double
    var id: Mood { mood }
}

struct MoodDistributionChart: View {
    let shares: [MoodShare]
    /// Slice colour per mood, passed in so the chart matches the calendar's palette.
    let color: (Mood) -> Color

    private var topMood: Mood? {
        shares.max { $0.count < $1.count }?.mood
    }

    var body: some View {
        HStack(spacing: 20) {
            Chart(shares) { share in
                SectorMark(
                    angle: .value("Days", share.count),
                    innerRadius: .ratio(0.64),
                    angularInset: 2
                )
                .cornerRadius(6)
                .foregroundStyle(color(share.mood))
                .accessibilityLabel(share.mood.label)
                .accessibilityValue("\(share.count) days")
            }
            .chartBackground { _ in
                if let topMood {
                    Text(topMood.rawValue).font(.system(size: 34))
                }
            }
            .frame(width: 130, height: 130)

            VStack(alignment: .leading, spacing: 10) {
                ForEach(shares) { share in
                    HStack(spacing: 8) {
                        Circle()
                            .fill(color(share.mood))
                            .frame(width: 8, height: 8)
                        Text(share.mood.rawValue)
                        VStack(alignment: .leading, spacing: 0) {
                            Text(share.fraction, format: .percent.precision(.fractionLength(0)))
                                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                            Text(share.mood.label)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
