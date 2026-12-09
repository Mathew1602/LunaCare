//
//  LunaCareTests.swift
//  LunaCareTests
//
//  Created by Xiaoya Zou on 2026-12-08.
//

import Foundation
import Testing
@testable import LunaCare

struct MoodTests {

    @Test func levelRunsFromAngryToEcstatic() {
        #expect(Mood.angry.level == 1)
        #expect(Mood.sad.level == 2)
        #expect(Mood.okay.level == 3)
        #expect(Mood.happy.level == 4)
        #expect(Mood.ecstatic.level == 5)
    }

    @Test func initFromStoredScore() {
        #expect(Mood(score: 4) == .ecstatic)
        #expect(Mood(score: 2) == .happy)
        #expect(Mood(score: 0) == .okay)
        #expect(Mood(score: -1) == .sad)
        #expect(Mood(score: -2) == .angry)
    }

    @Test func unknownScoreFallsBackToOkay() {
        #expect(Mood(score: 99) == .okay)
    }
}

struct EditLockTests {

    private func log(hoursAgo: Double) -> CalendarDayLog {
        CalendarDayLog(id: "test", mood: .happy, note: nil,
                       createdAt: Date().addingTimeInterval(-hoursAgo * 3600))
    }

    @Test func recentLogIsEditable() {
        #expect(log(hoursAgo: 1).isEditable)
    }

    @Test func logOlderThan24HoursIsLocked() {
        #expect(!log(hoursAgo: 25).isEditable)
    }
}

struct DemoDataFilterTests {

    @Test func seedIdOrSourceIsSeed() {
        #expect(DemoDataFilter.isSeedDocument(id: "seed-2026-11-01"))
        #expect(DemoDataFilter.isSeedDocument(id: "abc123", source: "seed"))
    }

    @Test func normalDocumentIsNotSeed() {
        #expect(!DemoDataFilter.isSeedDocument(id: "abc123", source: "app"))
    }
}

struct LegalDocumentTests {

    @Test(arguments: LegalDocument.allCases)
    func documentHasTitleAndSections(_ document: LegalDocument) {
        #expect(!document.title.isEmpty)
        #expect(!document.sections.isEmpty)
    }
}
