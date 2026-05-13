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
            SettingsView(settingsStore: appState.settingsStore, storageService: appState.storageService)
                .environmentObject(appState)
                .frame(minWidth: 520, minHeight: 460)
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
            NSApp.setActivationPolicy(.regular)
            openWindow(id: "settings")
            NSApp.activate(ignoringOtherApps: true)
        }
        Divider()
        Button("Quit") {
            NSApplication.shared.terminate(nil)
        }
    }
}
