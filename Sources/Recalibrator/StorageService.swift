import Foundation

final class StorageService {
    private let logsURL: URL
    private let settingsURL: URL
    private let questionsURL: URL

    init() {
        let appDir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
            .appendingPathComponent("Recalibrator", isDirectory: true)
        try? FileManager.default.createDirectory(at: appDir, withIntermediateDirectories: true)

        logsURL = appDir.appendingPathComponent("logs.json")
        settingsURL = appDir.appendingPathComponent("settings.json")
        questionsURL = appDir.appendingPathComponent("questions.json")
    }

    func saveLog(_ entry: PromptAction) {
        var logs = loadLogs()
        logs.append(entry)
        if let data = try? JSONEncoder().encode(logs) {
            try? data.write(to: logsURL, options: .atomic)
        }
    }

    func loadLogs() -> [PromptAction] {
        guard let data = try? Data(contentsOf: logsURL),
              let logs = try? JSONDecoder().decode([PromptAction].self, from: data) else {
            return []
        }
        return logs
    }

    func saveSettings(_ settings: AppSettings) {
        if let data = try? JSONEncoder().encode(settings) {
            try? data.write(to: settingsURL, options: .atomic)
        }
    }

    func loadSettings() -> AppSettings? {
        guard let data = try? Data(contentsOf: settingsURL),
              let settings = try? JSONDecoder().decode(AppSettings.self, from: data) else {
            return nil
        }
        return settings
    }

    func saveQuestions(_ questions: [PromptQuestion]) {
        if let data = try? JSONEncoder().encode(questions) {
            try? data.write(to: questionsURL, options: .atomic)
        }
    }

    func loadQuestions() -> [PromptQuestion] {
        guard let data = try? Data(contentsOf: questionsURL),
              let questions = try? JSONDecoder().decode([PromptQuestion].self, from: data) else {
            return defaultQuestions()
        }
        return questions
    }

    private func defaultQuestions() -> [PromptQuestion] {
        [
            .init(text: "What have you not communicated clearly today?"),
            .init(text: "Is anything blocked that someone should know about?"),
            .init(text: "What is the status of your current work in one sentence?"),
            .init(text: "Have you updated anyone on progress recently?"),
            .init(text: "Are you avoiding a message because it\u{2019}s uncertain?")
        ]
    }
}
