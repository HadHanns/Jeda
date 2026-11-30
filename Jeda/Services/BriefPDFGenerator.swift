import Foundation
import UIKit

enum BriefPDFGenerator {
    /// A4 page dimensions at 72 dpi.
    static let pageRect = CGRect(x: 0, y: 0, width: 595, height: 842)
    private static let margin: CGFloat = 44

    struct Input {
        let startDate: Date
        let endDate: Date
        let medications: [Medication]
        let doses: [DoseEvent]
        let labels: [StateLabel]
    }

    static func generatePDFData(for input: Input) -> Data {
        let calendar = Calendar.current
        let rangeStart = calendar.startOfDay(for: input.startDate)
        let rangeEnd = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: input.endDate)) ?? input.endDate

        let filteredDoses = input.doses.filter { $0.takenAt >= rangeStart && $0.takenAt < rangeEnd && $0.status == .taken }
        let filteredLabels = input.labels.filter { $0.createdAt >= rangeStart && $0.createdAt < rangeEnd }
        let summaries = DoseStatistics.summarize(doses: filteredDoses, labels: filteredLabels, calendar: calendar)
        let trackedMeds = input.medications.filter { $0.isTracked && !$0.isArchived }

        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)
        return renderer.pdfData { ctx in
            ctx.beginPage()
            let cg = ctx.cgContext
            let contentWidth = pageRect.width - (margin * 2)
            var y = margin

            // Title
            y = drawText(
                AppCopy.Brief.title,
                font: .systemFont(ofSize: 20, weight: .bold),
                color: .label,
                rect: CGRect(x: margin, y: y, width: contentWidth, height: 60)
            ) + 6

            // Date range
            let dateFormatter = DateFormatter()
            dateFormatter.dateStyle = .medium
            let rangeText = "\(dateFormatter.string(from: input.startDate)) – \(dateFormatter.string(from: input.endDate))"
            y = drawText(
                rangeText,
                font: .systemFont(ofSize: 13, weight: .medium),
                color: .secondaryLabel,
                rect: CGRect(x: margin, y: y, width: contentWidth, height: 30)
            ) + 16

            // Tracked medications
            y = drawText(
                AppCopy.Brief.trackedMedsHeader,
                font: .systemFont(ofSize: 14, weight: .semibold),
                color: .label,
                rect: CGRect(x: margin, y: y, width: contentWidth, height: 24)
            ) + 4

            let medsText = trackedMeds.isEmpty
                ? AppCopy.Brief.noTrackedMeds
                : trackedMeds.map(\.displayName).joined(separator: ", ")
            y = drawText(
                medsText,
                font: .systemFont(ofSize: 12, weight: .regular),
                color: .label,
                rect: CGRect(x: margin, y: y, width: contentWidth, height: 60)
            ) + 12

            // Record counts
            let countsText = "\(AppCopy.Brief.summaryCounts): \(filteredDoses.count) · \(AppCopy.State.todayHeader): \(filteredLabels.count)"
            y = drawText(
                countsText,
                font: .systemFont(ofSize: 12, weight: .regular),
                color: .secondaryLabel,
                rect: CGRect(x: margin, y: y, width: contentWidth, height: 24)
            ) + 18

            // Statistics table & summary bars
            y = drawText(
                AppCopy.Timeline.statsHeader,
                font: .systemFont(ofSize: 14, weight: .semibold),
                color: .label,
                rect: CGRect(x: margin, y: y, width: contentWidth, height: 24)
            ) + 8

            let maxMedian = max(summaries.compactMap(\.medianOnsetMinutes).max() ?? 180, 60)
            for summary in summaries {
                let rowRect = CGRect(x: margin, y: y, width: contentWidth, height: 38)
                cg.setStrokeColor(UIColor.separator.cgColor)
                cg.setLineWidth(0.5)
                cg.move(to: CGPoint(x: margin, y: rowRect.maxY))
                cg.addLine(to: CGPoint(x: margin + contentWidth, y: rowRect.maxY))
                cg.strokePath()

                _ = drawText(
                    bucketTitle(summary.bucket),
                    font: .systemFont(ofSize: 12, weight: .medium),
                    color: .label,
                    rect: CGRect(x: margin, y: y + 6, width: 190, height: 24)
                )

                if let median = summary.medianOnsetMinutes {
                    let barMaxWidth: CGFloat = 150
                    let barWidth = max(12, barMaxWidth * CGFloat(median) / CGFloat(maxMedian))
                    let barRect = CGRect(x: margin + 200, y: y + 10, width: barWidth, height: 12)
                    cg.setFillColor(UIColor.systemBlue.cgColor)
                    cg.fill(barRect)

                    _ = drawText(
                        "\(median) min (n = \(summary.windowCount))",
                        font: .monospacedDigitSystemFont(ofSize: 12, weight: .semibold),
                        color: .label,
                        rect: CGRect(x: margin + 365, y: y + 6, width: contentWidth - 365, height: 24)
                    )
                } else {
                    _ = drawText(
                        AppCopy.insufficientData,
                        font: .systemFont(ofSize: 12, weight: .regular),
                        color: .secondaryLabel,
                        rect: CGRect(x: margin + 200, y: y + 6, width: contentWidth - 200, height: 24)
                    )
                }

                y += 40
            }

            y += 12
            _ = drawText(
                AppCopy.Timeline.statsFootnote,
                font: .systemFont(ofSize: 10, weight: .regular),
                color: .secondaryLabel,
                rect: CGRect(x: margin, y: y, width: contentWidth, height: 40)
            )

            // Mandatory disclaimer at bottom of page (PRD Section 9)
            let disclaimerRect = CGRect(x: margin, y: pageRect.height - margin - 90, width: contentWidth, height: 90)
            cg.setFillColor(UIColor.secondarySystemBackground.cgColor)
            cg.fill(disclaimerRect)
            _ = drawText(
                AppCopy.Disclaimer.body,
                font: .systemFont(ofSize: 10.5, weight: .regular),
                color: .label,
                rect: disclaimerRect.insetBy(dx: 12, dy: 12)
            )
        }
    }

    static func writeTemporaryPDF(for input: Input) throws -> URL {
        let data = generatePDFData(for: input)
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("Jeda-Brief.pdf")
        try data.write(to: url, options: .atomic)
        return url
    }

    private static func drawText(_ text: String, font: UIFont, color: UIColor, rect: CGRect) -> CGFloat {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color
        ]
        let attributed = NSAttributedString(string: text, attributes: attributes)
        let bounding = attributed.boundingRect(
            with: CGSize(width: rect.width, height: .greatestFiniteMagnitude),
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            context: nil
        )
        attributed.draw(in: CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: ceil(bounding.height)))
        return rect.minY + ceil(bounding.height)
    }

    private static func bucketTitle(_ bucket: DoseBucket) -> String {
        switch bucket {
        case .morning: return AppCopy.Timeline.bucketMorning
        case .midday: return AppCopy.Timeline.bucketMidday
        case .afternoon: return AppCopy.Timeline.bucketAfternoon
        case .evening: return AppCopy.Timeline.bucketEvening
        }
    }
}
