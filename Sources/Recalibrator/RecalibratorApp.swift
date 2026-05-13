import SwiftUI

@main
struct RecalibratorApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        MenuBarExtra {
            MenuBarContent()
                .environmentObject(appState)
        } label: {
            Label("Recalibrator", systemImage: "target")
        }

        Window("Settings", id: "settings") {
            SettingsView(settingsStore: appState.settingsStore)
                .environmentObject(appState)
                .frame(minWidth: 450, minHeight: 380)
        }
        .windowResizability(.contentSize)
    }
}

struct MenuBarContent: View {
    @Environment(\.openWindow) private var openWindow
    @EnvironmentObject var appState: AppState

    var body: some View {
        Button("Show Prompt") {
            appState.showPrompt()
        }
        Button("Settings") {
            openWindow(id: "settings")
        }
        Divider()
        Button("Quit") {
            NSApplication.shared.terminate(nil)
        }
    }
}
