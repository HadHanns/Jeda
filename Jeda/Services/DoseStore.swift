import Foundation
import SwiftData

struct HealthMedicationSnapshot: Sendable {
    let id: String
    let displayName: String
    let isArchived: Bool
}

struct HealthDoseSnapshot: Sendable {
    let healthUUID: UUID
    let medicationId: String
    let takenAt: Date
    let scheduledAt: Date?
    let status: DoseStatus
}

@MainActor
enum DoseStore {
    static func upsertHealthMedications(_ snapshots: [HealthMedicationSnapshot], in context: ModelContext) throws {
        let existing = try context.fetch(FetchDescriptor<Medication>())
        var byId = Dictionary(uniqueKeysWithValues: existing.map { ($0.id, $0) })

        for item in snapshots {
            if let med = byId[item.id] {
                med.displayName = item.displayName
                med.isArchived = item.isArchived
                med.source = .health
            } else {
                let med = Medication(
                    id: item.id,
                    displayName: item.displayName,
                    source: .health,
                    isTracked: true,
                    isArchived: item.isArchived
                )
                context.insert(med)
                byId[item.id] = med
            }
        }
        try context.save()
    }

    @discardableResult
    static func upsertHealthDoses(_ snapshots: [HealthDoseSnapshot], in context: ModelContext) throws -> Int {
        let existing = try context.fetch(FetchDescriptor<DoseEvent>())
        var byHealthUUID: [UUID: DoseEvent] = [:]
        for dose in existing {
            if let uuid = dose.healthUUID {
                byHealthUUID[uuid] = dose
            }
        }

        var newlyInsertedTakenCount = 0
        for item in snapshots {
            if let existingDose = byHealthUUID[item.healthUUID] {
                existingDose.medicationId = item.medicationId
                existingDose.takenAt = item.takenAt
                existingDose.scheduledAt = item.scheduledAt
                existingDose.status = item.status
            } else {
                let dose = DoseEvent(
                    healthUUID: item.healthUUID,
                    medicationId: item.medicationId,
                    takenAt: item.takenAt,
                    scheduledAt: item.scheduledAt,
                    source: .health,
                    status: item.status
                )
                context.insert(dose)
                byHealthUUID[item.healthUUID] = dose
                if item.status == .taken {
                    newlyInsertedTakenCount += 1
                }
            }
        }
        try context.save()
        return newlyInsertedTakenCount
    }

    @discardableResult
    static func addManualMedication(displayName: String, in context: ModelContext) throws -> Medication {
        let trimmed = displayName.trimmingCharacters(in: .whitespacesAndNewlines)
        let med = Medication(displayName: trimmed, source: .manual, isTracked: true, isArchived: false)
        context.insert(med)
        try context.save()
        return med
    }

    @discardableResult
    static func recordManualDose(
        medication: Medication,
        takenAt: Date,
        in context: ModelContext
    ) throws -> DoseEvent {
        let dose = DoseEvent(
            medicationId: medication.id,
            takenAt: takenAt,
            source: .manual,
            status: .taken
        )
        context.insert(dose)
        try context.save()
        return dose
    }

    static func updateManualDose(
        _ dose: DoseEvent,
        medicationId: String,
        takenAt: Date,
        in context: ModelContext
    ) throws {
        guard dose.source == .manual else { return }
        dose.medicationId = medicationId
        dose.takenAt = takenAt
        try context.save()
    }

    static func deleteDose(_ dose: DoseEvent, in context: ModelContext) throws {
        context.delete(dose)
        try context.save()
    }
}
