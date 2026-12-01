import SwiftUI

/// > Important: Dev only. Not part of any user flow; see "Developer-Only Views" in AGENTS.md.
struct BuiltInFieldToggleRow: View {
    let field: BuiltInField
    @AppStorage private var isEnabled: Bool

    init(_ field: BuiltInField) {
        self.field = field
        _isEnabled = AppStorage(wrappedValue: true, field.storageKey)
    }

    var body: some View {
        Toggle(isOn: $isEnabled) {
            Label(field.title, systemImage: field.systemImage)
        }
    }
}
