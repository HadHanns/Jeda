import SwiftUI
import SwiftData

struct ManualDoseSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let medications: [Medication]
    let existingDose: DoseEvent?

    @State private var selectedMedicationId: String = ""
    @State private var useNewMedication = false
    @State private var newMedicationName = ""
    @State private var takenAt: Date = .now

    init(medications: [Medication], existingDose: DoseEvent? = nil) {
        self.medications = medications
        self.existingDose = existingDose
    }

    var body: some View {
        NavigationStack {
            Form {
                if !medications.isEmpty {
                    Toggle(AppCopy.Dose.addNewMedicationToggle, isOn: $useNewMedication)
                        .accessibilityIdentifier("doseSheet.newMedToggle")
                }

                if useNewMedication || medications.isEmpty {
                    TextField(AppCopy.Dose.newMedicationName, text: $newMedicationName)
                        .accessibilityIdentifier("doseSheet.newMedField")
                } else {
                    Picker(AppCopy.Dose.medicationPicker, selection: $selectedMedicationId) {
                        ForEach(medications, id: \.id) { med in
                            Text(med.displayName).tag(med.id)
                        }
                    }
                }

                DatePicker(
                    AppCopy.Dose.takenAtPicker,
                    selection: $takenAt,
                    displayedComponents: [.date, .hourAndMinute]
                )
            }
            .navigationTitle(existingDose == nil ? AppCopy.Dose.sheetTitleAdd : AppCopy.Dose.sheetTitleEdit)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(AppCopy.Dose.cancelButton) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(AppCopy.Dose.saveButton) {
                        saveDose()
                    }
                    .disabled(!canSave)
                    .accessibilityIdentifier("doseSheet.saveButton")
                }
            }
            .onAppear {
                if let existingDose {
                    selectedMedicationId = existingDose.medicationId
                    takenAt = existingDose.takenAt
                } else if let first = medications.first {
                    selectedMedicationId = first.id
                }
            }
        }
    }

    private var canSave: Bool {
        if useNewMedication || medications.isEmpty {
            return !newMedicationName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        return !selectedMedicationId.isEmpty
    }

    private func saveDose() {
        do {
            let medicationId: String
            if useNewMedication || medications.isEmpty {
                let med = try DoseStore.addManualMedication(displayName: newMedicationName, in: modelContext)
                medicationId = med.id
            } else {
                medicationId = selectedMedicationId
            }

            if let existingDose {
                try DoseStore.updateManualDose(existingDose, medicationId: medicationId, takenAt: takenAt, in: modelContext)
            } else if let med = try modelContext.fetch(FetchDescriptor<Medication>()).first(where: { $0.id == medicationId }) {
                try DoseStore.recordManualDose(medication: med, takenAt: takenAt, in: modelContext)
            }
            dismiss()
        } catch {
            dismiss()
        }
    }
}
