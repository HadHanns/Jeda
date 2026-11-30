import Foundation
import SwiftData

/// Origin of a medication or dose record.
enum DoseSource: String, Codable, Sendable {
    case health
    case manual
}

@Model
final class Medication {
    @Attribute(.unique) var id: String
    var displayName: String
    var sourceRaw: String
    var isTracked: Bool
    var isArchived: Bool

    var source: DoseSource {
        get { DoseSource(rawValue: sourceRaw) ?? .manual }
        set { sourceRaw = newValue.rawValue }
    }

    init(
        id: String = UUID().uuidString,
        displayName: String,
        source: DoseSource,
        isTracked: Bool = true,
        isArchived: Bool = false
    ) {
        self.id = id
        self.displayName = displayName
        self.sourceRaw = source.rawValue
        self.isTracked = isTracked
        self.isArchived = isArchived
    }
}
