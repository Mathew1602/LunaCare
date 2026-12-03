//
//  LegalDocumentView.swift
//  LunaCare
//

import SwiftUI

/// Shows the Terms of Use or Privacy Policy.
struct LegalDocumentView: View {
    let document: LegalDocument

    var body: some View {
        List {
            ForEach(document.sections, id: \.heading) { section in
                Section(section.heading) {
                    Text(section.body)
                        .font(.subheadline)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            Section {
                Text("Version \(LegalDocument.currentVersion)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(document.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// Settings section linking to both documents, shared by the mother and caregiver Settings.
struct LegalLinksSection: View {
    var body: some View {
        Section("Legal") {
            ForEach(LegalDocument.allCases) { document in
                NavigationLink(document.title) { LegalDocumentView(document: document) }
            }
        }
    }
}

#Preview {
    NavigationStack { LegalDocumentView(document: .privacy) }
}
