import Foundation
import SwiftData

enum AppLanguage: String, Codable, Sendable, CaseIterable {
    case system
    case id
    case en
}

@Model
final class AppSettings {
    var remindersEnabled: Bool
    var promptOffsetMinutes: [Int]
    var maxPromptsPerDay: Int
    /// Minutes from midnight (0...1439); default 22:00 (1320).
    var quietHoursStartMinutes: Int
    /// Minutes from midnight (0...1439); default 07:00 (420).
    var quietHoursEndMinutes: Int
    var languageRaw: String
    var hasAcceptedDisclaimer: Bool

    var language: AppLanguage {
        get { AppLanguage(rawValue: languageRaw) ?? .system }
        set { languageRaw = newValue.rawValue }
    }

    init(
        remindersEnabled: Bool = true,
        promptOffsetMinutes: [Int] = [45],
        maxPromptsPerDay: Int = 4,
        quietHoursStartMinutes: Int = 22 * 60,
        quietHoursEndMinutes: Int = 7 * 60,
        language: AppLanguage = .system,
        hasAcceptedDisclaimer: Bool = false
    ) {
        self.remindersEnabled = remindersEnabled
        self.promptOffsetMinutes = promptOffsetMinutes
        self.maxPromptsPerDay = maxPromptsPerDay
        self.quietHoursStartMinutes = quietHoursStartMinutes
        self.quietHoursEndMinutes = quietHoursEndMinutes
        self.languageRaw = language.rawValue
        self.hasAcceptedDisclaimer = hasAcceptedDisclaimer
    }
}
