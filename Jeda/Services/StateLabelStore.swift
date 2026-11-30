import Foundation
import SwiftData

@MainActor
enum StateLabelStore {
    private static let maxDoseLookbackSeconds: TimeInterval = 8 * 3600

    /// Finds the nearest prior `taken` dose within 8 hours before `timestamp`.
    static func findNearestPreviousTakenDose(
        before timestamp: Date,
        in doses: [DoseEvent]
    ) -> (doseId: UUID, minutesSinceDose: Int)? {
        let candidate = doses
            .filter { dose in
                dose.status == .taken
                && dose.takenAt <= timestamp
                && timestamp.timeIntervalSince(dose.takenAt) <= maxDoseLookbackSeconds
            }
            .max(by: { $0.takenAt < $1.takenAt })

        guard let dose = candidate else { return nil }
        let minutes = Int(timestamp.timeIntervalSince(dose.takenAt) / 60)
        return (dose.id, minutes)
    }

    @discardableResult
    static func recordLabel(
        state: MotorState,
        origin: LabelOrigin,
        at timestamp: Date = .now,
        in context: ModelContext
    ) throws -> StateLabel {
        let doses = try context.fetch(FetchDescriptor<DoseEvent>())
        let match = findNearestPreviousTakenDose(before: timestamp, in: doses)
        let label = StateLabel(
            createdAt: timestamp,
            state: state,
            origin: origin,
            doseEventId: match?.doseId,
            minutesSinceDose: match?.minutesSinceDose
        )
        context.insert(label)
        try context.save()
        return label
    }

    static func deleteLabel(_ label: StateLabel, in context: ModelContext) throws {
        context.delete(label)
        try context.save()
    }
}
