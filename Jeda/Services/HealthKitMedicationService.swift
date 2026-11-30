import Foundation
import HealthKit
import Observation
import SwiftData

enum HealthAuthState: Equatable, Sendable {
    case unknown
    case authorized
    case denied
    case unavailable
}

@MainActor
@Observable
final class HealthKitMedicationService {
    var authorizationState: HealthAuthState = .unknown
    var isSyncing = false

    private let healthStore: HKHealthStore?
    private let anchorDefaultsKey = "jeda.health.medicationDoseAnchor"
    private let skippedDefaultsKey = "jeda.health.skippedOnboardingPrompt"

    init() {
        if HKHealthStore.isHealthDataAvailable() {
            self.healthStore = HKHealthStore()
            if UserDefaults.standard.bool(forKey: skippedDefaultsKey) {
                self.authorizationState = .denied
            }
        } else {
            self.healthStore = nil
            self.authorizationState = .unavailable
        }
    }

    func skipHealthAuthorization() {
        UserDefaults.standard.set(true, forKey: skippedDefaultsKey)
        authorizationState = .denied
    }

    func requestAuthorization() async {
        guard let healthStore else {
            authorizationState = .unavailable
            return
        }

        do {
            let doseType = HKObjectType.medicationDoseEventType()
            let medType = HKObjectType.userAnnotatedMedicationType()
            try await healthStore.requestAuthorization(toShare: [], read: [doseType])
            try await healthStore.requestPerObjectReadAuthorization(for: medType, predicate: nil)
            UserDefaults.standard.set(false, forKey: skippedDefaultsKey)
            authorizationState = .authorized
        } catch {
            authorizationState = .denied
        }
    }

    func sync(into context: ModelContext) async {
        guard let healthStore, !isSyncing else { return }
        isSyncing = true
        defer { isSyncing = false }

        do {
            let medDescriptor = HKUserAnnotatedMedicationQueryDescriptor(predicate: nil, limit: nil)
            let annotatedMeds = try await medDescriptor.result(for: healthStore)
            let medSnapshots: [HealthMedicationSnapshot] = annotatedMeds.map { item in
                let name = item.nickname?.trimmingCharacters(in: .whitespacesAndNewlines)
                let displayName = (name?.isEmpty == false) ? name! : item.medication.displayText
                return HealthMedicationSnapshot(
                    id: Self.stableId(for: item.medication.identifier),
                    displayName: displayName,
                    isArchived: item.isArchived
                )
            }
            try DoseStore.upsertHealthMedications(medSnapshots, in: context)

            let doseType = HKObjectType.medicationDoseEventType()
            let anchorDescriptor = HKAnchoredObjectQueryDescriptor(
                predicates: [.sample(type: doseType)],
                anchor: loadAnchor()
            )
            let result = try await anchorDescriptor.result(for: healthStore)
            let doseSnapshots: [HealthDoseSnapshot] = result.addedSamples.compactMap { sample in
                guard let doseSample = sample as? HKMedicationDoseEvent,
                      let status = Self.mapStatus(doseSample.logStatus) else { return nil }
                return HealthDoseSnapshot(
                    healthUUID: doseSample.uuid,
                    medicationId: Self.stableId(for: doseSample.medicationConceptIdentifier),
                    takenAt: doseSample.startDate,
                    scheduledAt: doseSample.scheduledDate,
                    status: status
                )
            }
            try DoseStore.upsertHealthDoses(doseSnapshots, in: context)
            saveAnchor(result.newAnchor)
            if !annotatedMeds.isEmpty || !doseSnapshots.isEmpty {
                authorizationState = .authorized
            }
        } catch {
            // Keep app functional with manual logging if HealthKit authorization was not granted.
        }
    }

    private static func mapStatus(_ logStatus: HKMedicationDoseEvent.LogStatus) -> DoseStatus? {
        switch logStatus {
        case .taken:
            return .taken
        case .skipped:
            return .skipped
        default:
            return nil
        }
    }

    private static func stableId(for identifier: HKHealthConceptIdentifier) -> String {
        if let data = try? NSKeyedArchiver.archivedData(withRootObject: identifier, requiringSecureCoding: true) {
            return data.base64EncodedString()
        }
        return identifier.description
    }

    private func loadAnchor() -> HKQueryAnchor? {
        guard let data = UserDefaults.standard.data(forKey: anchorDefaultsKey) else { return nil }
        return try? NSKeyedUnarchiver.unarchivedObject(ofClass: HKQueryAnchor.self, from: data)
    }

    private func saveAnchor(_ anchor: HKQueryAnchor) {
        if let data = try? NSKeyedArchiver.archivedData(withRootObject: anchor, requiringSecureCoding: true) {
            UserDefaults.standard.set(data, forKey: anchorDefaultsKey)
        }
    }
}
