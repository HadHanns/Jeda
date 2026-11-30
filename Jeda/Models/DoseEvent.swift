import Foundation
import SwiftData

/// Status of a recorded dose event; only `taken` is included in statistics.
enum DoseStatus: String, Codable, Sendable {
    case taken
    case skipped
}

@Model
final class DoseEvent {
    @Attribute(.unique) var id: UUID
    var healthUUID: UUID?
    var medicationId: String
    var takenAt: Date
    var scheduledAt: Date?
    var sourceRaw: String
    var statusRaw: String

    var source: DoseSource {
        get { DoseSource(rawValue: sourceRaw) ?? .manual }
        set { sourceRaw = newValue.rawValue }
    }

    var status: DoseStatus {
        get { DoseStatus(rawValue: statusRaw) ?? .taken }
        set { statusRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        healthUUID: UUID? = nil,
        medicationId: String,
        takenAt: Date,
        scheduledAt: Date? = nil,
        source: DoseSource,
        status: DoseStatus = .taken
    ) {
        self.id = id
        self.healthUUID = healthUUID
        self.medicationId = medicationId
        self.takenAt = takenAt
        self.scheduledAt = scheduledAt
        self.sourceRaw = source.rawValue
        self.statusRaw = status.rawValue
    }
}
