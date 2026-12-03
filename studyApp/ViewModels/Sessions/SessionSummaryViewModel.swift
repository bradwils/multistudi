import Foundation
import SwiftData

/// Presents a just-finished session and records where it happened.
///
/// ## Declaration
///
/// ```swift
/// @Observable final class SessionSummaryViewModel
/// ```
///
/// Backs the end-of-session sheet, which appears while
/// `StudyTrackingViewModel.finishedSession` is set. Reads come straight from the session;
/// the place choice goes through ``StudyTrackingViewModel`` so the active-place state and
/// the save path stay in one owner.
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

    /// Study time only; breaks are excluded because they are the gaps between spans.
    var spans: [StudySpan] { StudyTimeline.spans(for: session, now: endedAt) }

    var studyDuration: TimeInterval { spans.reduce(0) { $0 + $1.duration } }

    var placeName: String? { session.location?.locationLabel }

    /// Replaces the session's place, or clears it when `place` is `nil`, and saves.
    func selectPlace(_ place: StudyLocation?, context: ModelContext) {
        tracking.selectPlace(place, for: session, context: context)
    }
}
