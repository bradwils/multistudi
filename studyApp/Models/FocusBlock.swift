import Foundation
import SwiftData

/// One focus countdown the user ran during a study session.
///
/// ## Declaration
///
/// ```swift
/// @Model final class FocusBlock
/// ```
///
/// Records only the wall-clock window and the target. Whether the block was completed
/// or ended early is derived later by ``StudyTimeline`` from the session's sections, so
/// a saved block never needs rewriting.
///
/// > Important: Owned by `StudySession.focusBlocks` with a cascade delete rule and no
/// > inverse, so a block can't navigate back to its session.
@Model
final class FocusBlock {
    var startedAt: Date
    /// When the countdown was reset or the session finished; `nil` while it is running.
    var endedAt: Date?
    /// The countdown length chosen at start, in seconds of active study.
    var targetDuration: TimeInterval

    init(startedAt: Date, endedAt: Date? = nil, targetDuration: TimeInterval) {
        self.startedAt = startedAt
        self.endedAt = endedAt
        self.targetDuration = targetDuration
    }
}
