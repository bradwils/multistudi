import Foundation
import SwiftData
import Testing
@testable import studyApp

@MainActor
struct SessionSummaryTests {
    private func makeContainer() throws -> ModelContainer {
        let schema = Schema(AppSchema.models)
        return try ModelContainer(
            for: schema,
            configurations: ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        )
    }

    @Test("A finished session is offered for summary and its place can still be changed")
    func placeChosenAfterFinishPersists() throws {
        let container = try makeContainer()
        let context = ModelContext(container)
        context.autosaveEnabled = false
        let library = StudyLocation(name: "Library")
        let cafe = StudyLocation(name: "Café")
        context.insert(library)
        context.insert(cafe)
        var current = Date(timeIntervalSinceReferenceDate: 1_000)
        let tracking = StudyTrackingViewModel(now: { current })

        tracking.selectPlace(library, context: context)
        tracking.startSession(context: context)
        current += 60
        tracking.finishSession(context: context)

        let finished = try #require(tracking.finishedSession)
        let summary = SessionSummaryViewModel(session: finished, tracking: tracking)
        #expect(summary.placeName == "Library")
        #expect(summary.studyDuration == 60)

        summary.selectPlace(cafe, context: context)

        let reader = ModelContext(container)
        let stored = try #require(try reader.fetch(FetchDescriptor<StudySession>()).first)
        #expect(stored.location?.locationLabel == "Café")
        #expect(try reader.fetchCount(FetchDescriptor<SessionLocation>()) == 1)
        #expect(tracking.selectedPlaceName == "Café")
    }

    @Test("The summary's study time leaves out breaks")
    func studyTimeExcludesBreaks() throws {
        let container = try makeContainer()
        let context = ModelContext(container)
        var current = Date(timeIntervalSinceReferenceDate: 1_000)
        let tracking = StudyTrackingViewModel(now: { current })

        tracking.startSession(context: context)
        current += 60
        tracking.pauseSession(context: context)
        current += 300
        tracking.resumeSession(context: context)
        current += 30
        tracking.finishSession(context: context)

        let summary = SessionSummaryViewModel(session: try #require(tracking.finishedSession), tracking: tracking)
        #expect(summary.studyDuration == 90)
        #expect(summary.endedAt.timeIntervalSince(summary.startedAt) == 390)
    }

    @Test("Cancelling a session offers no summary")
    func cancelledSessionHasNoSummary() throws {
        let container = try makeContainer()
        let context = ModelContext(container)
        let tracking = StudyTrackingViewModel()

        tracking.startSession(context: context)
        tracking.cancelSession(context: context)

        #expect(tracking.finishedSession == nil)
    }
}
