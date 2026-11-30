import Foundation
import SwiftData

/// Patient-reported motor state.
enum MotorState: String, Codable, Sendable, CaseIterable {
    case on
    case off
    case dyskinesia
}

/// How the state label was captured.
enum LabelOrigin: String, Codable, Sendable {
    case reminder
    case quick
}

@Model
final class StateLabel {
    @Attribute(.unique) var id: UUID
    var createdAt: Date
    var stateRaw: String
    var originRaw: String
    var doseEventId: UUID?
    var minutesSinceDose: Int?

    var state: MotorState {
        get { MotorState(rawValue: stateRaw) ?? .on }
        set { stateRaw = newValue.rawValue }
    }

    var origin: LabelOrigin {
        get { LabelOrigin(rawValue: originRaw) ?? .quick }
        set { originRaw = newValue.rawValue }
    }

    init(
        id: UUID = UUID(),
        createdAt: Date = .now,
        state: MotorState,
        origin: LabelOrigin,
        doseEventId: UUID? = nil,
        minutesSinceDose: Int? = nil
    ) {
        self.id = id
        self.createdAt = createdAt
        self.stateRaw = state.rawValue
        self.originRaw = origin.rawValue
        self.doseEventId = doseEventId
        self.minutesSinceDose = minutesSinceDose
    }
}
