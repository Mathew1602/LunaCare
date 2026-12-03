//
//  LegalDocument.swift
//  LunaCare
//
//  Terms of Use and Privacy Policy shown at sign-up and in Settings.
//

import Foundation

enum LegalDocument: String, Identifiable, CaseIterable {
    case terms, privacy

    /// Saved with the account when the user agrees. Bump it when the text changes materially,
    /// so the app knows to ask again.
    static let currentVersion = "2026-12-03"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .terms:   return "Terms of Use"
        case .privacy: return "Privacy Policy"
        }
    }

    var sections: [(heading: String, body: String)] {
        switch self {
        case .terms:
            return [
                ("About LunaCare",
                 "LunaCare helps you track your postpartum recovery with Apple Watch data and daily mood and symptom logs. It is a student capstone project and is not a commercial medical service."),
                ("Not medical advice",
                 "LunaCare gives general insights and a screening estimate of postpartum depression risk. It does not diagnose, treat or replace care from a healthcare provider. Always talk to your doctor about your health."),
                ("In an emergency",
                 "If you or your baby are in danger, call 9-1-1. If you are thinking about harming yourself, call or text 9-8-8 (Suicide Crisis Helpline, available 24/7 in Canada)."),
                ("Your account",
                 "Keep your password private. You are responsible for the information you enter and for who you choose to share it with."),
                ("Sharing",
                 "Doctors and family caregivers only see your data after you approve them. You can remove their access at any time."),
                ("Changes",
                 "If these terms change in a meaningful way, LunaCare will ask you to agree again.")
            ]
        case .privacy:
            return [
                ("What we collect",
                 "Your name and email; Apple Health data you allow (such as heart rate, HRV, sleep and steps); the moods and symptoms you log; and the risk estimate the app calculates."),
                ("Why we collect it",
                 "To show your trends and insights, calculate your risk estimate on your phone, and share data with the people you approve. We never sell your data or use it for advertising."),
                ("Where it is stored",
                 "With Cloud Sync off, your data stays on your phone. With Cloud Sync on, it is stored in Google Firebase, encrypted in transit and at rest. Firebase servers for LunaCare are located in the United States."),
                ("Who can see it",
                 "Only you, by default. Doctors you add can view your data and leave notes. Family caregivers see only the categories you allow. Security rules on the server enforce this."),
                ("Improving the model",
                 "If you turn on \"Contribute to Model\", a 30-day summary of your data is shared under a random ID, with no name or email, to improve the risk model. It is off unless you turn it on."),
                ("Your choices",
                 "In Data Privacy you can see what is stored, change your sharing choices, remove a doctor's access, export your data, and permanently delete your account."),
                ("Laws we follow",
                 "LunaCare is designed around Canada's PIPEDA and Ontario's PHIPA principles: clear consent, collecting only what is needed, and giving you access to and control over your data.")
            ]
        }
    }
}
