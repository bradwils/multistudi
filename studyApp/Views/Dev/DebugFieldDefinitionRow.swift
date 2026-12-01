import SwiftUI

/// > Important: Dev only. Not part of any user flow; see "Developer-Only Views" in AGENTS.md.
struct DebugFieldDefinitionRow: View {
    @Bindable var definition: FieldDefinition

    var body: some View {
        HStack {
            NavigationLink {
                DebugFieldDefinitionDetailView(definition: definition)
            } label: {
                Label {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(definition.name).font(.headline)
                        Text(summary).font(.caption).foregroundStyle(.secondary)
                    }
                } icon: {
                    Image(systemName: definition.type.systemImage)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Toggle("Enabled", isOn: $definition.isEnabled)
                .labelsHidden()
                .accessibilityLabel("Enable \(definition.name)")
        }
    }

    private var summary: String {
        var parts = [definition.type.rawValue]
        if definition.type == .dropdown { parts.append(definition.options.joined(separator: " / ")) }
        parts.append("\(definition.values.count) value(s)")
        return parts.joined(separator: " · ")
    }
}
