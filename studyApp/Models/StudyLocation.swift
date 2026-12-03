import Foundation
import SwiftData

/// A place the user can select while studying.
///
/// ## Declaration
///
/// ```swift
/// @Model final class StudyLocation
/// ```
///
/// Sessions copy ``name`` into `SessionLocation.locationLabel`, so renaming or deleting
/// an option leaves past sessions unchanged.
@Model
final class StudyLocation {
    @Attribute(.unique) var id: UUID
    var name: String
    var systemImage: String
    /// Hides the place from the pickers without deleting it; Settings › Places toggles it.
    var showsInPicker: Bool
    var createdAt: Date
    /// Set on each selection; the most recent one is restored as the next session's place.
    var lastUsedAt: Date?

    init(
        id: UUID = UUID(),
        name: String,
        systemImage: String = "mappin.and.ellipse",
        showsInPicker: Bool = true,
        createdAt: Date = Date(),
        lastUsedAt: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.systemImage = systemImage
        self.showsInPicker = showsInPicker
        self.createdAt = createdAt
        self.lastUsedAt = lastUsedAt
    }
}
