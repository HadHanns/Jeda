import Charts
import SwiftData
import SwiftUI

struct TimelineView: View {
    @Query(sort: \DoseEvent.takenAt) private var allDoses: [DoseEvent]
    @Query(sort: \StateLabel.createdAt) private var allLabels: [StateLabel]

    @State private var selectedDate: Date = .now

    private var calendar: Calendar { .current }

    private var dayDoses: [DoseEvent] {
        allDoses.filter { calendar.isDate($0.takenAt, inSameDayAs: selectedDate) && $0.status == .taken }
    }

    private var dayLabels: [StateLabel] {
        allLabels.filter { calendar.isDate($0.createdAt, inSameDayAs: selectedDate) }
    }

    private var summaries: [DoseBucketSummary] {
        DoseStatistics.summarize(doses: allDoses, labels: allLabels, calendar: calendar)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                dayNavigator
                    .jedaCard()

                chartSection
                    .jedaCard()

                statsSection
                    .jedaCard()
            }
            .padding(.horizontal, AppTheme.pagePadding)
            .padding(.vertical, 12)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(AppCopy.Tabs.timeline)
    }

    private var dayNavigator: some View {
        HStack {
            Button {
                shiftDay(by: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(AppCopy.Timeline.previousDay)
            .accessibilityIdentifier("timeline.prevDayButton")

            Spacer()

            Text(selectedDate, format: .dateTime.weekday(.abbreviated).day().month(.abbreviated).year())
                .font(.headline)

            Spacer()

            Button {
                shiftDay(by: 1)
            } label: {
                Image(systemName: "chevron.right")
                    .font(.headline)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(calendar.isDateInToday(selectedDate))
            .foregroundStyle(calendar.isDateInToday(selectedDate) ? .tertiary : .primary)
            .accessibilityLabel(AppCopy.Timeline.nextDay)
            .accessibilityIdentifier("timeline.nextDayButton")
        }
    }

    @ViewBuilder
    private var chartSection: some View {
        if dayDoses.isEmpty && dayLabels.isEmpty {
            ContentUnavailableView(
                AppCopy.Timeline.emptyDayTitle,
                systemImage: "calendar",
                description: Text(AppCopy.Timeline.emptyDayBody)
            )
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .accessibilityIdentifier("timeline.emptyState")
        } else {
            VStack(alignment: .leading, spacing: 16) {
                dayChart
                legendGrid
            }
        }
    }

    private var dayChart: some View {
        Chart {
            ForEach(dayDoses, id: \.id) { dose in
                let hour = hourFraction(for: dose.takenAt)
                RuleMark(x: .value("Hour", hour))
                    .foregroundStyle(.primary.opacity(0.35))
                    .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
                PointMark(x: .value("Hour", hour), y: .value("Track", 3.0))
                    .symbol(.diamond)
                    .symbolSize(95)
                    .foregroundStyle(.primary)
            }

            ForEach(dayLabels, id: \.id) { label in
                let hour = hourFraction(for: label.createdAt)
                PointMark(x: .value("Hour", hour), y: .value("Track", trackValue(for: label.state)))
                    .symbol(symbol(for: label.state))
                    .symbolSize(110)
                    .foregroundStyle(AppTheme.color(for: label.state))
            }
        }
        .chartXScale(domain: 0...24)
        .chartXAxis {
            AxisMarks(values: [0, 6, 12, 18, 24]) { value in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5))
                AxisValueLabel {
                    if let hour = value.as(Int.self) {
                        Text(String(format: "%02d:00", hour))
                            .font(.caption2.monospacedDigit())
                    }
                }
            }
        }
        .chartYScale(domain: 0.5...3.5)
        .chartYAxis {
            AxisMarks(values: [1, 2, 3]) { _ in
                AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [2, 2]))
            }
        }
        .frame(height: 180)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(AppCopy.Tabs.timeline)
        .accessibilityIdentifier("timeline.chart")
    }

    private var legendGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], alignment: .leading, spacing: 8) {
            Label(AppCopy.Timeline.doseLegend, systemImage: "diamond.fill")
                .foregroundStyle(.primary)
            Label(AppCopy.State.on, systemImage: "circle.fill")
                .foregroundStyle(AppTheme.color(for: .on))
            Label(AppCopy.State.off, systemImage: "square.fill")
                .foregroundStyle(AppTheme.color(for: .off))
            Label(AppCopy.State.dyskinesia, systemImage: "triangle.fill")
                .foregroundStyle(AppTheme.color(for: .dyskinesia))
        }
        .font(.caption)
    }

    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(AppCopy.Timeline.statsHeader)
                .font(.headline)

            VStack(spacing: 0) {
                ForEach(Array(summaries.enumerated()), id: \.element.bucket) { index, summary in
                    if index > 0 { Divider() }
                    HStack {
                        Text(bucketTitle(summary.bucket))
                            .font(.subheadline)
                        Spacer()
                        if let median = summary.medianOnsetMinutes {
                            VStack(alignment: .trailing, spacing: 2) {
                                Text("\(median) min")
                                    .font(.headline.monospacedDigit())
                                Text("n = \(summary.windowCount)")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                        } else {
                            Text(AppCopy.insufficientData)
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                    }
                    .frame(minHeight: 44)
                }
            }

            Text(AppCopy.Timeline.statsFootnote)
                .font(.caption)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func shiftDay(by days: Int) {
        if let next = calendar.date(byAdding: .day, value: days, to: selectedDate) {
            selectedDate = next
        }
    }

    private func hourFraction(for date: Date) -> Double {
        let components = calendar.dateComponents([.hour, .minute], from: date)
        return Double(components.hour ?? 0) + Double(components.minute ?? 0) / 60.0
    }

    private func trackValue(for state: MotorState) -> Double {
        switch state {
        case .off: return 1.0
        case .on: return 2.0
        case .dyskinesia: return 2.5
        }
    }

    private func symbol(for state: MotorState) -> BasicChartSymbolShape {
        switch state {
        case .on: return .circle
        case .off: return .square
        case .dyskinesia: return .triangle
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
