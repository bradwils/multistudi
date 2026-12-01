import SwiftUI

/// > Important: Dev only. Not part of any user flow; see "Developer-Only Views" in AGENTS.md.
struct DebugPlaceOptionDetailView: View {
    let place: PlaceOption

    var body: some View {
        List {
            Section("Place") {
                LabeledContent("Name", value: DebugRecordValue.text(place.name))
                LabeledContent("Symbol", value: DebugRecordValue.text(place.systemImage))
                LabeledContent("Kind", value: place.isBuiltIn ? "Built-in" : "Custom")
                LabeledContent("Built-in key", value: DebugRecordValue.text(place.builtInKey))
            }
            Section("Picker") {
                LabeledContent("Shows in picker", value: place.showsInPicker ? "Yes" : "No")
                LabeledContent("Sort order", value: place.sortOrder.formatted())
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
