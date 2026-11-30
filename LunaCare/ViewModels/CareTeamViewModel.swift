//
//  CareTeamViewModel.swift
//  LunaCare
//
//  Created by Mathew Boyd on 2026-10-08.
//

import Foundation

@MainActor
final class CareTeamViewModel: ObservableObject {

    @Published var doctors: [Doctor] = []
    @Published var pendingDoctors: [Doctor] = []
    @Published var notes: [DoctorNote] = []
    @Published var selectedMetric: String? = nil
    @Published var isLoading = false
    @Published var errorMessage: String? = nil
    @Published var actionError: String? = nil
    @Published var inProgressDoctorIds: Set<String> = []
    @Published var directory: [DoctorListing] = []
    @Published var isLoadingDirectory = false
    /// Separate from actionError: the Add Doctor sheet shows its own alert, and two alerts
    /// bound to the same state crash when both try to present.
    @Published var directoryError: String? = nil

    private let repo = DoctorRepository()

    var noteMetrics: [String] {
        var seen = Set<String>()
        return notes.map(\.metric).filter { seen.insert($0).inserted }
    }

    var filteredNotes: [DoctorNote] {
        guard let selectedMetric else { return notes }
        return notes.filter { $0.metric == selectedMetric }
    }

    func load(uid: String) async {
        guard !uid.isEmpty else { return }
        isLoading = true
        errorMessage = nil

        do {
            async let doctors = repo.fetchDoctors(uid: uid)
            async let pending = repo.fetchPendingDoctors(uid: uid)
            async let notes = repo.fetchNotes(uid: uid)
            self.doctors = try await doctors
            self.pendingDoctors = try await pending
            self.notes = try await notes
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func approve(_ doctor: Doctor, uid: String) async {
        await perform(on: doctor) {
            try await self.repo.approve(uid: uid, doctorId: doctor.id)
            self.pendingDoctors.removeAll { $0.id == doctor.id }
            self.doctors = try await self.repo.fetchDoctors(uid: uid)
        }
    }

    /// Verified doctors she hasn't already shared with.
    var availableDoctors: [DoctorListing] {
        let linked = Set(doctors.map(\.id))
        return directory.filter { !linked.contains($0.id) }
    }

    func loadDirectory() async {
        isLoadingDirectory = true
        defer { isLoadingDirectory = false }
        do {
            directory = try await repo.fetchDirectory()
        } catch {
            directoryError = error.localizedDescription
        }
    }

    /// Returns true once the doctor has access.
    func authorize(_ doctor: DoctorListing, uid: String) async -> Bool {
        inProgressDoctorIds.insert(doctor.id)
        defer { inProgressDoctorIds.remove(doctor.id) }
        do {
            try await repo.authorize(doctorId: doctor.id)
            pendingDoctors.removeAll { $0.id == doctor.id }
            doctors = try await repo.fetchDoctors(uid: uid)
            return true
        } catch {
            directoryError = error.localizedDescription
            return false
        }
    }

    func decline(_ doctor: Doctor, uid: String) async {
        await perform(on: doctor) {
            try await self.repo.decline(uid: uid, doctorId: doctor.id)
            self.pendingDoctors.removeAll { $0.id == doctor.id }
        }
    }

    private func perform(on doctor: Doctor, _ action: () async throws -> Void) async {
        inProgressDoctorIds.insert(doctor.id)
        defer { inProgressDoctorIds.remove(doctor.id) }
        do {
            try await action()
        } catch {
            actionError = error.localizedDescription
        }
    }
}
