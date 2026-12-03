import SwiftUI
import SwiftData

struct SessionDetailView: View {
    @Bindable var session: StudySession

    @Environment(\.modelContext) private var modelContext

    var body: some View {
        List {
			Section() {
                LabeledContent("Subject", value: session.subjectName ?? "subjectName missing")
                LabeledContent("Started", value: formattedTimestamp(session.startedAt))
                if let endedAt = session.endedAt {
                    LabeledContent("Ended", value: formattedTimestamp(endedAt))
                } else {
                    LabeledContent("Status", value: "In progress")
                }
                LabeledContent("Total duration", value: formattedDuration(session.totalDuration))
                LabeledContent("Active duration", value: formattedDuration(session.totalActiveDuration))
			} header: {
				HStack {
					Text("Overview")
					Spacer()
					if (session.subject == nil) {
						Text("NO SUBJECT ATTATCHED")
							.foregroundStyle(Color.red)
							.bold()
					}
				}
			}

            studyTimeSection

            if let studyScore = session.studyScore {
                Section("Score") {
                    LabeledContent("Study score", value: "\(studyScore)/10")
                }
            }

            Section("Notes") {
                TextField("Add a note", text: notes, axis: .vertical)
                    .accessibilityIdentifier("sessionNotesField")
            }

            if let breaks = session.breaks, !breaks.isEmpty {
                Section("Breaks (\(breaks.count))") {
                    ForEach(breaks) { studyBreak in
                        VStack(alignment: .leading) {
                            Text(formattedTime(studyBreak.startedAt))
                            Text(formattedDuration(studyBreak.duration))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            if let sections = session.sections, !sections.isEmpty {
                Section("Sections (\(sections.count))") {
                    ForEach(sections) { section in
                        VStack(alignment: .leading) {
                            Text(formattedTime(section.startedAt))
                            Text(formattedDuration(section.duration))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            if let location = session.location {
                Section("Location") {
                    LabeledContent("Label", value: location.locationLabel)
                    if let description = location.locationDescription {
                        LabeledContent("Description", value: description)
                    }
                }
            }

            if let friends = session.friends, !friends.isEmpty {
                Section("Studied with") {
                    ForEach(friends, id: \.self) { friend in
                        Text(friend)
                    }
                }
            }

            Section("Other") {
                LabeledContent("Interruptions", value: "\(session.interruptionCount)")
            }
        }
        .navigationTitle(session.subjectName ?? "Session")
        .onDisappear { try? modelContext.save() }
    }

    @ViewBuilder
    private var studyTimeSection: some View {
        let end = session.endedAt ?? .now
        let spans = StudyTimeline.spans(for: session, now: end)
        let totals = StudyTimeline.totals(spans)
        if end > session.startedAt, !spans.isEmpty {
            Section("Study time") {
                SessionStudyBar(spans: spans, range: session.startedAt...end)
                    .padding(.vertical, 4)
                ForEach(StudyTimeKind.allCases, id: \.self) { kind in
                    if let total = totals[kind] {
                        LabeledContent {
                            Text(formattedDuration(total))
                        } label: {
                            Label {
                                Text(kind.title)
                            } icon: {
                                Circle().fill(kind.color).frame(width: 10, height: 10)
                            }
                        }
                    }
                }
            }
        }
    }

    private var notes: Binding<String> {
        Binding(
            get: { session.notes ?? "" },
            set: { session.notes = $0.isEmpty ? nil : $0 }
        )
    }

    /// A date and time in the session's own time zone, for the Started and Ended rows.
    ///
    /// The zone abbreviation is appended only when the session's zone differs from the device's current one,
    /// so a session studied at home reads as plain local time.
    private func formattedTimestamp(_ date: Date) -> String {
        let text = formattedTime(date, dateStyle: .abbreviated)
        let zone = session.timeZone()
        guard zone.identifier != TimeZone.current.identifier,
              let abbreviation = zone.abbreviation(for: date) else { return text }
        return "\(text) \(abbreviation)"
    }

    /// A short time (optionally with a date) rendered in the session's time zone rather than the device's.
    ///
    /// Dates are absolute instants, so the zone passed to the format style decides which clock time is shown.
    /// Pass a `dateStyle` to include the date; the default shows the time only.
    private func formattedTime(_ date: Date, dateStyle: Date.FormatStyle.DateStyle = .omitted) -> String {
        date.formatted(Date.FormatStyle(date: dateStyle, time: .shortened, timeZone: session.timeZone()))
    }

    private func formattedDuration(_ interval: TimeInterval) -> String {
        Duration.seconds(interval).formatted(.time(pattern: .hourMinuteSecond))
    }
}

#Preview {
    NavigationStack {
        SessionDetailView(session: StudySession(startedAt: .now.addingTimeInterval(-3600), endedAt: .now))
    }
}
