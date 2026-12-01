//
//  MoodCalendarViewModel.swift
//  LunaCare
//
//  Created by Xiaoya Zou on 2025-11-11.
//  Updated by Mathew to support editing existing mood logs and local storage.
//

import Foundation
import FirebaseFirestore

@MainActor
final class MoodCalendarViewModel: ObservableObject {

    @Published var monthOffset: Int = 0
    @Published var selected: Date? = nil

    @Published var logsByDay: [Date: [CalendarDayLog]] = [:]
    @Published var loading: Bool = false
    @Published var errorText: String? = nil

    @Published var editingLog: CalendarDayLog? = nil
    @Published var editingMood: Mood = .okay
    @Published var editingNote: String = ""
    @Published var isSavingEdit: Bool = false

    @Published var logToDelete: CalendarDayLog? = nil
    @Published var showingDeleteConfirmation = false
    @Published var isDeleting = false

    private let cal = Calendar.current
    private let repo: MoodCalendarRepository
    private let localStore = LocalMoodCalendarStore.shared
    private let syncManager = SyncManager.shared
    private var loadToken = UUID()

    init(repo: MoodCalendarRepository = MoodCalendarRepository()) {
        self.repo = repo
    }

    var monthStart: Date {
        let base = cal.date(byAdding: .month, value: monthOffset, to: Date())!
        return cal.date(from: cal.dateComponents([.year, .month], from: base))!
    }

    var monthTitle: String {
        let f = DateFormatter()
        f.dateFormat = "LLLL yyyy"
        return f.string(from: monthStart)
    }

    var weekdaySymbols: [String] {
        let f = DateFormatter()
        f.locale = .current
        return f.shortWeekdaySymbols
    }

    var daysGrid: [Date?] {
        let firstWeekday = cal.component(.weekday, from: monthStart)
        let leading = (firstWeekday + 6) % 7
        let days = cal.range(of: .day, in: .month, for: monthStart)!.count
        var arr = Array<Date?>(repeating: nil, count: leading)
        for i in 0..<days {
            arr.append(cal.date(byAdding: .day, value: i, to: monthStart)!)
        }
        return arr
    }

    // MARK: - Navigation

    func setMonth(delta: Int, uid: String) async {
        monthOffset += delta
        selected = nil
        await load(uid: uid)
    }

    // MARK: - Load

    func load(uid: String) async {
        let token = UUID()
        loadToken = token
        let month = monthStart
        loading = true
        errorText = nil

        if !syncManager.isCloudSyncOn || uid.isEmpty {
            logsByDay = localStore.fetchMonth(monthStart: month)
        } else {
            var showedCache = false
            if let cached = try? await repo.fetchMonth(uid: uid, monthStart: month, source: .cache),
               token == loadToken, !cached.isEmpty {
                logsByDay = cached
                showedCache = true
                loading = false
                selectDefaultDayIfNeeded()
            }
            do {
                let map = try await repo.fetchMonth(uid: uid, monthStart: month)
                guard token == loadToken else { return }
                logsByDay = map
            } catch {
                guard token == loadToken else { return }
                if !showedCache { logsByDay = [:] }
                errorText = "Failed to load: \(error.localizedDescription)"
            }
        }

        loading = false
        selectDefaultDayIfNeeded()
    }

    private func selectDefaultDayIfNeeded() {
        guard selected == nil else { return }
        if cal.isDate(Date(), equalTo: monthStart, toGranularity: .month) {
            selected = Date()
        } else {
            selected = logsByDay.keys.sorted().first
        }
    }

    // MARK: - Helpers

    func latestMood(for day: Date?) -> Mood? {
        guard let day else { return nil }
        return logsByDay[cal.startOfDay(for: day)]?.first?.mood
    }

    /// One point per logged day in the visible month, using that day's latest mood (same as the calendar dots).
    var trendPoints: [MoodTrendPoint] {
        logsByDay
            .compactMap { day, logs in logs.first.map { MoodTrendPoint(day: day, mood: $0.mood) } }
            .sorted { $0.day < $1.day }
    }

    /// Share of logged days per mood in the visible month, in Mood.allCases order.
    var moodDistribution: [MoodShare] {
        let points = trendPoints
        guard !points.isEmpty else { return [] }
        let counts = Dictionary(grouping: points, by: \.mood).mapValues(\.count)
        return Mood.allCases.compactMap { mood in
            guard let count = counts[mood] else { return nil }
            return MoodShare(mood: mood, count: count, fraction: Double(count) / Double(points.count))
        }
    }

    /// One-line reading of the month's average mood level (1–5), shown under the chart.
    var trendSummary: String? {
        let levels = trendPoints.map { Double($0.mood.level) }
        guard levels.count >= 2 else { return nil }
        let average = levels.reduce(0, +) / Double(levels.count)
        switch average {
        case 3.5...:  return "Your mood has been mostly positive this month."
        case 2.5..<3.5: return "Your mood has been fairly steady this month."
        default:      return "This month has felt harder. Consider reaching out to someone you trust or your care team."
        }
    }

    /// First to last day of the visible month, so the chart's x-axis always spans the whole month.
    var monthRange: ClosedRange<Date> {
        let days = cal.range(of: .day, in: .month, for: monthStart)!.count
        return monthStart...cal.date(byAdding: .day, value: days - 1, to: monthStart)!
    }

    func logsForSelected() -> [CalendarDayLog] {
        guard let s = selected else { return [] }
        return logsByDay[cal.startOfDay(for: s)] ?? []
    }

    // MARK: - Editing
    func beginEdit(log: CalendarDayLog) {
        guard log.isEditable else { return }
        editingLog = log
        editingMood = log.mood
        editingNote = log.note ?? ""
    }

    func saveEdit(uid: String) async {
        guard let log = editingLog else { return }
        // The sheet may have stayed open past the edit window.
        guard log.isEditable else {
            editingLog = nil
            errorText = Self.lockedMessage
            return
        }
        isSavingEdit = true
        defer { isSavingEdit = false }
        errorText = nil

        let trimmedNote = editingNote.trimmingCharacters(in: .whitespacesAndNewlines)

        if !syncManager.isCloudSyncOn || uid.isEmpty {
            localStore.updateLog(logId: log.id, newMood: editingMood, newNote: trimmedNote)
            let original = LocalMoodStore.shared.loadOfflineMoods().first { $0.id == log.id }
            let updatedMoodLog = MoodLog(
                id: log.id,
                mood: editingMood.score,
                notes: trimmedNote.isEmpty ? nil : trimmedNote,
                tags: original?.tags ?? ["manual"],
                source: original?.source ?? "manual",
                createdAt: log.createdAt,
                updatedAt: Date()
            )
            LocalMoodStore.shared.saveOfflineMood(updatedMoodLog)
        } else {
            do {
                try await repo.updateLog(uid: uid, logId: log.id, newMood: editingMood, newNote: trimmedNote)
            } catch {
                errorText = "Couldn’t save your changes: \(error.localizedDescription)"
                return
            }
        }

        editingLog = nil
        await load(uid: uid)
    }

    // MARK: - Delete

    static let lockedMessage = "Mood entries can only be changed within 24 hours of logging."

    func requestDelete(log: CalendarDayLog) {
        guard log.isEditable else { return }
        logToDelete = log
        showingDeleteConfirmation = true
    }

    func deleteLog(uid: String) async {
        guard let log = logToDelete else { return }
        guard log.isEditable else {
            logToDelete = nil
            errorText = Self.lockedMessage
            return
        }
        isDeleting = true
        errorText = nil
        defer {
            isDeleting = false
            logToDelete = nil
        }

        if !syncManager.isCloudSyncOn || uid.isEmpty {
            localStore.deleteLog(logId: log.id)
            LocalMoodStore.shared.deleteOfflineMood(id: log.id)
        } else {
            do {
                try await repo.deleteLog(uid: uid, logId: log.id)
            } catch {
                errorText = "Unable to delete mood entry: \(error.localizedDescription)"
                return
            }
        }

        await load(uid: uid)
    }
}
