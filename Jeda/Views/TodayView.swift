import SwiftUI
import SwiftData
import UIKit

struct TodayView: View {
    @Environment(\.modelContext) private var modelContext
    @Bindable var settings: AppSettings
    let healthService: HealthKitMedicationService
    let notificationManager: NotificationManager

    @Query(sort: \Medication.displayName) private var medications: [Medication]
    @Query(sort: \DoseEvent.takenAt, order: .reverse) private var allDoses: [DoseEvent]
    @Query(sort: \StateLabel.createdAt, order: .reverse) private var allLabels: [StateLabel]

    @State private var showingAddDose = false
    @State private var editingDose: DoseEvent?
    @State private var lastRecordedLabel: StateLabel?
    @State private var undoTask: Task<Void, Never>?

    private var activeMedications: [Medication] {
        medications.filter { !$0.isArchived && $0.isTracked }
    }

    private var todayDoses: [DoseEvent] {
        let startOfDay = Calendar.current.startOfDay(for: .now)
        return allDoses.filter { $0.takenAt >= startOfDay }
    }

    private var todayLabels: [StateLabel] {
        let startOfDay = Calendar.current.startOfDay(for: .now)
        return allLabels.filter { $0.createdAt >= startOfDay }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                healthBannerSection
                quickLabelSection
                tookMedicationButton
                todayDosesSection
                todayLabelsSection
            }
            .padding(.horizontal, AppTheme.pagePadding)
            .padding(.vertical, 12)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(AppCopy.Tabs.today)
        .sheet(isPresented: $showingAddDose, onDismiss: rescheduleNotifications) {
            ManualDoseSheet(medications: activeMedications)
        }
        .sheet(item: $editingDose, onDismiss: rescheduleNotifications) { dose in
            ManualDoseSheet(medications: activeMedications, existingDose: dose)
        }
    }

    @ViewBuilder
    private var healthBannerSection: some View {
        if healthService.authorizationState == .unknown {
            VStack(alignment: .leading, spacing: 12) {
                Label(AppCopy.Health.promptTitle, systemImage: "heart.fill")
                    .font(.headline)
                Text(AppCopy.Health.promptBody)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 12) {
                    Button(AppCopy.Health.connectButton) {
                        Task {
                            await healthService.requestAuthorization()
                            await healthService.sync(into: modelContext)
                            await notificationManager.reschedule(using: modelContext, settings: settings)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityIdentifier("today.connectHealthButton")

                    Button(AppCopy.Health.skipButton) {
                        healthService.skipHealthAuthorization()
                    }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("today.skipHealthButton")
                }
            }
            .jedaCard()
        } else if healthService.authorizationState == .denied || healthService.authorizationState == .unavailable {
            Label(AppCopy.Health.manualFallbackNote, systemImage: "hand.tap")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .jedaCard()
        }
    }

    private var quickLabelSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(AppCopy.State.sectionTitle)
                .font(.headline)

            VStack(spacing: 10) {
                quickLabelButton(state: .on, identifier: "today.labelOnButton")
                quickLabelButton(state: .off, identifier: "today.labelOffButton")
                quickLabelButton(state: .dyskinesia, identifier: "today.labelDyskinesiaButton")
            }

            if lastRecordedLabel != nil {
                HStack {
                    Label(AppCopy.State.recordedToast, systemImage: "checkmark.circle")
                        .font(.subheadline.weight(.semibold))
                        .accessibilityIdentifier("today.recordedToast")
                    Spacer()
                    Button(AppCopy.State.undoButton) {
                        undoLastLabel()
                    }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("today.undoLabelButton")
                }
                .padding(.top, 4)
            }
        }
        .jedaCard()
    }

    private func quickLabelButton(state: MotorState, identifier: String) -> some View {
        let title = AppTheme.title(for: state)
        return Button {
            recordQuickLabel(state)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: AppTheme.icon(for: state))
                    .font(.title3)
                Text(title)
                    .font(.title3.weight(.semibold))
                Spacer()
                Image(systemName: "plus.circle")
                    .font(.body)
                    .opacity(0.85)
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 16)
            .frame(maxWidth: .infinity, minHeight: AppTheme.minTapHeight)
            .background(AppTheme.color(for: state), in: RoundedRectangle(cornerRadius: AppTheme.buttonCornerRadius))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityIdentifier(identifier)
    }

    private var tookMedicationButton: some View {
        Button {
            showingAddDose = true
        } label: {
            Label(AppCopy.Dose.tookMedicationButton, systemImage: "pills.fill")
                .font(.title3.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: AppTheme.minTapHeight)
        }
        .buttonStyle(.borderedProminent)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.buttonCornerRadius))
        .accessibilityIdentifier("today.tookMedicationButton")
    }

    private var todayDosesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(AppCopy.Dose.todayHeader)
                .font(.headline)

            if todayDoses.isEmpty {
                Text(AppCopy.Dose.emptyToday)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(todayDoses.enumerated()), id: \.element.id) { index, dose in
                        if index > 0 { Divider() }
                        doseRow(dose)
                    }
                }
            }
        }
        .jedaCard()
    }

    private var todayLabelsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(AppCopy.State.todayHeader)
                .font(.headline)

            if todayLabels.isEmpty {
                Text(AppCopy.State.emptyToday)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(todayLabels.enumerated()), id: \.element.id) { index, label in
                        if index > 0 { Divider() }
                        labelRow(label)
                    }
                }
            }
        }
        .jedaCard()
    }

    @ViewBuilder
    private func doseRow(_ dose: DoseEvent) -> some View {
        let medName = medications.first(where: { $0.id == dose.medicationId })?.displayName ?? AppCopy.Dose.unknownMedication
        let sourceLabel = dose.source == .health ? AppCopy.Dose.sourceHealth : AppCopy.Dose.sourceManual

        HStack(spacing: 12) {
            Button {
                if dose.source == .manual {
                    editingDose = dose
                }
            } label: {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(medName)
                            .font(.headline)
                            .foregroundStyle(.primary)
                        HStack(spacing: 6) {
                            Text(sourceLabel)
                            if dose.status == .skipped {
                                Text("· \(AppCopy.Dose.statusSkipped)")
                            }
                        }
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text(dose.takenAt, style: .time)
                        .font(.body.monospacedDigit())
                        .foregroundStyle(.primary)
                }
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if dose.source == .manual {
                Button(role: .destructive) {
                    try? DoseStore.deleteDose(dose, in: modelContext)
                    rescheduleNotifications()
                } label: {
                    Image(systemName: "trash")
                        .font(.subheadline)
                        .frame(width: 36, height: 36)
                }
                .buttonStyle(.plain)
                .foregroundStyle(.secondary)
                .accessibilityLabel(AppCopy.Dose.deleteButton)
            }
        }
    }

    private func labelRow(_ label: StateLabel) -> some View {
        HStack(spacing: 12) {
            Label(AppTheme.title(for: label.state), systemImage: AppTheme.icon(for: label.state))
                .font(.headline)
                .foregroundStyle(AppTheme.color(for: label.state))
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text(label.createdAt, style: .time)
                    .font(.body.monospacedDigit())
                if let minutes = label.minutesSinceDose {
                    Text("+\(minutes) min")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            Button(role: .destructive) {
                try? StateLabelStore.deleteLabel(label, in: modelContext)
            } label: {
                Image(systemName: "trash")
                    .font(.subheadline)
                    .frame(width: 36, height: 36)
            }
            .buttonStyle(.plain)
            .foregroundStyle(.secondary)
            .accessibilityLabel(AppCopy.Dose.deleteButton)
        }
        .frame(minHeight: 48)
    }

    private func recordQuickLabel(_ state: MotorState) {
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        do {
            let label = try StateLabelStore.recordLabel(state: state, origin: .quick, in: modelContext)
            lastRecordedLabel = label
            undoTask?.cancel()
            undoTask = Task {
                try? await Task.sleep(for: .seconds(5))
                if !Task.isCancelled {
                    lastRecordedLabel = nil
                }
            }
        } catch {
            lastRecordedLabel = nil
        }
    }

    private func undoLastLabel() {
        undoTask?.cancel()
        if let label = lastRecordedLabel {
            try? StateLabelStore.deleteLabel(label, in: modelContext)
        }
        lastRecordedLabel = nil
    }

    private func rescheduleNotifications() {
        Task {
            await notificationManager.reschedule(using: modelContext, settings: settings)
        }
    }
}
