import SwiftUI

/// > Important: Dev only. Not part of any user flow; see "Developer-Only Views" in AGENTS.md.
struct DebugStudyLocationDetailView: View {
    let place: StudyLocation

    var body: some View {
        List {
            Section("Place") {
                LabeledContent("Name", value: DebugRecordValue.text(place.name))
                LabeledContent("Symbol", value: DebugRecordValue.text(place.systemImage))
            }
            Section("Picker") {
                LabeledContent("Shows in picker", value: place.showsInPicker ? "Yes" : "No")
            }
            Section("Dates") {
                LabeledContent("Created", value: DebugRecordValue.date(place.createdAt))
                LabeledContent("Last used", value: DebugRecordValue.date(place.lastUsedAt))
            }
            Section("Technical") {
                LabeledContent("ID", value: place.id.uuidString)
            }
            .foregroundStyle(.secondary)
        }
        .navigationTitle("Place")
        .navigationBarTitleDisplayMode(.inline)
    }
}
