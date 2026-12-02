import Foundation
import SwiftData

/// A place the user can select while studying.
///
/// Sessions copy ``name`` into `SessionLocation.locationLabel`, so renaming or deleting
/// an option leaves past sessions unchanged.
@Model
final class StudyLocation {
    @Attribute(.unique) var id: UUID
    var name: String
    var systemImage: String
    var showsInPicker: Bool
    var createdAt: Date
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
