//
//  RecoveryTip.swift
//  LunaCare
//
//  Created by Mathew Boyd on 2026-11-29.
//

import Foundation

typealias RecoveryTip = NewbornTip

enum RecoveryTipLibrary {
    private static func source(_ title: String, _ publisher: String, _ url: String) -> TipSource {
        TipSource(title: title, publisher: publisher, url: URL(string: url)!)
    }

    static let nhsSleepTiredness = source(
        "Sleep and tiredness after having a baby",
        "NHS",
        "https://www.nhs.uk/conditions/baby/support-and-services/sleep-and-tiredness-after-having-a-baby/"
    )
    static let nhsPostPregnancyBody = source(
        "Your post-pregnancy body",
        "NHS",
        "https://www.nhs.uk/conditions/baby/support-and-services/your-post-pregnancy-body/"
    )
    static let nhsPostnatalCheck = source(
        "Your 6-week postnatal check",
        "NHS",
        "https://www.nhs.uk/conditions/baby/support-and-services/your-6-week-postnatal-check/"
    )
    static let nhsPostnatalDepression = source(
        "Postnatal depression",
        "NHS",
        "https://www.nhs.uk/mental-health/conditions/post-natal-depression/overview/"
    )
    static let acogPPD = source(
        "Postpartum Depression (FAQ)",
        "American College of Obstetricians and Gynecologists",
        "https://www.acog.org/womens-health/faqs/postpartum-depression"
    )
    static let acogExercise = source(
        "Exercise After Pregnancy (FAQ)",
        "American College of Obstetricians and Gynecologists",
        "https://www.acog.org/womens-health/faqs/exercise-after-pregnancy"
    )
    static let cdcHearHer = source(
        "Hear Her – Urgent Maternal Warning Signs",
        "Centers for Disease Control and Prevention",
        "https://www.cdc.gov/hearher/maternal-warning-signs/index.html"
    )
    static let psiGetHelp = source(
        "Get Help",
        "Postpartum Support International",
        "https://postpartum.net/get-help/"
    )
    static let crisisLine988 = source(
        "9-8-8: Suicide Crisis Helpline",
        "Centre for Addiction and Mental Health (CAMH)",
        "https://988.ca/"
    )

    static let sources: [TipSource] = [
        nhsSleepTiredness, nhsPostPregnancyBody, nhsPostnatalCheck, nhsPostnatalDepression,
        acogPPD, acogExercise, cdcHearHer, psiGetHelp, crisisLine988
    ]

    static let tips: [InsightCategory: [RecoveryTip]] = [
        .sleep: [
            RecoveryTip(
                title: "Rest when your baby sleeps",
                body: "Newborns wake often, so short naps during the day can help make up for broken nights. Let chores wait when you can.",
                sourceIDs: [nhsSleepTiredness.id]
            ),
            RecoveryTip(
                title: "Share the night shift",
                body: "If you have a partner or support person, take turns with night feeds or settling. If you're breastfeeding, they can bring baby to you or handle changes and burping.",
                sourceIDs: [nhsSleepTiredness.id]
            ),
            RecoveryTip(
                title: "Make it easier to fall back asleep",
                body: "Go to bed early when you can, keep the room dark and quiet, and avoid caffeine or screens close to bedtime.",
                sourceIDs: [nhsSleepTiredness.id]
            ),
            RecoveryTip(
                title: "When tiredness needs a check-up",
                body: "Exhaustion that doesn't ease with rest, or trouble sleeping even when your baby is asleep, can be a sign of postpartum depression or anemia. Mention it to your provider.",
                sourceIDs: [nhsSleepTiredness.id, acogPPD.id]
            )
        ],
        .mood: [
            RecoveryTip(
                title: "Baby blues or something more",
                body: "Mood swings and tearfulness in the first two weeks are common. If low mood, anxiety, or hopelessness lasts longer than two weeks or gets worse, talk to your healthcare provider.",
                sourceIDs: [acogPPD.id, nhsPostnatalDepression.id]
            ),
            RecoveryTip(
                title: "Tell someone you trust",
                body: "Sharing how you feel with a partner, friend, or family member can ease the load. Accepting help is part of recovery, not a failure.",
                sourceIDs: [nhsPostnatalDepression.id]
            ),
            RecoveryTip(
                title: "Connect with postpartum support",
                body: "Postpartum Support International offers a helpline, online support groups, and help finding local care for new parents.",
                sourceIDs: [psiGetHelp.id]
            ),
            RecoveryTip(
                title: "Get help right away if you feel unsafe",
                body: "If you have thoughts of harming yourself or your baby, call or text 9-8-8 any time, or call 9-1-1.",
                sourceIDs: [crisisLine988.id, cdcHearHer.id]
            )
        ],
        .activity: [
            RecoveryTip(
                title: "Start with gentle walks",
                body: "If your pregnancy and birth were uncomplicated, light activity like walking can usually begin a few days after delivery, building up slowly as you feel ready.",
                sourceIDs: [acogExercise.id]
            ),
            RecoveryTip(
                title: "Pelvic floor exercises",
                body: "Squeeze and lift the muscles you'd use to stop peeing, hold for a few seconds, then relax. Doing a few sets daily can help with bladder control and recovery.",
                sourceIDs: [nhsPostPregnancyBody.id]
            ),
            RecoveryTip(
                title: "Check in before intense exercise",
                body: "After a C-section or a complicated birth, ask your provider when it's safe to return to more intense workouts. Many people wait until their postnatal check.",
                sourceIDs: [acogExercise.id, nhsPostnatalCheck.id]
            ),
            RecoveryTip(
                title: "Movement can lift your mood",
                body: "Regular, comfortable activity may help your energy, sleep, and mood. Small amounts count — rest is okay too.",
                sourceIDs: [acogExercise.id]
            )
        ],
        .symptoms: [
            RecoveryTip(
                title: "Know which bleeding is normal",
                body: "Bleeding after birth slowly lightens over several weeks. Soaking more than one pad an hour or passing large clots is an urgent warning sign — seek care right away.",
                sourceIDs: [nhsPostPregnancyBody.id, cdcHearHer.id]
            ),
            RecoveryTip(
                title: "Eat and drink regularly",
                body: "Keep easy snacks and water nearby, especially if you're breastfeeding. Regular meals help with energy and recovery.",
                sourceIDs: [nhsSleepTiredness.id]
            ),
            RecoveryTip(
                title: "Hair shedding is usually temporary",
                body: "Many people notice more hair loss a few months after birth as hormone levels change. It typically settles on its own.",
                sourceIDs: [nhsPostPregnancyBody.id]
            ),
            RecoveryTip(
                title: "Fatigue that won't lift",
                body: "Extreme tiredness, along with dizziness or a racing heart, can point to anemia or another problem. Raise it at your postnatal check or sooner if it worries you.",
                sourceIDs: [nhsPostnatalCheck.id, cdcHearHer.id]
            )
        ],
        .heart: [
            RecoveryTip(
                title: "Slow down when you can",
                body: "Your body is still recovering. Rest, fluids, and lighter days can help when your readings suggest extra strain.",
                sourceIDs: [nhsSleepTiredness.id]
            ),
            RecoveryTip(
                title: "Urgent warning signs",
                body: "Chest pain, trouble breathing, a racing or pounding heart, severe headache, or vision changes after birth need emergency care. Call 9-1-1.",
                sourceIDs: [cdcHearHer.id]
            ),
            RecoveryTip(
                title: "Bring trends to your check-up",
                body: "Wearable readings vary. If a change keeps showing up, share it with your provider at your postnatal check.",
                sourceIDs: [nhsPostnatalCheck.id]
            )
        ]
    ]
}

extension InsightCategory {
    var recoveryTips: [RecoveryTip] { RecoveryTipLibrary.tips[self] ?? [] }

    var recoverySources: [TipSource] {
        let ids = Set(recoveryTips.flatMap(\.sourceIDs))
        return RecoveryTipLibrary.sources.filter { ids.contains($0.id) }
    }

    var relatedNewbornTopics: [NewbornTipCategory] {
        switch self {
        case .sleep: return [.sleep]
        case .mood: return [.sleep, .feeding]
        case .symptoms: return [.feeding]
        case .activity: return [.milestones]
        case .heart, .body: return []
        }
    }
}
