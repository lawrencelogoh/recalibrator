import Foundation

final class PromptEngine {
    private let settingsStore: SettingsStore
    private let storage: StorageService
    private var nextScheduledTime: Date?

    init(settingsStore: SettingsStore, storage: StorageService) {
        self.settingsStore = settingsStore
        self.storage = storage
        self.nextScheduledTime = UserDefaults.standard.object(forKey: "nextScheduledTime") as? Date
    }

    func shouldShowPrompt(now: Date = Date()) -> Bool {
        guard settingsStore.settings.isEnabled else { return false }
        guard isInActiveWindow(now: now) else { return false }

        if let next = nextScheduledTime {
            let maxInterval = TimeInterval(settingsStore.settings.maxIntervalMinutes * 60)
            if now.timeIntervalSince(next) > maxInterval * 2 {
                scheduleNext(now: now)
                return false
            }
            guard now >= next else { return false }
        } else {
            scheduleNext(now: now)
            return false
        }

        return true
    }

    func isInActiveWindow(now: Date = Date()) -> Bool {
        let weekday = Calendar.current.component(.weekday, from: now)
        guard settingsStore.settings.activeDays.contains(weekday) else { return false }

        let nowMinutes = Calendar.current.component(.hour, from: now) * 60
            + Calendar.current.component(.minute, from: now)
        let start = settingsStore.settings.activeStartHour * 60 + settingsStore.settings.activeStartMinute
        let end = settingsStore.settings.activeEndHour * 60 + settingsStore.settings.activeEndMinute

        if start <= end {
            return nowMinutes >= start && nowMinutes < end
        } else {
            return nowMinutes >= start || nowMinutes < end
        }
    }

    func markShown() {
        scheduleNext(now: Date())
    }

    func selectQuestion() -> String {
        let questions = settingsStore.questions
        guard !questions.isEmpty else { return "Time to recalibrate." }
        return questions.randomElement()!.text
    }

    func logAction(question: String, action: ActionType, note: String?) {
        storage.saveLog(.init(timestamp: Date(), question: question, action: action, note: note))
    }

    // MARK: Helpers

    private func scheduleNext(now: Date) {
        let min = settingsStore.settings.minIntervalMinutes
        let max = settingsStore.settings.maxIntervalMinutes
        let interval = TimeInterval(Int.random(in: min...max) * 60)
        nextScheduledTime = now.addingTimeInterval(interval)
        UserDefaults.standard.set(nextScheduledTime, forKey: "nextScheduledTime")
    }
}
