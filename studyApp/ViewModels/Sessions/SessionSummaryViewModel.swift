import Foundation
import SwiftData

/// Presents a just-finished session and records where it happened.
@Observable
final class SessionSummaryViewModel {
    private let session: StudySession
    private let tracking: StudyTrackingViewModel

    init(session: StudySession, tracking: StudyTrackingViewModel) {
        self.session = session
        self.tracking = tracking
    }

    var subjectName: String? { session.subjectName }

    var startedAt: Date { session.startedAt }

    var endedAt: Date { session.endedAt ?? session.startedAt }

    var spans: [StudySpan] { StudyTimeline.spans(for: session, now: endedAt) }

    var studyDuration: TimeInterval { spans.reduce(0) { $0 + $1.duration } }

    var placeName: String? { session.location?.locationLabel }

    func selectPlace(_ place: StudyLocation?, context: ModelContext) {
        tracking.selectPlace(place, for: session, context: context)
    }
}
