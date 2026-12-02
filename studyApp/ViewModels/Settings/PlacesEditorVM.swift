import Foundation
import SwiftData

@Observable
final class PlacesEditorVM {
    var newPlaceName: String = ""

    private var trimmedName: String { newPlaceName.trimmingCharacters(in: .whitespacesAndNewlines) }

    var canAddPlace: Bool { !trimmedName.isEmpty && trimmedName.count <= 32 }

    static func seedStarterLocations(context: ModelContext, defaults: UserDefaults = .standard) {
        let seedKey = "didSeedStudyLocations"
        guard !defaults.bool(forKey: seedKey),
              let locationCount = try? context.fetchCount(FetchDescriptor<StudyLocation>()) else { return }

        // The store may have saved before the first-launch flag was written.
        if locationCount == 0 {
            let starters = [
                StudyLocation(name: "Home", systemImage: "house"),
                StudyLocation(name: "Library", systemImage: "books.vertical"),
                StudyLocation(name: "Café", systemImage: "cup.and.saucer"),
                StudyLocation(name: "Campus", systemImage: "building.columns"),
                StudyLocation(name: "Work", systemImage: "briefcase"),
                StudyLocation(name: "Transit", systemImage: "tram")
            ]
            starters.forEach { context.insert($0) }
            do {
                try context.save()
            } catch {
                starters.forEach { context.delete($0) }
                return
            }
        }
        defaults.set(true, forKey: seedKey)
    }

    /// Returns `false` when the name is invalid or a place with that name already exists.
    @discardableResult
    func addPlace(context: ModelContext) -> Bool {
        guard canAddPlace else { return false }
        let name = trimmedName
        let existing = (try? context.fetch(FetchDescriptor<StudyLocation>())) ?? []
        guard !existing.contains(where: { $0.name.localizedCaseInsensitiveCompare(name) == .orderedSame }) else {
            return false
        }

        context.insert(StudyLocation(name: name))
        try? context.save()
        newPlaceName = ""
        return true
    }

    func setShowsInPicker(_ shows: Bool, for place: StudyLocation, context: ModelContext) {
        place.showsInPicker = shows
        try? context.save()
    }

    func removePlace(_ place: StudyLocation, context: ModelContext) {
        context.delete(place)
        try? context.save()
    }
}
