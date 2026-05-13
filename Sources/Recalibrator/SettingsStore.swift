import Foundation

struct AppSettings: Codable {
    var activeStartHour = 12
    var activeStartMinute = 0
    var activeEndHour = 18
    var activeEndMinute = 0
    var minIntervalMinutes = 60
    var maxIntervalMinutes = 120
    var isEnabled = true
    var activeDays: [Int] = [1, 2, 3, 4, 5, 6, 7]
}

final class SettingsStore: ObservableObject {
    @Published var settings: AppSettings {
        didSet { persist() }
    }

    @Published var questions: [PromptQuestion] {
        didSet { persist() }
    }

    var onSettingsChange: (() -> Void)?

    private let storage: StorageService

    init(storage: StorageService) {
        self.storage = storage
        self.settings = storage.loadSettings() ?? AppSettings()
        self.questions = storage.loadQuestions()
    }

    private func persist() {
        storage.saveSettings(settings)
        storage.saveQuestions(questions)
        onSettingsChange?()
    }
}
