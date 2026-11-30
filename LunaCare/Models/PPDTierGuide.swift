//
//  PPDTierGuide.swift
//  LunaCare
//
//  Created by Mathew Boyd on 2026-11-29.
//

import Foundation

extension PPDRiskTier {
    var nextSteps: [String] {
        switch self {
        case .low:
            return [
                "Keep doing a quick mood check-in each day.",
                "Protect your rest where you can — short naps count.",
                "Watch for low mood or anxiety that lasts longer than two weeks.",
                "Keep your regular postpartum check-ups."
            ]
        case .medium:
            return [
                "Log your mood every day for the next two weeks.",
                "Tell someone you trust how you've been feeling.",
                "Bring up your mood at your next check-up or postnatal visit.",
                "If you've connected a provider, share your LunaCare health report with them."
            ]
        case .high:
            return [
                "Contact your healthcare provider this week to talk about how you're feeling.",
                "Share your LunaCare health report so they can see your recent patterns.",
                "Reach out to Postpartum Support International for a helpline or support group.",
                "If you feel unsafe or think about harming yourself or your baby, call or text 9-8-8 or call 9-1-1 now."
            ]
        }
    }

    var tips: [RecoveryTip] {
        typealias L = RecoveryTipLibrary
        switch self {
        case .low:
            return [
                RecoveryTip(
                    title: "Baby blues are common",
                    body: "Mood swings, tearfulness, and feeling overwhelmed in the first two weeks after birth are common and usually pass on their own.",
                    sourceIDs: [L.acogPPD.id, L.nhsPostnatalDepression.id]
                ),
                RecoveryTip(
                    title: "Rest and movement support mood",
                    body: "Getting rest when you can and adding gentle activity like walking may help your energy and mood.",
                    sourceIDs: [L.nhsSleepTiredness.id, L.acogExercise.id]
                ),
                RecoveryTip(
                    title: "Know when to ask for help",
                    body: "If low mood, anxiety, or trouble bonding with your baby lasts more than two weeks, talk to your healthcare provider.",
                    sourceIDs: [L.acogPPD.id]
                )
            ]
        case .medium:
            return [
                RecoveryTip(
                    title: "Postpartum depression is treatable",
                    body: "It's a common medical condition, not a personal failing. The earlier it's recognized, the sooner you can start feeling better.",
                    sourceIDs: [L.acogPPD.id, L.nhsPostnatalDepression.id]
                ),
                RecoveryTip(
                    title: "Talking helps",
                    body: "Sharing how you feel with a partner, friend, or family member — and accepting practical help — can ease the load.",
                    sourceIDs: [L.nhsPostnatalDepression.id]
                ),
                RecoveryTip(
                    title: "You're not alone",
                    body: "Postpartum Support International runs free online support groups and can connect you with local help.",
                    sourceIDs: [L.psiGetHelp.id]
                )
            ]
        case .high:
            return [
                RecoveryTip(
                    title: "Effective treatment exists",
                    body: "Talk therapy, medication, or both can treat postpartum depression. Some medications are safe while breastfeeding — ask your provider.",
                    sourceIDs: [L.acogPPD.id, L.nhsPostnatalDepression.id]
                ),
                RecoveryTip(
                    title: "Get support between appointments",
                    body: "Postpartum Support International offers a helpline and specialist support for new parents while you wait to see your provider.",
                    sourceIDs: [L.psiGetHelp.id]
                ),
                RecoveryTip(
                    title: "Crisis help, any time",
                    body: "If you're having thoughts of suicide or of harming yourself or your baby, call or text 9-8-8 — free, confidential, 24/7 across Canada.",
                    sourceIDs: [L.crisisLine988.id]
                )
            ]
        }
    }

    var sources: [TipSource] {
        let ids = Set(tips.flatMap(\.sourceIDs))
        return RecoveryTipLibrary.sources.filter { ids.contains($0.id) }
    }
}
