import SwiftUI
import SwiftData

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var settings: AppSettings
    let healthService: HealthKitMedicationService
    let notificationManager: NotificationManager

    @Query(sort: \Medication.displayName) private var medications: [Medication]
    @Query(sort: \DoseEvent.takenAt) private var doses: [DoseEvent]
    @Query(sort: \StateLabel.createdAt) private var labels: [StateLabel]

    @State private var showDeleteStep1 = false
    @State private var showDeleteStep2 = false

    private let offsetOptions = [15, 30, 45, 60, 90]

    var body: some View {
        Form {
            Section(AppCopy.Settings.remindersSection) {
                Toggle(AppCopy.Settings.remindersEnabled, isOn: $settings.remindersEnabled)
                    .accessibilityIdentifier("settings.remindersToggle")

                if settings.remindersEnabled {
                    Stepper(value: $settings.maxPromptsPerDay, in: 1...12) {
                        HStack {
                            Text(AppCopy.Settings.maxPromptsPerDay)
                            Spacer()
                            Text("\(settings.maxPromptsPerDay)")
                                .foregroundStyle(.secondary)
                        }
                    }

                    Picker(AppCopy.Settings.promptOffset, selection: primaryOffsetBinding) {
                        ForEach(offsetOptions, id: \.self) { minutes in
                            Text("\(minutes) min").tag(minutes)
                        }
                    }

                    DatePicker(
                        AppCopy.Settings.quietHoursStart,
                        selection: quietTimeBinding(for: \.quietHoursStartMinutes),
                        displayedComponents: .hourAndMinute
                    )

                    DatePicker(
                        AppCopy.Settings.quietHoursEnd,
                        selection: quietTimeBinding(for: \.quietHoursEndMinutes),
                        displayedComponents: .hourAndMinute
                    )
                }
            }

            Section(AppCopy.Settings.medicationsSection) {
                if medications.isEmpty {
                    Text(AppCopy.Settings.noMedicationsYet)
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(medications.filter { !$0.isArchived }, id: \.id) { med in
                        Toggle(med.displayName, isOn: Binding(
                            get: { med.isTracked },
                            set: { med.isTracked = $0 }
                        ))
                    }
                }

                if healthService.authorizationState != .unavailable {
                    Button(AppCopy.Health.manageInSettings) {
                        Task {
                            await healthService.requestAuthorization()
                            await healthService.sync(into: modelContext)
                        }
                    }
                }
            }

            Section(AppCopy.Settings.languageSection) {
                Picker(AppCopy.Settings.languagePicker, selection: languageBinding) {
                    Text(AppCopy.Settings.languageSystem).tag(AppLanguage.system)
                    Text(AppCopy.Settings.languageIndonesian).tag(AppLanguage.id)
                    Text(AppCopy.Settings.languageEnglish).tag(AppLanguage.en)
                }
                .accessibilityIdentifier("settings.languagePicker")
            }

            Section(AppCopy.Settings.aboutSection) {
                Text(AppCopy.Disclaimer.body)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(AppCopy.Settings.privacyNote)
                    .font(.subheadline)
            }

            Section(AppCopy.DataManagement.sectionTitle) {
                if let csvURL = try? DataExportService.writeTemporaryCSV(
                    medications: medications,
                    doses: doses,
                    labels: labels
                ) {
                    ShareLink(item: csvURL) {
                        Label(AppCopy.DataManagement.exportCSV, systemImage: "tablecells")
                    }
                    .accessibilityIdentifier("settings.exportCSVButton")
                }

                Button(AppCopy.DataManagement.deleteAllButton, role: .destructive) {
                    showDeleteStep1 = true
                }
                .accessibilityIdentifier("settings.deleteAllButton")
            }
        }
        .navigationTitle(AppCopy.Tabs.settings)
        .alert(AppCopy.DataManagement.deleteStep1Title, isPresented: $showDeleteStep1) {
            Button(AppCopy.Dose.cancelButton, role: .cancel) {}
            Button(AppCopy.DataManagement.deleteStep1Continue, role: .destructive) {
                showDeleteStep2 = true
            }
        } message: {
            Text(AppCopy.DataManagement.deleteStep1Body)
        }
        .alert(AppCopy.DataManagement.deleteStep2Title, isPresented: $showDeleteStep2) {
            Button(AppCopy.Dose.cancelButton, role: .cancel) {}
            Button(AppCopy.DataManagement.deleteStep2Confirm, role: .destructive) {
                Task {
                    try? await DataExportService.deleteAllData(
                        in: modelContext,
                        notificationManager: notificationManager
                    )
                }
            }
        } message: {
            Text(AppCopy.DataManagement.deleteStep2Body)
        }
        .onChange(of: settings.remindersEnabled) { _, _ in reschedule() }
        .onChange(of: settings.maxPromptsPerDay) { _, _ in reschedule() }
        .onChange(of: settings.promptOffsetMinutes) { _, _ in reschedule() }
        .onChange(of: settings.quietHoursStartMinutes) { _, _ in reschedule() }
        .onChange(of: settings.quietHoursEndMinutes) { _, _ in reschedule() }
    }

    private func reschedule() {
        Task {
            await notificationManager.reschedule(using: modelContext, settings: settings)
        }
    }

    private var primaryOffsetBinding: Binding<Int> {
        Binding(
            get: { settings.promptOffsetMinutes.first ?? 45 },
            set: { settings.promptOffsetMinutes = [$0] }
        )
    }

    private var languageBinding: Binding<AppLanguage> {
        Binding(
            get: { settings.language },
            set: { settings.language = $0 }
        )
    }

    private func quietTimeBinding(for keyPath: ReferenceWritableKeyPath<AppSettings, Int>) -> Binding<Date> {
        Binding(
            get: {
                let totalMinutes = settings[keyPath: keyPath]
                var components = Calendar.current.dateComponents([.year, .month, .day], from: .now)
                components.hour = totalMinutes / 60
                components.minute = totalMinutes % 60
                return Calendar.current.date(from: components) ?? .now
            },
            set: { newDate in
                let components = Calendar.current.dateComponents([.hour, .minute], from: newDate)
                let minutes = (components.hour ?? 0) * 60 + (components.minute ?? 0)
                settings[keyPath: keyPath] = minutes
            }
        )
    }
}
