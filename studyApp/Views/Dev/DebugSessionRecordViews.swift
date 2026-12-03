import SwiftUI

/// > Important: Dev only. Not part of any user flow; see "Developer-Only Views" in AGENTS.md.
struct DebugSubjectDetailView: View {
    let subject: Subject

    var body: some View {
        List {
            Section("Subject") {
                LabeledContent("Name", value: DebugRecordValue.text(subject.name))
                LabeledContent("Code", value: DebugRecordValue.text(subject.code))
                LabeledContent("Created", value: DebugRecordValue.date(subject.createdAt))
            }
            Section("Study Sessions") {
                if subject.sessions.isEmpty { Text("—") }
                ForEach(subject.sessions.sorted { $0.startedAt > $1.startedAt }) { session in
                    NavigationLink(DebugRecordValue.date(session.startedAt)) {
                        DebugStudySessionDetailView(session: session)
                    }
                }
            }
            Section("Study Items") {
                if subject.items.isEmpty { Text("—") }
                ForEach(subject.items) { item in
                    NavigationLink(DebugRecordValue.text(item.taskName)) {
                        DebugStudyItemDetailView(item: item)
                    }
                }
            }
            Section("Technical") {
                LabeledContent("ID", value: subject.id.uuidString)
            }
            .foregroundStyle(.secondary)
        }
        .navigationTitle("Subject")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// > Important: Dev only. Not part of any user flow; see "Developer-Only Views" in AGENTS.md.
struct DebugStudySessionDetailView: View {
    let session: StudySession

    var body: some View {
        List {
            overview
            timing
            relatedRecords
            Section("Technical") {
                LabeledContent("ID", value: session.id.uuidString)
            }
            .foregroundStyle(.secondary)
        }
        .navigationTitle("Study Session")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var overview: some View {
        Section("Session") {
            LabeledContent("Saved subject name", value: DebugRecordValue.text(session.subjectName))
            LabeledContent("Study score", value: session.studyScore.map { $0.formatted() } ?? "—")
            LabeledContent("Interruptions", value: session.interruptionCount.formatted())
            LabeledContent("Notes", value: DebugRecordValue.text(session.notes))
            LabeledContent("Friends", value: DebugRecordValue.text(session.friends?.joined(separator: ", ")))
        }
    }

    private var timing: some View {
        Section("Timing") {
            LabeledContent("Started", value: DebugRecordValue.date(session.startedAt))
            LabeledContent("Ended", value: DebugRecordValue.date(session.endedAt))
            LabeledContent("Last paused", value: DebugRecordValue.date(session.lastPausedAt))
            LabeledContent("Total time", value: DebugRecordValue.duration(session.totalDuration))
            LabeledContent("Active time", value: DebugRecordValue.duration(session.totalActiveDuration))
            LabeledContent("Saved break time", value: DebugRecordValue.duration(session.totalBreakDuration))
            LabeledContent("Saved time zone ID", value: DebugRecordValue.text(session.timeZoneID))
            if let timeZoneID = session.timeZoneID, !timeZoneID.isEmpty, TimeZone(identifier: timeZoneID) == nil {
                LabeledContent("Effective time zone", value: "\(session.timeZone().identifier) (fallback)")
            }
        }
    }

    @ViewBuilder
    private var relatedRecords: some View {
        Section("Related Records") {
            if let subject = session.subject {
                NavigationLink {
                    DebugSubjectDetailView(subject: subject)
                } label: {
                    LabeledContent("Subject", value: DebugRecordValue.text(subject.name))
                }
            } else {
                LabeledContent("Subject", value: "—")
            }
            if let location = session.location {
                NavigationLink {
                    DebugSessionLocationDetailView(location: location)
                } label: {
                    LabeledContent("Location", value: DebugRecordValue.text(location.locationLabel))
                }
            } else {
                LabeledContent("Location", value: "—")
            }
        }
        Section("Study Breaks") {
            let breaks = session.breaks ?? []
            if breaks.isEmpty { Text("—") }
            ForEach(breaks.sorted { $0.startedAt < $1.startedAt }) { studyBreak in
                NavigationLink(DebugRecordValue.date(studyBreak.startedAt)) {
                    DebugStudyBreakDetailView(studyBreak: studyBreak)
                }
            }
        }
        Section("Focus") {
            NavigationLink {
                DebugSessionFocusView(session: session)
            } label: {
                LabeledContent("Focus blocks", value: session.focusBlocks.count.formatted())
            }
        }
        Section("Study Sections") {
            let sections = session.sections ?? []
            if sections.isEmpty { Text("—") }
            ForEach(sections.sorted { $0.startedAt < $1.startedAt }) { section in
                NavigationLink(DebugRecordValue.date(section.startedAt)) {
                    DebugStudySectionDetailView(section: section)
                }
            }
        }
    }
}

/// > Important: Dev only. Not part of any user flow; see "Developer-Only Views" in AGENTS.md.
struct DebugStudyBreakDetailView: View {
    let studyBreak: StudyBreak

    var body: some View {
        DebugStudyIntervalDetailView(
            title: "Study Break",
            startedAt: studyBreak.startedAt,
            endedAt: studyBreak.endedAt,
            duration: studyBreak.duration
        )
    }
}

/// > Important: Dev only. Not part of any user flow; see "Developer-Only Views" in AGENTS.md.
struct DebugStudySectionDetailView: View {
    let section: StudySection

    var body: some View {
        DebugStudyIntervalDetailView(
            title: "Study Section",
            startedAt: section.startedAt,
            endedAt: section.endedAt,
            duration: section.duration
        )
    }
}

/// > Important: Dev only. Not part of any user flow; see "Developer-Only Views" in AGENTS.md.
private struct DebugStudyIntervalDetailView: View {
    let title: String
    let startedAt: Date
    let endedAt: Date?
    let duration: TimeInterval

    var body: some View {
        List {
            Section("Timing") {
                LabeledContent("Started", value: DebugRecordValue.date(startedAt))
                LabeledContent("Ended", value: DebugRecordValue.date(endedAt))
                LabeledContent("Duration", value: DebugRecordValue.duration(duration))
            }
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// > Important: Dev only. Not part of any user flow; see "Developer-Only Views" in AGENTS.md.
struct DebugSessionLocationDetailView: View {
    let location: SessionLocation

    var body: some View {
        List {
            Section("Location") {
                LabeledContent("Label", value: DebugRecordValue.text(location.locationLabel))
                LabeledContent("Description", value: DebugRecordValue.text(location.locationDescription))
            }
            Section("Coordinates") {
                LabeledContent("Latitude", value: location.latitude.map { String($0) } ?? "—")
                LabeledContent("Longitude", value: location.longitude.map { String($0) } ?? "—")
            }
        }
        .navigationTitle("Session Location")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// > Important: Dev only. Not part of any user flow; see "Developer-Only Views" in AGENTS.md.
struct DebugRemoteUserDetailView: View {
    let user: RemoteUser

    var body: some View {
        List {
            Section("Profile") {
                LabeledContent("Display name", value: DebugRecordValue.text(user.displayName))
                LabeledContent("Handle", value: DebugRecordValue.text(user.handle))
                LabeledContent("Friend", value: user.isFriend ? "Yes" : "No")
            }
            Section("Activity") {
                LabeledContent("Status", value: user.userStatus?.rawValue.capitalized ?? "—")
                LabeledContent("Last seen", value: DebugRecordValue.date(user.lastSeenAt))
                LabeledContent("Session started", value: DebugRecordValue.date(user.currentSessionStartedAt))
                LabeledContent("Synced", value: DebugRecordValue.date(user.syncedAt))
            }
            Section("Technical") {
                LabeledContent("Remote ID", value: DebugRecordValue.text(user.remoteID))
            }
            .foregroundStyle(.secondary)
        }
        .navigationTitle("Remote User")
        .navigationBarTitleDisplayMode(.inline)
    }
}
