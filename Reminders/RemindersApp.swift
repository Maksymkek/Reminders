import SwiftData
import SwiftUI

@main
struct RemindersApp: App {
    @Environment(\.modelContext) private var modelContext
    let container: ModelContainer

    init() {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try! ModelContainer.init(
            for: Reminder.self,
            ReminderSmartList.self,
            ReminderList.self,
            Tag.self,
            SortSettings.self,
            ReminderAIList.self,
            configurations: config
        )
    }
    var body: some Scene {
        WindowGroup(id: "main") {
            AppHelper()

        }  // ⬅️ добавлено
        .environment(\.modelContext, container.mainContext)

    }
}

struct AppHelper: View {
    @StateObject var state = AppState()
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        NavigationStack {
            if state.isReady {
                MainScreen().opacity(state.isReady ? 1 : 0).environmentObject(
                    state.syncService!
                )
            }
        }

        .task {
            if !state.isReady {
                await state.prepareAppLaunch(context: modelContext)
            }
        }
        .alert(state.errorMessage, isPresented: $state.isShowingError) {
            Button("OK") {}
        }
    }
}
