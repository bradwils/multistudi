import Foundation
import SwiftData
import Testing
@testable import studyApp

// Autosave is off so a missing explicit save shows up when a fresh context refetches.
@MainActor
struct StudyLocationTests {
    private func makeContainer() throws -> ModelContainer {
        let schema = Schema(AppSchema.models)
        return try ModelContainer(
            for: schema,
            configurations: ModelConfiguration(schema: schema, isStoredInMemoryOnly: true, cloudKitDatabase: .none)
        )
    }

    private func makeContext(_ container: ModelContainer) -> ModelContext {
        let context = ModelContext(container)
        context.autosaveEnabled = false
        return context
    }

    private func fetchPlaces(_ context: ModelContext) throws -> [StudyLocation] {
        try context.fetch(FetchDescriptor<StudyLocation>())
    }

    @Test("Starter locations are seeded once and stay deleted")
    func seedingDoesNotRestoreDeletedLocations() throws {
        let container = try makeContainer()
        let suiteName = "StudyLocationTests.\(UUID())"
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }

        PlacesEditorVM.seedStarterLocations(context: makeContext(container), defaults: defaults)
        PlacesEditorVM.seedStarterLocations(context: makeContext(container), defaults: defaults)

        let context = makeContext(container)
        let places = try fetchPlaces(context)
        #expect(places.map(\.name).sorted() == ["Café", "Campus", "Home", "Library", "Transit", "Work"])
        #expect(places.allSatisfy { $0.showsInPicker })

        let vm = PlacesEditorVM()
        places.forEach { vm.removePlace($0, context: context) }
        let reopenedDefaults = try #require(UserDefaults(suiteName: suiteName))
        PlacesEditorVM.seedStarterLocations(context: makeContext(container), defaults: reopenedDefaults)
        #expect(try fetchPlaces(makeContext(container)).isEmpty)
    }

    @Test("Adding a place trims the name and rejects duplicates")
    func addingPlaceRejectsDuplicateNames() throws {
        let container = try makeContainer()
        let context = makeContext(container)
        context.insert(StudyLocation(name: "Library"))
        try context.save()
        let vm = PlacesEditorVM()

        vm.newPlaceName = "  Gran's house "
        #expect(vm.addPlace(context: context))
        #expect(vm.newPlaceName.isEmpty)

        vm.newPlaceName = "gran's HOUSE"
        #expect(!vm.addPlace(context: context))
        vm.newPlaceName = "library"
        #expect(!vm.addPlace(context: context))

        let places = try fetchPlaces(makeContext(container))
        let custom = try #require(places.first { $0.name == "Gran's house" })
        #expect(places.count == 2)
        #expect(custom.showsInPicker)
    }

    @Test("Hiding a place from the picker persists")
    func hidingPlacePersists() throws {
        let container = try makeContainer()
        let context = makeContext(container)
        let home = StudyLocation(name: "Home")
        context.insert(home)
        try context.save()
        let vm = PlacesEditorVM()

        vm.setShowsInPicker(false, for: home, context: context)

        let stored = try #require(try fetchPlaces(makeContext(container)).first)
        #expect(!stored.showsInPicker)
    }

    @Test("The chosen place is saved on the session and remembered for the next one")
    func chosenPlacePersistsOnSession() throws {
        let container = try makeContainer()
        let context = makeContext(container)
        let library = StudyLocation(name: "Library")
        let cafe = StudyLocation(name: "Café")
        context.insert(library)
        context.insert(cafe)
        var current = Date(timeIntervalSinceReferenceDate: 1_000)
        let vm = StudyTrackingViewModel(now: { current })

        vm.selectPlace(library, context: context)
        vm.startSession(context: context)
        current += 60
        vm.selectPlace(cafe, context: context)
        current += 60
        vm.pauseSession(context: context)
        vm.finishSession(context: context)

        let reader = makeContext(container)
        let session = try #require(try reader.fetch(FetchDescriptor<StudySession>()).first)
        #expect(session.location?.locationLabel == "Café")
        #expect(try reader.fetch(FetchDescriptor<SessionLocation>()).count == 1)
        let storedCafe = try #require(try fetchPlaces(reader).first { $0.name == "Café" })
        #expect(storedCafe.lastUsedAt == Date(timeIntervalSinceReferenceDate: 1_060))

        let nextLaunch = StudyTrackingViewModel(now: { current })
        nextLaunch.restoreLastPlace(context: reader)
        #expect(nextLaunch.selectedPlaceName == "Café")

        PlacesEditorVM().removePlace(cafe, context: context)
        let history = try #require(try makeContext(container).fetch(FetchDescriptor<StudySession>()).first)
        #expect(history.location?.locationLabel == "Café")
    }

    @Test("Choosing no place is not undone by restoring the last place")
    func noPlaceSurvivesRestore() throws {
        let container = try makeContainer()
        let context = makeContext(container)
        let library = StudyLocation(name: "Library")
        context.insert(library)
        let vm = StudyTrackingViewModel()

        vm.selectPlace(library, context: context)
        vm.selectPlace(nil, context: context)
        vm.restoreLastPlace(context: context)

        #expect(vm.selectedPlaceName == nil)
    }
}
