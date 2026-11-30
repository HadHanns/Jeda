import Foundation

/// Centralized user-facing copy keys and medical-claim guardrails (PRD Section 9).
enum AppCopy {
    enum Disclaimer {
        static let title = String(localized: "disclaimer.title", defaultValue: "Personal Medication Log")
        static let body = String(
            localized: "disclaimer.body",
            defaultValue: "Jeda is a personal log to help you talk with your doctor. Jeda does not diagnose and does not suggest medication changes. Do not change your medication time or dose without talking to your doctor."
        )
        static let acceptButton = String(localized: "disclaimer.accept", defaultValue: "I understand")
    }

    enum Tabs {
        static let today = String(localized: "tab.today", defaultValue: "Today")
        static let timeline = String(localized: "tab.timeline", defaultValue: "Timeline")
        static let brief = String(localized: "tab.brief", defaultValue: "Brief")
        static let settings = String(localized: "tab.settings", defaultValue: "Settings")
    }

    enum State {
        static let on = String(localized: "state.on", defaultValue: "Smooth")
        static let off = String(localized: "state.off", defaultValue: "Stiff / Slow")
        static let dyskinesia = String(localized: "state.dyskinesia", defaultValue: "Extra Movement")
        static let sectionTitle = String(localized: "state.section_title", defaultValue: "How are you feeling right now?")
        static let recordedToast = String(localized: "state.recorded", defaultValue: "Recorded")
        static let undoButton = String(localized: "state.undo", defaultValue: "Undo")
        static let todayHeader = String(localized: "state.today_header", defaultValue: "Today's Check-ins")
        static let emptyToday = String(localized: "state.empty_today", defaultValue: "No check-ins recorded today yet.")
    }

    enum Notifications {
        static let checkInTitle = String(localized: "notification.checkin.title", defaultValue: "How are you feeling now?")
        static let checkInBody = String(localized: "notification.checkin.body", defaultValue: "Tap and hold to log your state without opening Jeda.")
    }

    enum Timeline {
        static let previousDay = String(localized: "timeline.prev_day", defaultValue: "Previous day")
        static let nextDay = String(localized: "timeline.next_day", defaultValue: "Next day")
        static let emptyDayTitle = String(localized: "timeline.empty_title", defaultValue: "No records for this day")
        static let emptyDayBody = String(localized: "timeline.empty_body", defaultValue: "Doses and check-ins recorded on this day will appear here.")
        static let doseLegend = String(localized: "timeline.legend.dose", defaultValue: "Dose")
        static let statsHeader = String(localized: "timeline.stats.header", defaultValue: "Typical Stiff/Slow Onset")
        static let statsFootnote = String(localized: "timeline.stats.footnote", defaultValue: "Median minutes from dose to first stiff/slow check-in after feeling smooth. Requires at least 3 windows.")
        static let bucketMorning = String(localized: "timeline.bucket.morning", defaultValue: "Morning (05:00–10:00)")
        static let bucketMidday = String(localized: "timeline.bucket.midday", defaultValue: "Midday (10:00–15:00)")
        static let bucketAfternoon = String(localized: "timeline.bucket.afternoon", defaultValue: "Afternoon (15:00–19:00)")
        static let bucketEvening = String(localized: "timeline.bucket.evening", defaultValue: "Evening (19:00–05:00)")
    }

    enum Brief {
        static let title = String(localized: "brief.title", defaultValue: "Jeda — Personal Log Summary")
        static let dateRangeSection = String(localized: "brief.date_range", defaultValue: "Date Range")
        static let startDate = String(localized: "brief.start_date", defaultValue: "From")
        static let endDate = String(localized: "brief.end_date", defaultValue: "To")
        static let trackedMedsHeader = String(localized: "brief.tracked_meds", defaultValue: "Tracked Medications")
        static let noTrackedMeds = String(localized: "brief.no_tracked_meds", defaultValue: "No tracked medications.")
        static let summaryCounts = String(localized: "brief.summary_counts", defaultValue: "Records in Range")
        static let sharePDFButton = String(localized: "brief.share_pdf", defaultValue: "Share PDF Brief")
        static let previewHeader = String(localized: "brief.preview_header", defaultValue: "Brief Preview")
    }

    enum DataManagement {
        static let sectionTitle = String(localized: "settings.data.section", defaultValue: "Data")
        static let exportCSV = String(localized: "settings.data.export_csv", defaultValue: "Export CSV")
        static let deleteAllButton = String(localized: "settings.data.delete_all", defaultValue: "Delete All Data")
        static let deleteStep1Title = String(localized: "settings.data.delete_step1_title", defaultValue: "Delete all records?")
        static let deleteStep1Body = String(localized: "settings.data.delete_step1_body", defaultValue: "This will remove all medications, doses, check-ins, and scheduled reminders on this iPhone.")
        static let deleteStep1Continue = String(localized: "settings.data.delete_step1_continue", defaultValue: "Continue")
        static let deleteStep2Title = String(localized: "settings.data.delete_step2_title", defaultValue: "Confirm deletion")
        static let deleteStep2Body = String(localized: "settings.data.delete_step2_body", defaultValue: "This action cannot be undone.")
        static let deleteStep2Confirm = String(localized: "settings.data.delete_step2_confirm", defaultValue: "Delete Everything")
    }

    enum Dose {
        static let tookMedicationButton = String(localized: "dose.took_button", defaultValue: "I took my medication")
        static let todayHeader = String(localized: "dose.today_header", defaultValue: "Today's Doses")
        static let emptyToday = String(localized: "dose.empty_today", defaultValue: "No doses recorded today yet.")
        static let sourceHealth = String(localized: "dose.source.health", defaultValue: "Apple Health")
        static let sourceManual = String(localized: "dose.source.manual", defaultValue: "Manual")
        static let statusSkipped = String(localized: "dose.status.skipped", defaultValue: "Skipped")
        static let unknownMedication = String(localized: "dose.unknown_med", defaultValue: "Medication")
        static let sheetTitleAdd = String(localized: "dose.sheet.title_add", defaultValue: "Record Dose")
        static let sheetTitleEdit = String(localized: "dose.sheet.title_edit", defaultValue: "Edit Dose")
        static let medicationPicker = String(localized: "dose.sheet.medication", defaultValue: "Medication")
        static let newMedicationName = String(localized: "dose.sheet.new_med_name", defaultValue: "New medication name")
        static let addNewMedicationToggle = String(localized: "dose.sheet.add_new_med", defaultValue: "Add a new medication")
        static let takenAtPicker = String(localized: "dose.sheet.taken_at", defaultValue: "Time taken")
        static let saveButton = String(localized: "common.save", defaultValue: "Save")
        static let cancelButton = String(localized: "common.cancel", defaultValue: "Cancel")
        static let deleteButton = String(localized: "common.delete", defaultValue: "Delete")
    }

    enum Health {
        static let promptTitle = String(localized: "health.prompt.title", defaultValue: "Connect Apple Health")
        static let promptBody = String(
            localized: "health.prompt.body",
            defaultValue: "Read your medication schedule and logged doses automatically, or skip and log doses manually."
        )
        static let connectButton = String(localized: "health.prompt.connect", defaultValue: "Connect Apple Health")
        static let skipButton = String(localized: "health.prompt.skip", defaultValue: "Skip for now")
        static let manualFallbackNote = String(
            localized: "health.manual_fallback",
            defaultValue: "Apple Health access is off. You can still log doses manually with the button below."
        )
        static let manageInSettings = String(localized: "health.manage_medications", defaultValue: "Choose Apple Health Medications")
    }

    enum Settings {
        static let remindersSection = String(localized: "settings.reminders.section", defaultValue: "Reminders")
        static let remindersEnabled = String(localized: "settings.reminders.enabled", defaultValue: "Check-in reminders")
        static let maxPromptsPerDay = String(localized: "settings.reminders.max_per_day", defaultValue: "Daily limit")
        static let promptOffset = String(localized: "settings.reminders.offset_minutes", defaultValue: "Remind after dose")
        static let quietHoursStart = String(localized: "settings.reminders.quiet_start", defaultValue: "Quiet hours start")
        static let quietHoursEnd = String(localized: "settings.reminders.quiet_end", defaultValue: "Quiet hours end")
        static let medicationsSection = String(localized: "settings.medications.section", defaultValue: "Medications")
        static let noMedicationsYet = String(localized: "settings.medications.empty", defaultValue: "No medications yet.")
        static let languageSection = String(localized: "settings.language.section", defaultValue: "Language")
        static let languagePicker = String(localized: "settings.language.picker", defaultValue: "App language")
        static let languageSystem = String(localized: "settings.language.system", defaultValue: "System")
        static let languageIndonesian = String(localized: "settings.language.id", defaultValue: "Indonesian")
        static let languageEnglish = String(localized: "settings.language.en", defaultValue: "English")
        static let aboutSection = String(localized: "settings.about.section", defaultValue: "About & Disclaimer")
        static let privacyNote = String(localized: "settings.about.privacy", defaultValue: "All records stay on this iPhone.")
    }

    static let insufficientData = String(localized: "stats.insufficient_data", defaultValue: "Not enough data yet")
    static let comingSoonPlaceholder = String(localized: "common.coming_soon", defaultValue: "Available in next milestone")

    /// Phrases prohibited in any UI, PDF, or notification copy (PRD Section 9).
    static let forbiddenPhrases: [String] = [
        "jeda mendeteksi",
        "jeda detects",
        "mendeteksi off",
        "detects off",
        "sebaiknya majukan dosis",
        "tingkatkan dosis",
        "kurangi dosis",
        "ubah dosis",
        "increase dose",
        "decrease dose",
        "change your dose",
        "diagnosa",
        "diagnosis akurat",
        "medical accuracy",
        "akurasi medis"
    ]

    /// Returns the first forbidden phrase found in `text` (case-insensitive), or `nil`.
    static func firstForbiddenPhrase(in text: String) -> String? {
        let normalized = text.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
        return forbiddenPhrases.first { phrase in
            normalized.contains(phrase.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current))
        }
    }
}
