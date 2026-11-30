import SwiftData
import SwiftUI

struct BriefView: View {
    @Query(sort: \Medication.displayName) private var medications: [Medication]
    @Query(sort: \DoseEvent.takenAt) private var doses: [DoseEvent]
    @Query(sort: \StateLabel.createdAt) private var labels: [StateLabel]

    @State private var startDate: Date = Calendar.current.date(byAdding: .day, value: -13, to: .now) ?? .now
    @State private var endDate: Date = .now

    private var trackedMedications: [Medication] {
        medications.filter { $0.isTracked && !$0.isArchived }
    }

    private var pdfInput: BriefPDFGenerator.Input {
        BriefPDFGenerator.Input(
            startDate: min(startDate, endDate),
            endDate: max(startDate, endDate),
            medications: medications,
            doses: doses,
            labels: labels
        )
    }

    private var summaries: [DoseBucketSummary] {
        let calendar = Calendar.current
        let rangeStart = calendar.startOfDay(for: pdfInput.startDate)
        let rangeEnd = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: pdfInput.endDate)) ?? pdfInput.endDate
        let filteredDoses = doses.filter { $0.takenAt >= rangeStart && $0.takenAt < rangeEnd && $0.status == .taken }
        let filteredLabels = labels.filter { $0.createdAt >= rangeStart && $0.createdAt < rangeEnd }
        return DoseStatistics.summarize(doses: filteredDoses, labels: filteredLabels, calendar: calendar)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                dateRangeCard
                previewCard
                shareButton
            }
            .padding(.horizontal, AppTheme.pagePadding)
            .padding(.vertical, 12)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(AppCopy.Tabs.brief)
    }

    private var dateRangeCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(AppCopy.Brief.dateRangeSection)
                .font(.headline)

            DatePicker(AppCopy.Brief.startDate, selection: $startDate, in: ...endDate, displayedComponents: .date)
            Divider()
            DatePicker(AppCopy.Brief.endDate, selection: $endDate, in: startDate...Date.now, displayedComponents: .date)
        }
        .jedaCard()
    }

    private var previewCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(AppCopy.Brief.previewHeader)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)

            Text(AppCopy.Brief.title)
                .font(.title3.bold())

            VStack(alignment: .leading, spacing: 4) {
                Text(AppCopy.Brief.trackedMedsHeader)
                    .font(.subheadline.weight(.semibold))
                Text(trackedMedications.isEmpty ? AppCopy.Brief.noTrackedMeds : trackedMedications.map(\.displayName).joined(separator: ", "))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            Divider()

            VStack(spacing: 0) {
                ForEach(Array(summaries.enumerated()), id: \.element.bucket) { index, summary in
                    if index > 0 { Divider() }
                    HStack {
                        Text(bucketTitle(summary.bucket))
                            .font(.subheadline)
                        Spacer()
                        if let median = summary.medianOnsetMinutes {
                            Text("\(median) min (n = \(summary.windowCount))")
                                .font(.subheadline.weight(.semibold).monospacedDigit())
                        } else {
                            Text(AppCopy.insufficientData)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(minHeight: 40)
                }
            }

            Divider()

            Text(AppCopy.Disclaimer.body)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .jedaCard()
    }

    @ViewBuilder
    private var shareButton: some View {
        if let url = try? BriefPDFGenerator.writeTemporaryPDF(for: pdfInput) {
            ShareLink(item: url) {
                Label(AppCopy.Brief.sharePDFButton, systemImage: "square.and.arrow.up")
                    .font(.title3.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: AppTheme.minTapHeight)
            }
            .buttonStyle(.borderedProminent)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.buttonCornerRadius))
            .accessibilityIdentifier("brief.sharePDFButton")
        }
    }

    private func bucketTitle(_ bucket: DoseBucket) -> String {
        switch bucket {
        case .morning: return AppCopy.Timeline.bucketMorning
        case .midday: return AppCopy.Timeline.bucketMidday
        case .afternoon: return AppCopy.Timeline.bucketAfternoon
        case .evening: return AppCopy.Timeline.bucketEvening
        }
    }
}
