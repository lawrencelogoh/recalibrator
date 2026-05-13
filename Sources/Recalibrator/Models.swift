import Foundation

struct PromptAction: Codable {
    let timestamp: Date
    let question: String
    let action: ActionType
    let note: String?
}

enum ActionType: String, Codable {
    case dismissed
    case acted
}

struct PromptQuestion: Codable, Identifiable {
    var id = UUID()
    var text: String
}
