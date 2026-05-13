import AppKit
import Foundation
import Combine

final class SchedulerService {
    private var timer: Timer?
    private let promptEngine: PromptEngine
    private let settingsStore: SettingsStore
    var onShouldShowPrompt: (() -> Void)?

    private var cancellables = Set<AnyCancellable>()

    init(promptEngine: PromptEngine, settingsStore: SettingsStore) {
        self.promptEngine = promptEngine
        self.settingsStore = settingsStore
        setupWakeHandling()
    }

    func start() {
        scheduleTimer()
    }

    func stop() {
        timer?.invalidate()
        timer = nil
    }

    func reschedule() {
        stop()
        start()
    }

    private func scheduleTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            guard let self else { return }
            if self.promptEngine.shouldShowPrompt() {
                self.onShouldShowPrompt?()
            }
        }
    }

    private func setupWakeHandling() {
        NotificationCenter.default.publisher(for: NSWorkspace.didWakeNotification)
            .sink { [weak self] _ in
                self?.reschedule()
            }
            .store(in: &cancellables)
    }
}
