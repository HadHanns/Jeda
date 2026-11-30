import SwiftUI
import SwiftData

struct MainTabView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase

    @Bindable var settings: AppSettings
    let notificationManager: NotificationManager
    @State private var healthService = HealthKitMedicationService()

    var body: some View {
        TabView {
            Tab(AppCopy.Tabs.today, systemImage: "sun.max.fill") {
                NavigationStack {
                    TodayView(
                        settings: settings,
                        healthService: healthService,
                        notificationManager: notificationManager
                    )
                }
            }

            Tab(AppCopy.Tabs.timeline, systemImage: "chart.xyaxis.line") {
                NavigationStack {
                    TimelineView()
                }
            }

            Tab(AppCopy.Tabs.brief, systemImage: "doc.text.fill") {
                NavigationStack {
                    BriefView()
                }
            }

            Tab(AppCopy.Tabs.settings, systemImage: "gearshape.fill") {
                NavigationStack {
                    SettingsView(
                        settings: settings,
                        healthService: healthService,
                        notificationManager: notificationManager
                    )
                }
            }
        }
        .task {
            await syncAndReschedule()
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .active {
                Task {
                    await syncAndReschedule()
                }
            }
        }
    }

    private func syncAndReschedule() async {
        await healthService.sync(into: modelContext)
        await notificationManager.reschedule(using: modelContext, settings: settings)
    }
}

private struct PlaceholderTabView: View {
    let title: String

    var body: some View {
        ContentUnavailableView(
            title,
            systemImage: "clock",
            description: Text(AppCopy.comingSoonPlaceholder)
        )
        .navigationTitle(title)
    }
}
