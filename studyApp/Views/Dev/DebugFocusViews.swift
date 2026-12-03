import SwiftUI

/// > Important: Dev only. Not part of any user flow; see "Developer-Only Views" in AGENTS.md.
struct DebugSessionFocusView: View {
    let session: StudySession

    var body: some View {
        let now = Date()
        let spans = StudyTimeline.spans(for: session, now: now)
        let totals = StudyTimeline.totals(spans)
        List {
            Section("Study Time by Kind") {
                ForEach(StudyTimeKind.allCases, id: \.self) { kind in
                    LabeledContent(kind.title, value: DebugRecordValue.duration(totals[kind, default: 0]))
                }
                LabeledContent("Total", value: DebugRecordValue.duration(spans.reduce(0) { $0 + $1.duration }))
                LabeledContent("Session active time", value: DebugRecordValue.duration(session.totalActiveDuration))
            }
            Section("Spans") {
                if spans.isEmpty { Text("—") }
                ForEach(Array(spans.enumerated()), id: \.offset) { _, span in
                    LabeledContent(span.kind.title) {
                        Text("\(DebugRecordValue.date(span.start)) · \(DebugRecordValue.duration(span.duration))")
                            .font(.caption)
                    }
                }
            }
            Section("Focus Blocks") {
                if session.focusBlocks.isEmpty { Text("—") }
                ForEach(session.focusBlocks.sorted { $0.startedAt < $1.startedAt }) { block in
                    NavigationLink {
                        DebugFocusBlockDetailView(session: session, block: block)
                    } label: {
                        LabeledContent(
                            DebugRecordValue.date(block.startedAt),
                            value: DebugFocusBlockOutcome(spans: spans, block: block, now: now).title
                        )
                    }
                }
            }
        }
        .navigationTitle("Focus")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// > Important: Dev only. Not part of any user flow; see "Developer-Only Views" in AGENTS.md.
struct DebugFocusBlockDetailView: View {
    let session: StudySession
    let block: FocusBlock

    var body: some View {
        let now = Date()
        let spans = StudyTimeline.spans(for: session, now: now)
        let outcome = DebugFocusBlockOutcome(spans: spans, block: block, now: now)
        List {
            Section("Focus Block") {
                LabeledContent("Started", value: DebugRecordValue.date(block.startedAt))
                LabeledContent("Ended", value: block.endedAt.map { DebugRecordValue.date($0) } ?? "— (open)")
                LabeledContent("Target", value: DebugRecordValue.duration(block.targetDuration))
                LabeledContent("Elapsed", value: DebugRecordValue.duration((block.endedAt ?? now).timeIntervalSince(block.startedAt)))
            }
            Section("Derived") {
                LabeledContent("Outcome", value: outcome.title)
                LabeledContent("Study time in block", value: DebugRecordValue.duration(outcome.studyTime))
                ForEach(StudyTimeKind.allCases, id: \.self) { kind in
                    LabeledContent(kind.title, value: DebugRecordValue.duration(outcome.totals[kind, default: 0]))
                }
            }
            Section("Related Records") {
                NavigationLink {
                    DebugStudySessionDetailView(session: session)
                } label: {
                    LabeledContent("Session", value: DebugRecordValue.date(session.startedAt))
                }
            }
        }
        .navigationTitle("Focus Block")
        .navigationBarTitleDisplayMode(.inline)
    }
}

/// > Important: Dev only. Not part of any user flow; see "Developer-Only Views" in AGENTS.md.
private struct DebugFocusBlockOutcome {
    let title: String
    let studyTime: TimeInterval
    let totals: [StudyTimeKind: TimeInterval]

    init(spans: [StudySpan], block: FocusBlock, now: Date) {
        let end = block.endedAt ?? now
        let window = end >= block.startedAt ? DateInterval(start: block.startedAt, end: end) : nil
        let clipped = spans.compactMap { span -> StudySpan? in
            guard let window, let overlap = DateInterval(start: span.start, end: span.end).intersection(with: window),
                  overlap.duration > 0 else { return nil }
            return StudySpan(kind: span.kind, start: overlap.start, end: overlap.end)
        }
        totals = StudyTimeline.totals(clipped)
        studyTime = clipped.reduce(0) { $0 + $1.duration }
        if block.endedAt == nil {
            title = "Open"
        } else if totals[.focusCompleted, default: 0] > 0 {
            title = "Completed"
        } else if totals[.focusEndedEarly, default: 0] > 0 {
            title = "Ended early"
        } else {
            title = "No study time"
        }
    }
}
