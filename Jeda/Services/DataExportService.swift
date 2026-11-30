import Foundation
import SwiftData

@MainActor
enum DataExportService {
    static func generateCSV(
        medications: [Medication],
        doses: [DoseEvent],
        labels: [StateLabel]
    ) -> String {
        let isoFormatter = ISO8601DateFormatter()
        let medNames = Dictionary(uniqueKeysWithValues: medications.map { ($0.id, $0.displayName) })

        var rows: [String] = ["record_type,timestamp,medication,status_or_state,source_or_origin,minutes_since_dose"]

        for dose in doses.sorted(by: { $0.takenAt < $1.takenAt }) {
            let medName = medNames[dose.medicationId] ?? dose.medicationId
            rows.append([
                "dose",
                isoFormatter.string(from: dose.takenAt),
                escapeCSV(medName),
                dose.status.rawValue,
                dose.source.rawValue,
                ""
            ].joined(separator: ","))
        }

        for label in labels.sorted(by: { $0.createdAt < $1.createdAt }) {
            let minutes = label.minutesSinceDose.map(String.init) ?? ""
            rows.append([
                "state_label",
                isoFormatter.string(from: label.createdAt),
                "",
                label.state.rawValue,
                label.origin.rawValue,
                minutes
            ].joined(separator: ","))
        }

        return rows.joined(separator: "\n")
    }

    static func writeTemporaryCSV(
        medications: [Medication],
        doses: [DoseEvent],
        labels: [StateLabel]
    ) throws -> URL {
        let csv = generateCSV(medications: medications, doses: doses, labels: labels)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Jeda-Export.csv")
        try csv.write(to: url, atomically: true, encoding: .utf8)
        return url
    }

    static func deleteAllData(
        in context: ModelContext,
        notificationManager: NotificationManager
    ) async throws {
        await notificationManager.cancelAllScheduled()

        try context.delete(model: DoseEvent.self)
        try context.delete(model: StateLabel.self)
        try context.delete(model: Medication.self)

        let settingsList = try context.fetch(FetchDescriptor<AppSettings>())
        for settings in settingsList {
            settings.remindersEnabled = true
            settings.promptOffsetMinutes = [45]
            settings.maxPromptsPerDay = 4
            settings.quietHoursStartMinutes = 22 * 60
            settings.quietHoursEndMinutes = 7 * 60
            settings.language = .system
            settings.hasAcceptedDisclaimer = false
        }
        try context.save()
    }

    private static func escapeCSV(_ value: String) -> String {
        if value.contains(",") || value.contains("\"") || value.contains("\n") {
            let escaped = value.replacingOccurrences(of: "\"", with: "\"\"")
            return "\"\(escaped)\""
        }
        return value
    }
}
