import Foundation

enum DoseBucket: String, CaseIterable, Sendable {
    case morning
    case midday
    case afternoon
    case evening

    /// Hour ranges (24h): morning 05–10, midday 10–15, afternoon 15–19, evening 19–05 (PRD Section 14.3).
    static func bucket(for date: Date, calendar: Calendar = .current) -> DoseBucket {
        let hour = calendar.component(.hour, from: date)
        switch hour {
        case 5..<10:
            return .morning
        case 10..<15:
            return .midday
        case 15..<19:
            return .afternoon
        default:
            return .evening
        }
    }
}

struct DoseBucketSummary: Equatable, Sendable {
    let bucket: DoseBucket
    let windowCount: Int
    /// Non-nil only when `windowCount >= DoseStatistics.minimumSampleCount` (3).
    let medianOnsetMinutes: Int?
}

enum DoseStatistics {
    static let maxWindowDurationSeconds: TimeInterval = 6 * 3600
    static let minimumSampleCount = 3

    /// Computes wearing-off onset minutes for each qualifying dose window, grouped by `DoseBucket`.
    static func summarize(
        doses: [DoseEvent],
        labels: [StateLabel],
        calendar: Calendar = .current
    ) -> [DoseBucketSummary] {
        let takenDoses = doses
            .filter { $0.status == .taken }
            .sorted { $0.takenAt < $1.takenAt }

        let sortedLabels = labels.sorted { $0.createdAt < $1.createdAt }
        var onsetMinutesByBucket: [DoseBucket: [Int]] = [:]

        for index in takenDoses.indices {
            let dose = takenDoses[index]
            let maxEnd = dose.takenAt.addingTimeInterval(maxWindowDurationSeconds)

            // Window ends at the next taken dose of the same medication, capped at 6 hours.
            let nextSameMedDose = takenDoses[(index + 1)...].first { $0.medicationId == dose.medicationId }
            let windowEnd = min(maxEnd, nextSameMedDose?.takenAt ?? maxEnd)

            let windowLabels = sortedLabels.filter {
                $0.createdAt >= dose.takenAt && $0.createdAt < windowEnd
            }

            if let onsetMinutes = firstOffAfterOnMinutes(doseTakenAt: dose.takenAt, windowLabels: windowLabels) {
                let bucket = DoseBucket.bucket(for: dose.takenAt, calendar: calendar)
                onsetMinutesByBucket[bucket, default: []].append(onsetMinutes)
            }
        }

        return DoseBucket.allCases.map { bucket in
            let values = (onsetMinutesByBucket[bucket] ?? []).sorted()
            let count = values.count
            let medianValue: Int? = count >= minimumSampleCount ? median(ofSorted: values) : nil
            return DoseBucketSummary(
                bucket: bucket,
                windowCount: count,
                medianOnsetMinutes: medianValue
            )
        }
    }

    private static func firstOffAfterOnMinutes(
        doseTakenAt: Date,
        windowLabels: [StateLabel]
    ) -> Int? {
        var sawOn = false
        for label in windowLabels {
            switch label.state {
            case .on:
                sawOn = true
            case .off where sawOn:
                return Int(label.createdAt.timeIntervalSince(doseTakenAt) / 60)
            case .off, .dyskinesia:
                continue
            }
        }
        return nil
    }

    private static func median(ofSorted values: [Int]) -> Int {
        let mid = values.count / 2
        if values.count.isMultiple(of: 2) {
            return (values[mid - 1] + values[mid]) / 2
        }
        return values[mid]
    }
}
