import SwiftUI
import SwiftData

@main
struct JedaApp: App {
    let modelContainer: ModelContainer
    @State private var notificationManager = NotificationManager()

    init() {
        let schema = Schema([
            Medication.self,
            DoseEvent.self,
            StateLabel.self,
            AppSettings.self
        ])
        // PRD Section 4: local-only SwiftData without iCloud sync.
        let isUITesting = ProcessInfo.processInfo.arguments.contains("-uitesting")
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: isUITesting,
            cloudKitDatabase: .none
        )
        do {
            modelContainer = try ModelContainer(for: schema, configurations: [configuration])
        } catch {
            fatalError("Failed to initialize local ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView(notificationManager: notificationManager)
                .task {
                    notificationManager.configure(modelContainer: modelContainer)
                }
        }
        .modelContainer(modelContainer)
    }
}
