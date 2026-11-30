import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var settingsList: [AppSettings]

    let notificationManager: NotificationManager

    init(notificationManager: NotificationManager = NotificationManager()) {
        self.notificationManager = notificationManager
    }

    var body: some View {
        Group {
            if let settings = settingsList.first {
                rootView(for: settings)
                    .modifier(LocaleOverrideModifier(language: settings.language))
            } else {
                ProgressView()
                    .task {
                        ensureSettingsExists()
                    }
            }
        }
    }

    @ViewBuilder
    private func rootView(for settings: AppSettings) -> some View {
        if settings.hasAcceptedDisclaimer {
            MainTabView(settings: settings, notificationManager: notificationManager)
        } else {
            OnboardingView(settings: settings)
        }
    }

    private func ensureSettingsExists() {
        guard settingsList.isEmpty else { return }
        modelContext.insert(AppSettings())
    }
}

private struct LocaleOverrideModifier: ViewModifier {
    let language: AppLanguage

    func body(content: Content) -> some View {
        switch language {
        case .system:
            content
        case .id:
            content.environment(\.locale, Locale(identifier: "id"))
        case .en:
            content.environment(\.locale, Locale(identifier: "en"))
        }
    }
}

#Preview {
    ContentView()
        .modelContainer(for: AppSettings.self, inMemory: true)
}
