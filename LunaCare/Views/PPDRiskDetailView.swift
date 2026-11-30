//
//  PPDRiskDetailView.swift
//  LunaCare
//
//  Created by Mathew Boyd on 2026-11-29.
//

import SwiftUI

struct PPDRiskDetailView: View {
    let score: Double

    private var tier: PPDRiskTier { PPDRiskTier(score: score) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                scoreHeader

                nextStepsSection

                VStack(alignment: .leading, spacing: 16) {
                    Text("Helpful reading")
                        .font(.headline)
                    CitedTipCards(tips: tier.tips, sources: tier.sources, tint: tier.color)
                    TipSourcesList(sources: tier.sources)
                }

                Text("The PPD model score is a screening signal based on your recent data — not a diagnosis. Only a healthcare provider can diagnose postpartum depression. Contact your provider with any concerns.")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
        .navigationTitle("PPD Risk")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var scoreHeader: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("PPD model score", systemImage: "brain.head.profile")
                    .font(.headline)
                Spacer()
                Text(tier.title)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(tier.color, in: Capsule())
                Text("\(PPDRiskTier.percent(score))%")
                    .font(.system(.title2, design: .rounded, weight: .bold))
                    .foregroundColor(tier.color)
            }

            ProgressView(value: score, total: 1)
                .tint(tier.color)

            Text(tier.summary)
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)

            Text(PPDRiskTier.rangeDescription)
                .font(.caption2.monospacedDigit())
                .foregroundColor(.secondary)
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(tier.color.opacity(0.08))
        )
    }

    private var nextStepsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Next steps")
                .font(.headline)
            ForEach(Array(tier.nextSteps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .top, spacing: 12) {
                    Text("\(index + 1)")
                        .font(.caption.weight(.bold).monospacedDigit())
                        .foregroundColor(.white)
                        .frame(width: 24, height: 24)
                        .background(tier.color, in: Circle())
                    Text(step)
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 18)
                .fill(Color(.secondarySystemGroupedBackground))
        )
    }
}

#Preview("Low") {
    NavigationStack { PPDRiskDetailView(score: 0.35) }
}

#Preview("Medium") {
    NavigationStack { PPDRiskDetailView(score: 0.70) }
}

#Preview("High") {
    NavigationStack { PPDRiskDetailView(score: 0.90) }
}
