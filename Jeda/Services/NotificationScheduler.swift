import Foundation
import Observation
import SwiftData
import UserNotifications

struct PlannedNotification: Equatable, Sendable {
    let identifier: String
    let doseId: UUID
    let fireDate: Date
}

enum NotificationPlanner {
    static let identifierPrefix = "jeda.checkin."

    static func isInQuietHours(
        _ date: Date,
        startMinutes: Int,
        endMinutes: Int,
        calendar: Calendar = .current
    ) -> Bool {
        if startMinutes == endMinutes { return false }
        let components = calendar.dateComponents([.hour, .minute], from: date)
        let minuteOfDay = (components.hour ?? 0) * 60 + (components.minute ?? 0)

        if startMinutes < endMinutes {
            return minuteOfDay >= startMinutes && minuteOfDay < endMinutes
        } else {
            return minuteOfDay >= startMinutes || minuteOfDay < endMinutes
        }
    }

    static func plannedNotifications(
        for doses: [DoseEvent],
        settings: AppSettings,
        now: Date = .now,
        calendar: Calendar = .current
    ) -> [PlannedNotification] {
        guard settings.remindersEnabled, settings.maxPromptsPerDay > 0 else { return [] }

        var candidates: [PlannedNotification] = []
        for dose in doses where dose.status == .taken {
            for offset in settings.promptOffsetMinutes {
                let fireDate = dose.takenAt.addingTimeInterval(TimeInterval(offset * 60))
                guard fireDate > now else { continue }
                guard !isInQuietHours(
                    fireDate,
                    startMinutes: settings.quietHoursStartMinutes,
                    endMinutes: settings.quietHoursEndMinutes,
                    calendar: calendar
                ) else { continue }

                candidates.append(
                    PlannedNotification(
                        identifier: "\(identifierPrefix)\(dose.id.uuidString).\(offset)",
                        doseId: dose.id,
                        fireDate: fireDate
                    )
                )
            }
        }

        candidates.sort { $0.fireDate < $1.fireDate }

        var countsByDay: [Date: Int] = [:]
        var result: [PlannedNotification] = []
        for item in candidates {
            let day = calendar.startOfDay(for: item.fireDate)
            let current = countsByDay[day, default: 0]
            guard current < settings.maxPromptsPerDay else { continue }
            countsByDay[day] = current + 1
            result.append(item)
        }
        return result
    }
}

@MainActor
@Observable
final class NotificationManager: NSObject, UNUserNotificationCenterDelegate {
    static let categoryIdentifier = "JEDA_CHECKIN"
    static let actionOnIdentifier = "JEDA_ACTION_ON"
    static let actionOffIdentifier = "JEDA_ACTION_OFF"
    static let actionDyskinesiaIdentifier = "JEDA_ACTION_DYSKINESIA"

    private let center = UNUserNotificationCenter.current()
    private var modelContainer: ModelContainer?

    func configure(modelContainer: ModelContainer) {
        self.modelContainer = modelContainer
        center.delegate = self
        registerCategories()
    }

    func registerCategories() {
        let onAction = UNNotificationAction(
            identifier: Self.actionOnIdentifier,
            title: AppCopy.State.on,
            options: []
        )
        let offAction = UNNotificationAction(
            identifier: Self.actionOffIdentifier,
            title: AppCopy.State.off,
            options: []
        )
        let dyskinesiaAction = UNNotificationAction(
            identifier: Self.actionDyskinesiaIdentifier,
            title: AppCopy.State.dyskinesia,
            options: []
        )
        let category = UNNotificationCategory(
            identifier: Self.categoryIdentifier,
            actions: [onAction, offAction, dyskinesiaAction],
            intentIdentifiers: []
        )
        center.setNotificationCategories([category])
    }

    func requestAuthorizationIfNeeded() async -> Bool {
        do {
            return try await center.requestAuthorization(options: [.alert, .sound])
        } catch {
            return false
        }
    }

    func cancelAllScheduled() async {
        let pending = await center.pendingNotificationRequests()
        let ids = pending
            .map(\.identifier)
            .filter { $0.hasPrefix(NotificationPlanner.identifierPrefix) }
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }

    func reschedule(using context: ModelContext, settings: AppSettings) async {
        await cancelAllScheduled()
        guard settings.remindersEnabled else { return }

        let authSettings = await center.notificationSettings()
        if authSettings.authorizationStatus == .notDetermined {
            let granted = await requestAuthorizationIfNeeded()
            if !granted { return }
        } else if authSettings.authorizationStatus != .authorized && authSettings.authorizationStatus != .provisional {
            return
        }

        let doses = (try? context.fetch(FetchDescriptor<DoseEvent>())) ?? []
        let planned = NotificationPlanner.plannedNotifications(for: doses, settings: settings)

        for item in planned {
            let content = UNMutableNotificationContent()
            content.title = AppCopy.Notifications.checkInTitle
            content.body = AppCopy.Notifications.checkInBody
            content.sound = .default
            content.categoryIdentifier = Self.categoryIdentifier

            let components = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute, .second],
                from: item.fireDate
            )
            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(identifier: item.identifier, content: content, trigger: trigger)
            try? await center.add(request)
        }
    }

    nonisolated func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse
    ) async {
        let mappedState: MotorState?
        switch response.actionIdentifier {
        case Self.actionOnIdentifier:
            mappedState = .on
        case Self.actionOffIdentifier:
            mappedState = .off
        case Self.actionDyskinesiaIdentifier:
            mappedState = .dyskinesia
        default:
            mappedState = nil
        }

        guard let state = mappedState else { return }
        await MainActor.run {
            guard let context = self.modelContainer?.mainContext else { return }
            _ = try? StateLabelStore.recordLabel(state: state, origin: .reminder, at: .now, in: context)
        }
    }
}
