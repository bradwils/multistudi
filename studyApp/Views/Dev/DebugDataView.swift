//  DebugDataView.swift
//  studyApp
//
//  DEV ONLY — see CLAUDE.md "Developer-Only Views". Root of the SwiftData
//  debug tools: live counts for every registered model, drilling into
//  DebugModelListView for inspection/deletion of individual records.

import SwiftUI
import SwiftData

struct DebugDataView: View {
    @Query private var subjects: [Subject]
    @Query private var sessions: [StudySession]
    @Query private var breaks: [StudyBreak]
    @Query private var sections: [StudySection]
    @Query private var locations: [SessionLocation]
    @Query private var places: [PlaceOption]
    @Query private var remoteUsers: [RemoteUser]
    @Query private var fieldValues: [FieldValue]
    @Query private var items: [StudyItem]
    @Query private var definitions: [FieldDefinition]
    @Query private var tags: [Tag]

    var body: some View {
        List {
            Section {
                NavigationLink {
                    FocusLabListView()
                } label: {
                    countLabel("Focus Design Lab", systemImage: "paintpalette", count: FocusLabDesign.allCases.count)
                }
            } footer: {
                Text("Cosmetic study and focus screen experiments.")
            }

            swiftDataModels
            studyItemModels
        }
        .navigationTitle("Debug Data")
    }

    private var swiftDataModels: some View {
        Section {
            modelLink(title: "Subjects", systemImage: "book", count: subjects.count) {
                DebugModelListView(title: "Subjects") { (subject: Subject) in
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(subject.name) (\(subject.code))").font(.headline)
                        Text("\(subject.sessions.count) session(s) · created \(subject.createdAt.formatted(date: .abbreviated, time: .omitted))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } detail: {
                    DebugSubjectDetailView(subject: $0)
                }
            }
            modelLink(title: "Study Sessions", systemImage: "timer", count: sessions.count) {
                DebugModelListView(title: "Study Sessions") { (session: StudySession) in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(session.subjectName ?? "Untitled").font(.headline)
                        Text("\(session.startedAt.formatted(date: .abbreviated, time: .shortened)) · \(Int(session.totalDuration / 60))m")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } detail: {
                    DebugStudySessionDetailView(session: $0)
                }
            }
            modelLink(title: "Study Breaks", systemImage: "cup.and.saucer", count: breaks.count) {
                DebugModelListView(title: "Study Breaks") { (studyBreak: StudyBreak) in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(studyBreak.startedAt.formatted(date: .abbreviated, time: .shortened)).font(.headline)
                        Text("\(Int(studyBreak.duration / 60))m").font(.caption).foregroundStyle(.secondary)
                    }
                } detail: {
                    DebugStudyBreakDetailView(studyBreak: $0)
                }
            }
            modelLink(title: "Study Sections", systemImage: "chart.bar", count: sections.count) {
                DebugModelListView(title: "Study Sections") { (section: StudySection) in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(section.startedAt.formatted(date: .abbreviated, time: .shortened)).font(.headline)
                        Text("\(Int(section.duration / 60))m").font(.caption).foregroundStyle(.secondary)
                    }
                } detail: {
                    DebugStudySectionDetailView(section: $0)
                }
            }
            modelLink(title: "Session Locations", systemImage: "mappin.and.ellipse", count: locations.count) {
                DebugModelListView(title: "Session Locations") { (location: SessionLocation) in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(location.locationLabel.isEmpty ? "Untitled" : location.locationLabel).font(.headline)
                        if let description = location.locationDescription {
                            Text(description).font(.caption).foregroundStyle(.secondary)
                        }
                    }
                } detail: {
                    DebugSessionLocationDetailView(location: $0)
                }
            }
            modelLink(title: "Place Options", systemImage: "mappin.circle", count: places.count) {
                DebugModelListView(title: "Place Options") { (place: PlaceOption) in
                    VStack(alignment: .leading, spacing: 4) {
                        Label(DebugRecordValue.text(place.name), systemImage: place.systemImage).font(.headline)
                        Text("\(place.isBuiltIn ? "Built-in" : "Custom") · \(place.showsInPicker ? "In picker" : "Hidden") · order \(place.sortOrder) · used \(DebugRecordValue.date(place.lastUsedAt))")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                } detail: {
                    DebugPlaceOptionDetailView(place: $0)
                }
            }
            modelLink(title: "Remote Users", systemImage: "person.2", count: remoteUsers.count) {
                DebugModelListView(title: "Remote Users", allowsDeletion: false) { (user: RemoteUser) in
                    Text(DebugRecordValue.text(user.displayName))
                } detail: {
                    DebugRemoteUserDetailView(user: $0)
                }
            }
        } header: {
            Text("SwiftData Models")
        } footer: {
            Text("Open a model list to inspect individual records.")
        }
    }

    private var studyItemModels: some View {
        Section {
            NavigationLink {
                DebugStudyItemListView()
            } label: {
                countLabel("Study Items", systemImage: "checklist", count: items.count)
            }
            NavigationLink {
                DebugFieldDefinitionListView()
            } label: {
                countLabel("Field Definitions", systemImage: "list.bullet.rectangle", count: definitions.count)
            }
            modelLink(title: "Field Values", systemImage: "text.alignleft", count: fieldValues.count) {
                DebugModelListView(title: "Field Values", allowsDeletion: false) { (value: FieldValue) in
                    LabeledContent(DebugRecordValue.fieldName(value), value: DebugRecordValue.fieldContent(value.content))
                } detail: {
                    DebugFieldValueDetailView(value: $0)
                }
            }
            NavigationLink {
                DebugTagListView()
            } label: {
                countLabel("Tags", systemImage: "tag", count: tags.count)
            }
        } header: {
            Text("Study Items")
        } footer: {
            Text("Inspect stored values and manage items, field definitions and global tags.")
        }
    }

    private func countLabel(_ title: String, systemImage: String, count: Int) -> some View {
        LabeledContent {
            Text("\(count)").monospacedDigit()
        } label: {
            Label(title, systemImage: systemImage)
        }
    }

    @ViewBuilder
    private func modelLink<Destination: View>(
        title: String,
        systemImage: String,
        count: Int,
        @ViewBuilder destination: () -> Destination
    ) -> some View {
        NavigationLink {
            destination()
        } label: {
            countLabel(title, systemImage: systemImage, count: count)
        }
    }
}

#Preview {
    NavigationStack {
        DebugDataView()
    }
    .modelContainer(
        for: AppSchema.models,
        inMemory: true
    )
}
