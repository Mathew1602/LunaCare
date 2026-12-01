//
//  Models.swift
//  LunaCare
//
//  Created by Fernanda Battig on 2025-11-07.
//  Updated by Xiaoya Zou
//

import Foundation

enum Mood: String, CaseIterable, Identifiable, Codable {
    case ecstatic = "🤩"
    case happy    = "😊"
    case okay     = "😐"
    case sad      = "😕"
    case angry    = "😠"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .ecstatic: return "Ecstatic"
        case .happy:    return "Happy"
        case .okay:     return "Okay"
        case .sad:      return "Sad"
        case .angry:    return "Angry"
        }
    }

    var score: Int {
        switch self {
        case .ecstatic: return 4
        case .happy:    return 2
        case .okay:     return 0
        case .sad:      return -1
        case .angry:    return -2
        }
    }

    /// Evenly spaced 1–5 position (😠 1 … 🤩 5) for charts. `score` has uneven gaps,
    /// which would make good days look like bigger jumps than bad ones.
    var level: Int {
        switch self {
        case .angry:    return 1
        case .sad:      return 2
        case .okay:     return 3
        case .happy:    return 4
        case .ecstatic: return 5
        }
    }

    init(score: Int) {
        switch score {
        case 4:  self = .ecstatic
        case 2:  self = .happy
        case 0:  self = .okay
        case -1: self = .sad
        case -2: self = .angry
        default: self = .okay
        }
    }
}

struct UserProfile: Codable, Identifiable {
    var id: String?
    var email: String?
    var firstName: String?
    var lastName: String?
    var consent: [String: Bool]?
    var createdAt: Date?
    var updatedAt: Date?
    var noAccount: Bool?

    var fullName: String {
        let f = (firstName ?? "").trimmingCharacters(in: .whitespaces)
        let l = (lastName ?? "").trimmingCharacters(in: .whitespaces)
        let combined = "\(f) \(l)".trimmingCharacters(in: .whitespaces)
        return combined.isEmpty ? (email ?? "") : combined
    }

    enum CodingKeys: String, CodingKey {
        case id, email, firstName, lastName, consent, createdAt, updatedAt, noAccount
    }
}

struct InsightResult: Codable {
    let last7Avg: Double
    let prev7Avg: Double
    let delta: Double
    let percentChange: Double?
    let direction: String
}

struct WeeklyInsight: Identifiable, Codable {
    var id: String?
    var metric: String
    var text: String
    var last7Avg: Double
    var prev7Avg: Double
    var delta: Double
    var percentChange: Double?
    var direction: String
    var createdAt: Date
    var localOnly: Bool?
}

struct MoodLog: Codable, Identifiable {
    var id: String?
    var mood: Int
    var notes: String?
    var tags: [String]?
    var source: String?
    var createdAt: Date?
    var updatedAt: Date?
}

struct Insight: Codable, Identifiable {
    var id: String?
    var kind: String
    var text: String
    var score: Double
    var inputs: [String: String]?
    var createdAt: Date?
}

struct SymptomRow: Identifiable, Codable, Hashable {
    var id = UUID()
    let name: String
    let value: Int
}

enum SymptomLevel: Int, CaseIterable, Identifiable, Codable {
    case low    = 2
    case medium = 6
    case high   = 9

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .low:    return "Low"
        case .medium: return "Medium"
        case .high:   return "High"
        }
    }
}

struct SymptomLogPayload: Codable {
    let values: [String: Int]
    let notes: String?
    let tags: [String]?
    let source: String?
}

struct SymptomLogSummary: Codable, Identifiable, Hashable {

    let id: String
    let createdAt: Date
    let rows: [SymptomRow]

    init(
        id: String = UUID().uuidString,
        createdAt: Date,
        rows: [SymptomRow]
    ) {
        self.id = id
        self.createdAt = createdAt
        self.rows = rows
    }
}

struct CalendarDayLog: Codable, Identifiable, Hashable {
    /// Firestore doc ID (same as MoodLog.id)
    let id: String
    let mood: Mood
    let note: String?
    let createdAt: Date

    /// Moods can be fixed shortly after logging, then lock so past entries stay a true record
    /// for the risk model and doctors.
    static let editWindow: TimeInterval = 24 * 60 * 60

    var isEditable: Bool { Date().timeIntervalSince(createdAt) < Self.editWindow }
}

struct Measurement: Codable, Identifiable {
    var id: String? = nil
    var createdAt: Date = Date()
    var cloudUpdatedAt: Date? = nil

    // Symptom / mood bases (from logs)
    var mood1to5: Double?
    var bleeding1to10: Double?
    var hairLoss1to10: Double?
    var appetiteIssue1to10: Double?
    var sleepTrouble1to10: Double?
    var fatigue1to10: Double?

    // Activity / movement bases
    var steps: Int?
    var distanceWalkedKm: Double?
    var flightsClimbed: Double?
    var activeEnergyKcal: Double?
    var basalEnergyKcal: Double?
    var exerciseMinutes: Double?
    var standHours: Double?
    var sunlightHours: Double?

    // Heart / cardio bases
    var avgHeartRateBpm: Double?
    var restingHRBpm: Double?
    var walkingHeartRateAvgBpm: Double?
    var hrvSDNNms: Double?
    var respiratoryRateBpm: Double?
    var oxygenSaturationPct: Double?
    var vo2Max: Double?

    // Sleep bases
    var sleepHours: Double?
    var deepSleepHours: Double?
    var remSleepHours: Double?
    var coreSleepHours: Double?
    var sleepEfficiencyPct: Double?
    var wakeAfterSleepOnsetMin: Double?

    var weightKg: Double?

    var source: String? = "watch"
}

extension Measurement {
    private static let dayFormatter: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone.current
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    var dayKey: String {
        Self.dayFormatter.string(from: createdAt)
    }

    var date: String {
        ISO8601DateFormatter().string(from: createdAt)
    }

    var hrRest: Double? {
        restingHRBpm
    }

    var sleepMinutes: Int? {
        sleepHours.map { Int($0 * 60.0) }
    }
}

extension Measurement {
    // HealthKit stores SpO2 as a 0–1 fraction; the model and insights work in percent.
    static func spo2Percent(_ value: Double) -> Double {
        value <= 1 ? value * 100 : value
    }
}
