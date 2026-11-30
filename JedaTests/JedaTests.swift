import PDFKit
import XCTest
import SwiftData
@testable import Jeda

@MainActor
final class JedaModelAndCopyTests: XCTestCase {
    private func makeInMemoryContainer() throws -> ModelContainer {
        let schema = Schema([
            Medication.self,
            DoseEvent.self,
            StateLabel.self,
            AppSettings.self
        ])
        let config = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: true,
            cloudKitDatabase: .none
        )
        return try ModelContainer(for: schema, configurations: [config])
    }

    func testMedicationDefaultsAndPersistence() throws {
        let container = try makeInMemoryContainer()
        let context = container.mainContext

        let med = Medication(id: "med-1", displayName: "Levodopa", source: .health)
        context.insert(med)
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<Medication>())
        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched[0].id, "med-1")
        XCTAssertEqual(fetched[0].displayName, "Levodopa")
        XCTAssertEqual(fetched[0].source, .health)
        XCTAssertTrue(fetched[0].isTracked)
        XCTAssertFalse(fetched[0].isArchived)
    }

    func testDoseEventPersistence() throws {
        let container = try makeInMemoryContainer()
        let context = container.mainContext

        let healthID = UUID()
        let now = Date(timeIntervalSince1970: 1_700_000_000)
        let dose = DoseEvent(
            healthUUID: healthID,
            medicationId: "med-1",
            takenAt: now,
            scheduledAt: now.addingTimeInterval(-300),
            source: .health,
            status: .taken
        )
        context.insert(dose)
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<DoseEvent>())
        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched[0].healthUUID, healthID)
        XCTAssertEqual(fetched[0].source, .health)
        XCTAssertEqual(fetched[0].status, .taken)
    }

    func testStateLabelPersistence() throws {
        let container = try makeInMemoryContainer()
        let context = container.mainContext

        let doseID = UUID()
        let label = StateLabel(
            state: .off,
            origin: .quick,
            doseEventId: doseID,
            minutesSinceDose: 52
        )
        context.insert(label)
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<StateLabel>())
        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched[0].state, .off)
        XCTAssertEqual(fetched[0].origin, .quick)
        XCTAssertEqual(fetched[0].doseEventId, doseID)
        XCTAssertEqual(fetched[0].minutesSinceDose, 52)
    }

    func testAppSettingsDefaults() throws {
        let container = try makeInMemoryContainer()
        let context = container.mainContext

        let settings = AppSettings()
        context.insert(settings)
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<AppSettings>())
        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched[0].promptOffsetMinutes, [45])
        XCTAssertEqual(fetched[0].maxPromptsPerDay, 4)
        XCTAssertEqual(fetched[0].quietHoursStartMinutes, 22 * 60)
        XCTAssertEqual(fetched[0].quietHoursEndMinutes, 7 * 60)
        XCTAssertEqual(fetched[0].language, .system)
        XCTAssertFalse(fetched[0].hasAcceptedDisclaimer)
        XCTAssertTrue(fetched[0].remindersEnabled)
    }

    func testForbiddenPhraseScannerCatchesViolations() {
        XCTAssertNotNil(AppCopy.firstForbiddenPhrase(in: "Jeda mendeteksi OFF pada pukul 14:00"))
        XCTAssertNotNil(AppCopy.firstForbiddenPhrase(in: "Sebaiknya majukan dosis berikutnya"))
        XCTAssertNotNil(AppCopy.firstForbiddenPhrase(in: "Anda perlu tingkatkan dosis"))
        XCTAssertNil(AppCopy.firstForbiddenPhrase(in: "Berdasarkan 9 catatan Anda"))
    }

    func testAppCopyContainsNoForbiddenPhrases() {
        let allCopy = [
            AppCopy.Disclaimer.title,
            AppCopy.Disclaimer.body,
            AppCopy.Disclaimer.acceptButton,
            AppCopy.Tabs.today,
            AppCopy.Tabs.timeline,
            AppCopy.Tabs.brief,
            AppCopy.Tabs.settings,
            AppCopy.State.on,
            AppCopy.State.off,
            AppCopy.State.dyskinesia,
            AppCopy.State.sectionTitle,
            AppCopy.State.recordedToast,
            AppCopy.State.undoButton,
            AppCopy.State.todayHeader,
            AppCopy.State.emptyToday,
            AppCopy.Notifications.checkInTitle,
            AppCopy.Notifications.checkInBody,
            AppCopy.Timeline.previousDay,
            AppCopy.Timeline.nextDay,
            AppCopy.Timeline.emptyDayTitle,
            AppCopy.Timeline.emptyDayBody,
            AppCopy.Timeline.doseLegend,
            AppCopy.Timeline.statsHeader,
            AppCopy.Timeline.statsFootnote,
            AppCopy.Timeline.bucketMorning,
            AppCopy.Timeline.bucketMidday,
            AppCopy.Timeline.bucketAfternoon,
            AppCopy.Timeline.bucketEvening,
            AppCopy.Brief.title,
            AppCopy.Brief.dateRangeSection,
            AppCopy.Brief.startDate,
            AppCopy.Brief.endDate,
            AppCopy.Brief.trackedMedsHeader,
            AppCopy.Brief.noTrackedMeds,
            AppCopy.Brief.summaryCounts,
            AppCopy.Brief.sharePDFButton,
            AppCopy.Brief.previewHeader,
            AppCopy.DataManagement.sectionTitle,
            AppCopy.DataManagement.exportCSV,
            AppCopy.DataManagement.deleteAllButton,
            AppCopy.DataManagement.deleteStep1Title,
            AppCopy.DataManagement.deleteStep1Body,
            AppCopy.DataManagement.deleteStep1Continue,
            AppCopy.DataManagement.deleteStep2Title,
            AppCopy.DataManagement.deleteStep2Body,
            AppCopy.DataManagement.deleteStep2Confirm,
            AppCopy.Settings.remindersSection,
            AppCopy.Settings.remindersEnabled,
            AppCopy.Settings.maxPromptsPerDay,
            AppCopy.Settings.promptOffset,
            AppCopy.Settings.quietHoursStart,
            AppCopy.Settings.quietHoursEnd,
            AppCopy.Settings.medicationsSection,
            AppCopy.Settings.noMedicationsYet,
            AppCopy.Settings.languageSection,
            AppCopy.Settings.languagePicker,
            AppCopy.Settings.languageSystem,
            AppCopy.Settings.languageIndonesian,
            AppCopy.Settings.languageEnglish,
            AppCopy.Settings.aboutSection,
            AppCopy.Settings.privacyNote,
            AppCopy.Dose.tookMedicationButton,
            AppCopy.Dose.todayHeader,
            AppCopy.Dose.emptyToday,
            AppCopy.Dose.sourceHealth,
            AppCopy.Dose.sourceManual,
            AppCopy.Dose.statusSkipped,
            AppCopy.Dose.unknownMedication,
            AppCopy.Dose.sheetTitleAdd,
            AppCopy.Dose.sheetTitleEdit,
            AppCopy.Dose.medicationPicker,
            AppCopy.Dose.newMedicationName,
            AppCopy.Dose.addNewMedicationToggle,
            AppCopy.Dose.takenAtPicker,
            AppCopy.Dose.saveButton,
            AppCopy.Dose.cancelButton,
            AppCopy.Health.promptTitle,
            AppCopy.Health.promptBody,
            AppCopy.Health.connectButton,
            AppCopy.Health.skipButton,
            AppCopy.Health.manualFallbackNote,
            AppCopy.Health.manageInSettings,
            AppCopy.insufficientData,
            AppCopy.comingSoonPlaceholder
        ]

        for text in allCopy {
            XCTAssertNil(AppCopy.firstForbiddenPhrase(in: text), "Forbidden phrase in: \(text)")
        }
    }

    func testHealthMedicationAndDoseDedup() throws {
        let container = try makeInMemoryContainer()
        let context = container.mainContext

        let medSnapshot = HealthMedicationSnapshot(id: "hk-med-1", displayName: "Madopar", isArchived: false)
        try DoseStore.upsertHealthMedications([medSnapshot], in: context)
        try DoseStore.upsertHealthMedications([medSnapshot], in: context)

        let meds = try context.fetch(FetchDescriptor<Medication>())
        XCTAssertEqual(meds.count, 1)

        let doseUUID = UUID()
        let doseSnapshot = HealthDoseSnapshot(
            healthUUID: doseUUID,
            medicationId: "hk-med-1",
            takenAt: Date(timeIntervalSince1970: 1_700_000_000),
            scheduledAt: nil,
            status: .taken
        )

        let firstInserted = try DoseStore.upsertHealthDoses([doseSnapshot], in: context)
        let secondInserted = try DoseStore.upsertHealthDoses([doseSnapshot], in: context)

        XCTAssertEqual(firstInserted, 1)
        XCTAssertEqual(secondInserted, 0)
        XCTAssertEqual(try context.fetch(FetchDescriptor<DoseEvent>()).count, 1)
    }

    func testManualDoseRecordUpdateAndDelete() throws {
        let container = try makeInMemoryContainer()
        let context = container.mainContext

        let med = try DoseStore.addManualMedication(displayName: "Levodopa 100mg", in: context)
        let initialTime = Date(timeIntervalSince1970: 1_700_000_000)
        let dose = try DoseStore.recordManualDose(medication: med, takenAt: initialTime, in: context)

        XCTAssertEqual(dose.source, .manual)
        XCTAssertEqual(dose.status, .taken)

        let updatedTime = initialTime.addingTimeInterval(600)
        try DoseStore.updateManualDose(dose, medicationId: med.id, takenAt: updatedTime, in: context)
        XCTAssertEqual(dose.takenAt, updatedTime)

        try DoseStore.deleteDose(dose, in: context)
        XCTAssertEqual(try context.fetch(FetchDescriptor<DoseEvent>()).count, 0)
    }

    func testStateLabelNearestDoseWithinEightHoursAndIgnoresSkipped() throws {
        let container = try makeInMemoryContainer()
        let context = container.mainContext

        let med = try DoseStore.addManualMedication(displayName: "Levodopa", in: context)
        let base = Date(timeIntervalSince1970: 1_700_000_000)

        let oldDose = DoseEvent(medicationId: med.id, takenAt: base.addingTimeInterval(-9 * 3600), source: .manual, status: .taken)
        let takenDose = DoseEvent(medicationId: med.id, takenAt: base.addingTimeInterval(-50 * 60), source: .manual, status: .taken)
        let skippedDose = DoseEvent(medicationId: med.id, takenAt: base.addingTimeInterval(-10 * 60), source: .manual, status: .skipped)
        context.insert(oldDose)
        context.insert(takenDose)
        context.insert(skippedDose)
        try context.save()

        let label = try StateLabelStore.recordLabel(state: .off, origin: .quick, at: base, in: context)
        XCTAssertEqual(label.doseEventId, takenDose.id)
        XCTAssertEqual(label.minutesSinceDose, 50)

        let farLabel = try StateLabelStore.recordLabel(
            state: .on,
            origin: .quick,
            at: base.addingTimeInterval(9 * 3600),
            in: context
        )
        XCTAssertNil(farLabel.doseEventId)
        XCTAssertNil(farLabel.minutesSinceDose)
    }

    func testNotificationPlannerRespectsQuietHoursDailyLimitPastAndToggle() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!

        func makeDate(hour: Int, minute: Int) -> Date {
            calendar.date(from: DateComponents(year: 2026, month: 11, day: 30, hour: hour, minute: minute))!
        }

        let now = makeDate(hour: 7, minute: 0)
        let doses = [
            DoseEvent(medicationId: "m1", takenAt: makeDate(hour: 6, minute: 0), source: .manual, status: .taken),   // +45m = 06:45 (past)
            DoseEvent(medicationId: "m1", takenAt: makeDate(hour: 8, minute: 0), source: .manual, status: .taken),   // +45m = 08:45 (ok #1)
            DoseEvent(medicationId: "m1", takenAt: makeDate(hour: 12, minute: 0), source: .manual, status: .taken),  // +45m = 12:45 (ok #2)
            DoseEvent(medicationId: "m1", takenAt: makeDate(hour: 16, minute: 0), source: .manual, status: .taken),  // +45m = 16:45 (over cap=2)
            DoseEvent(medicationId: "m1", takenAt: makeDate(hour: 21, minute: 30), source: .manual, status: .taken)  // +45m = 22:15 (quiet)
        ]

        let settings = AppSettings(
            remindersEnabled: true,
            promptOffsetMinutes: [45],
            maxPromptsPerDay: 2,
            quietHoursStartMinutes: 22 * 60,
            quietHoursEndMinutes: 7 * 60
        )

        let planned = NotificationPlanner.plannedNotifications(for: doses, settings: settings, now: now, calendar: calendar)
        XCTAssertEqual(planned.count, 2)
        XCTAssertEqual(planned[0].doseId, doses[1].id)
        XCTAssertEqual(planned[1].doseId, doses[2].id)

        settings.remindersEnabled = false
        XCTAssertTrue(NotificationPlanner.plannedNotifications(for: doses, settings: settings, now: now, calendar: calendar).isEmpty)
    }

    func testDoseStatisticsEdgeCasesAndMinimumThreshold() {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!

        func makeDate(day: Int, hour: Int, minute: Int = 0) -> Date {
            calendar.date(from: DateComponents(year: 2026, month: 11, day: day, hour: hour, minute: minute))!
        }

        // 1. Empty window, single label, reversed order
        let d1 = DoseEvent(medicationId: "m1", takenAt: makeDate(day: 1, hour: 7), source: .manual, status: .taken)
        let d2 = DoseEvent(medicationId: "m1", takenAt: makeDate(day: 2, hour: 7), source: .manual, status: .taken)
        let d3 = DoseEvent(medicationId: "m1", takenAt: makeDate(day: 3, hour: 7), source: .manual, status: .taken)
        let labelsInvalid = [
            // d1: empty
            // d2: single off label only
            StateLabel(createdAt: makeDate(day: 2, hour: 9), state: .off, origin: .quick),
            // d3: reversed order (off then on)
            StateLabel(createdAt: makeDate(day: 3, hour: 8), state: .off, origin: .quick),
            StateLabel(createdAt: makeDate(day: 3, hour: 9), state: .on, origin: .quick)
        ]

        let invalidSummary = DoseStatistics.summarize(doses: [d1, d2, d3], labels: labelsInvalid, calendar: calendar)
        let morningInvalid = invalidSummary.first { $0.bucket == .morning }!
        XCTAssertEqual(morningInvalid.windowCount, 0)
        XCTAssertNil(morningInvalid.medianOnsetMinutes)

        // 2. Two close doses of same medication: dClose1 (07:00) truncated by dClose2 (08:30)
        let dClose1 = DoseEvent(medicationId: "m1", takenAt: makeDate(day: 4, hour: 7), source: .manual, status: .taken)
        let dClose2 = DoseEvent(medicationId: "m1", takenAt: makeDate(day: 4, hour: 8, minute: 30), source: .manual, status: .taken)
        let closeLabels = [
            StateLabel(createdAt: makeDate(day: 4, hour: 7, minute: 30), state: .on, origin: .quick),
            // 09:00 is after dClose2, so it belongs to dClose2 (which has no .on yet), NOT dClose1
            StateLabel(createdAt: makeDate(day: 4, hour: 9), state: .off, origin: .quick)
        ]
        let closeSummary = DoseStatistics.summarize(doses: [dClose1, dClose2], labels: closeLabels, calendar: calendar)
        XCTAssertEqual(closeSummary.first { $0.bucket == .morning }?.windowCount, 0)

        // 3. Exact n = 2 (nil median) vs n = 3 (median computed)
        let w1 = DoseEvent(medicationId: "m1", takenAt: makeDate(day: 5, hour: 7), source: .manual, status: .taken)
        let w2 = DoseEvent(medicationId: "m1", takenAt: makeDate(day: 6, hour: 7), source: .manual, status: .taken)
        let w3 = DoseEvent(medicationId: "m1", takenAt: makeDate(day: 7, hour: 7), source: .manual, status: .taken)
        let validLabels = [
            StateLabel(createdAt: makeDate(day: 5, hour: 7, minute: 20), state: .on, origin: .quick),
            StateLabel(createdAt: makeDate(day: 5, hour: 8, minute: 40), state: .off, origin: .quick), // 100 min
            StateLabel(createdAt: makeDate(day: 6, hour: 7, minute: 20), state: .on, origin: .quick),
            StateLabel(createdAt: makeDate(day: 6, hour: 9, minute: 0), state: .off, origin: .quick),  // 120 min
            StateLabel(createdAt: makeDate(day: 7, hour: 7, minute: 20), state: .on, origin: .quick),
            StateLabel(createdAt: makeDate(day: 7, hour: 9, minute: 30), state: .off, origin: .quick)  // 150 min
        ]

        let twoSummary = DoseStatistics.summarize(doses: [w1, w2], labels: validLabels, calendar: calendar)
        let morningTwo = twoSummary.first { $0.bucket == .morning }!
        XCTAssertEqual(morningTwo.windowCount, 2)
        XCTAssertNil(morningTwo.medianOnsetMinutes)

        let threeSummary = DoseStatistics.summarize(doses: [w1, w2, w3], labels: validLabels, calendar: calendar)
        let morningThree = threeSummary.first { $0.bucket == .morning }!
        XCTAssertEqual(morningThree.windowCount, 3)
        XCTAssertEqual(morningThree.medianOnsetMinutes, 120)
    }

    func testBriefPDFIsSinglePageAndContainsNoForbiddenPhrases() throws {
        let now = Date()
        let med = Medication(id: "m1", displayName: "Levodopa", source: .manual)
        let dose = DoseEvent(medicationId: med.id, takenAt: now.addingTimeInterval(-3600), source: .manual, status: .taken)
        let label = StateLabel(createdAt: now.addingTimeInterval(-1800), state: .on, origin: .quick)

        let data = BriefPDFGenerator.generatePDFData(
            for: BriefPDFGenerator.Input(
                startDate: now.addingTimeInterval(-86400),
                endDate: now,
                medications: [med],
                doses: [dose],
                labels: [label]
            )
        )

        let pdf = try XCTUnwrap(PDFDocument(data: data))
        XCTAssertEqual(pdf.pageCount, 1)
        let text = try XCTUnwrap(pdf.page(at: 0)?.string)
        XCTAssertTrue(text.contains("Levodopa"))
        XCTAssertNil(AppCopy.firstForbiddenPhrase(in: text))
    }

    func testCSVExportAndDeleteAllData() async throws {
        let container = try makeInMemoryContainer()
        let context = container.mainContext

        let settings = AppSettings(hasAcceptedDisclaimer: true)
        context.insert(settings)
        let med = try DoseStore.addManualMedication(displayName: "Sinemet, 100mg", in: context)
        let dose = try DoseStore.recordManualDose(medication: med, takenAt: Date(timeIntervalSince1970: 1_700_000_000), in: context)
        let label = try StateLabelStore.recordLabel(state: .on, origin: .quick, at: Date(timeIntervalSince1970: 1_700_001_800), in: context)

        let csv = DataExportService.generateCSV(medications: [med], doses: [dose], labels: [label])
        XCTAssertTrue(csv.contains("\"Sinemet, 100mg\""))
        XCTAssertTrue(csv.contains("state_label"))

        try await DataExportService.deleteAllData(in: context, notificationManager: NotificationManager())
        XCTAssertEqual(try context.fetch(FetchDescriptor<Medication>()).count, 0)
        XCTAssertEqual(try context.fetch(FetchDescriptor<DoseEvent>()).count, 0)
        XCTAssertEqual(try context.fetch(FetchDescriptor<StateLabel>()).count, 0)
        let fetchedSettings = try context.fetch(FetchDescriptor<AppSettings>())
        XCTAssertEqual(fetchedSettings.first?.hasAcceptedDisclaimer, false)
    }
}
