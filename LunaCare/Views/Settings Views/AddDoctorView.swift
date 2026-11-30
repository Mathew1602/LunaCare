//
//  AddDoctorView.swift
//  LunaCare
//

import SwiftUI

/// Lets the mother pick a verified LunaCare doctor and share her data with them.
struct AddDoctorView: View {
    @ObservedObject var vm: CareTeamViewModel
    let uid: String

    @Environment(\.dismiss) private var dismiss
    @State private var search = ""
    @State private var doctorToShare: DoctorListing?

    private var results: [DoctorListing] {
        let query = search.trimmingCharacters(in: .whitespaces)
        guard !query.isEmpty else { return vm.availableDoctors }
        return vm.availableDoctors.filter {
            "\($0.displayName) \($0.specialty) \($0.organization)".localizedCaseInsensitiveContains(query)
        }
    }

    private var emptyMessage: String {
        if !search.isEmpty { return "No doctors match \"\(search)\"." }
        if vm.directory.isEmpty { return "No doctors are available right now." }
        return "You're already sharing with every available doctor."
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    if vm.isLoadingDirectory && vm.directory.isEmpty {
                        ProgressView().frame(maxWidth: .infinity)
                    } else if results.isEmpty {
                        Text(emptyMessage)
                            .foregroundColor(.secondary)
                    } else {
                        ForEach(results) { doctor in
                            Button { doctorToShare = doctor } label: { row(doctor) }
                                .disabled(vm.inProgressDoctorIds.contains(doctor.id))
                        }
                    }
                } footer: {
                    Text("Only verified doctors on the LunaCare Doctor Portal are listed. You can revoke access anytime in Data Privacy.")
                }
            }
            .searchable(text: $search, prompt: "Name, specialty or clinic")
            .navigationTitle("Add Doctor")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .task { await vm.loadDirectory() }
            .confirmationDialog(
                "Share your LunaCare data with \(doctorToShare?.displayName ?? "this doctor")?",
                isPresented: Binding(get: { doctorToShare != nil }, set: { if !$0 { doctorToShare = nil } }),
                titleVisibility: .visible
            ) {
                Button("Share My Data") {
                    guard let doctor = doctorToShare else { return }
                    Task {
                        if await vm.authorize(doctor, uid: uid) { dismiss() }
                    }
                }
            } message: {
                Text("They'll be able to view the health data you sync from LunaCare and leave notes for you.")
            }
            // The care team screen's alert can't show over this sheet, so errors are shown here.
            .alert("Something went wrong", isPresented: Binding(get: { vm.directoryError != nil }, set: { if !$0 { vm.directoryError = nil } })) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(vm.directoryError ?? "")
            }
        }
    }

    private func row(_ doctor: DoctorListing) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "person")
                .foregroundColor(Color(.systemIndigo))
                .frame(width: 40, height: 40)
                .background(Circle().fill(Color(.systemIndigo).opacity(0.1)))
            VStack(alignment: .leading, spacing: 2) {
                Text(doctor.displayName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.primary)
                Text([doctor.specialty, doctor.organization].filter { !$0.isEmpty }.joined(separator: " · "))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            Spacer()
            if vm.inProgressDoctorIds.contains(doctor.id) {
                ProgressView()
            }
        }
    }
}
