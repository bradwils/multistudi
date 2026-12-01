import SwiftUI

/// > Important: Dev only. Not part of any user flow; see "Developer-Only Views" in AGENTS.md.
struct DebugStudyItemDetailView: View {
    let item: StudyItem

    var body: some View {
        List {
            Section("Basics") {
                LabeledContent("Task name", value: DebugRecordValue.text(item.taskName))
                LabeledContent("Notes", value: DebugRecordValue.text(item.notes))
                LabeledContent("Status", value: item.status.displayName)
                LabeledContent("Priority", value: item.priority?.rawValue.capitalized ?? "—")
            }
            Section("Dates") {
                LabeledContent("Due", value: DebugRecordValue.date(item.dueDate))
                LabeledContent("Created", value: DebugRecordValue.date(item.createdAt))
                LabeledContent("Updated", value: DebugRecordValue.date(item.updatedAt))
                LabeledContent("Completed", value: DebugRecordValue.date(item.completedAt))
            }
            Section("Subject") {
                if let subject = item.subject {
                    NavigationLink(subject.name) {
                        DebugSubjectDetailView(subject: subject)
                    }
                } else {
                    LabeledContent("Subject", value: "—")
                }
                LabeledContent("Saved subject name", value: DebugRecordValue.text(item.subjectName))
            }
            Section("Field Values") {
                if item.values.isEmpty { Text("—") }
                ForEach(item.values.sorted { ($0.definition?.order ?? .max) < ($1.definition?.order ?? .max) }) { value in
                    NavigationLink(DebugRecordValue.fieldName(value)) {
                        DebugFieldValueDetailView(value: value)
                    }
                }
            }
            Section("Tags") {
                DebugTagLinks(tags: item.tags)
            }
            Section("Technical") {
                LabeledContent("ID", value: item.id.uuidString)
            }
            .foregroundStyle(.secondary)
        }
        .navigationTitle(item.taskName.isEmpty ? "Study Item" : item.taskName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                NavigationLink("Edit") {
                    DebugStudyItemEditorView(item: item)
                }
            }
        }
    }
}

/// > Important: Dev only. Not part of any user flow; see "Developer-Only Views" in AGENTS.md.
struct DebugFieldValueDetailView: View {
    let value: FieldValue

    var body: some View {
        List {
            Section("Stored Value") {
                LabeledContent("Type", value: DebugRecordValue.fieldType(value.content))
                LabeledContent("Value", value: DebugRecordValue.fieldContent(value.content))
            }
            Section("Related Records") {
                if let item = value.item {
                    NavigationLink {
                        DebugStudyItemDetailView(item: item)
                    } label: {
                        LabeledContent("Study item", value: DebugRecordValue.text(item.taskName))
                    }
                } else {
                    LabeledContent("Study item", value: "—")
                }
                if let definition = value.definition {
                    NavigationLink {
                        DebugFieldDefinitionDetailView(definition: definition)
                    } label: {
                        LabeledContent("Field definition", value: DebugRecordValue.text(definition.name))
                    }
                } else {
                    LabeledContent("Field definition", value: "—")
                }
            }
            Section("Tags") {
                DebugTagLinks(tags: value.tags)
            }
        }
        .navigationTitle(DebugRecordValue.fieldName(value))
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// > Important: Dev only. Not part of any user flow; see "Developer-Only Views" in AGENTS.md.
struct DebugFieldDefinitionDetailView: View {
    let definition: FieldDefinition

    var body: some View {
        List {
            Section("Field") {
                LabeledContent("Name", value: DebugRecordValue.text(definition.name))
                LabeledContent("Kind", value: definition.type.rawValue.capitalized)
                LabeledContent("Enabled", value: definition.isEnabled ? "Yes" : "No")
                LabeledContent("Order", value: definition.order.formatted())
                LabeledContent("Options", value: DebugRecordValue.text(definition.options.joined(separator: ", ")))
            }
            Section("Field Values") {
                if definition.values.isEmpty { Text("—") }
                ForEach(definition.values) { value in
                    NavigationLink {
                        DebugFieldValueDetailView(value: value)
                    } label: {
                        LabeledContent(
                            DebugRecordValue.text(value.item?.taskName),
                            value: DebugRecordValue.fieldContent(value.content)
                        )
                    }
                }
            }
        }
        .navigationTitle("Field Definition")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// > Important: Dev only. Not part of any user flow; see "Developer-Only Views" in AGENTS.md.
struct DebugTagDetailView: View {
    let tag: Tag

    var body: some View {
        List {
            Section("Tag") {
                LabeledContent("Key", value: DebugRecordValue.text(tag.key))
                LabeledContent("Color", value: tag.color.rawValue.capitalized)
            }
            Section("Study Items") {
                if tag.items.isEmpty { Text("—") }
                ForEach(tag.items) { item in
                    NavigationLink(DebugRecordValue.text(item.taskName)) {
                        DebugStudyItemDetailView(item: item)
                    }
                }
            }
            Section("Field Values") {
                if tag.fieldValues.isEmpty { Text("—") }
                ForEach(tag.fieldValues) { value in
                    NavigationLink {
                        DebugFieldValueDetailView(value: value)
                    } label: {
                        LabeledContent(DebugRecordValue.fieldName(value), value: DebugRecordValue.fieldContent(value.content))
                    }
                }
            }
        }
        .navigationTitle("Tag")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// > Important: Dev only. Not part of any user flow; see "Developer-Only Views" in AGENTS.md.
private struct DebugTagLinks: View {
    let tags: [Tag]

    var body: some View {
        if tags.isEmpty { Text("—") }
        ForEach(tags.sorted { $0.key < $1.key }) { tag in
            NavigationLink(DebugRecordValue.text(tag.key)) {
                DebugTagDetailView(tag: tag)
            }
        }
    }
}
