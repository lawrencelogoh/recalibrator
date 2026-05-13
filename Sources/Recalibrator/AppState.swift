import Foundation

@MainActor
final class AppState: ObservableObject {
    let storageService: StorageService
    let settingsStore: SettingsStore
    let promptEngine: PromptEngine
    let schedulerService: SchedulerService
    let promptWindowManager = PromptWindowManager()

    init() {
        self.storageService = StorageService()
        self.settingsStore = SettingsStore(storage: storageService)
        self.promptEngine = PromptEngine(settingsStore: settingsStore, storage: storageService)
        self.schedulerService = SchedulerService(promptEngine: promptEngine, settingsStore: settingsStore)

        schedulerService.onShouldShowPrompt = { [weak self] in
            Task { @MainActor in
                self?.showPrompt()
            }
        }

        settingsStore.onSettingsChange = { [weak self] in
            self?.schedulerService.reschedule()
        }

        schedulerService.start()
    }

    func showPrompt() {
        guard !promptWindowManager.isShowing else { return }
        let question = promptEngine.selectQuestion()
        promptEngine.markShown()
        promptWindowManager.showPrompt(
            question: question,
            onDismiss: { [weak self] in
                self?.promptEngine.logAction(question: question, action: .dismissed, note: nil)
            },
            onAct: { [weak self] note in
                self?.promptEngine.logAction(question: question, action: .acted, note: note)
            }
        )
    }
}
