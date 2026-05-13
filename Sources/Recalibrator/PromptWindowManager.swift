import AppKit
import SwiftUI

final class KeyableWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

final class PromptWindowManager {
    private weak var window: NSWindow?

    var isShowing: Bool { window != nil }

    func showPrompt(question: String, onDismiss: @escaping () -> Void, onAct: @escaping (String?) -> Void) {
        guard window == nil else { return }

        let contentView = PromptContentView(
            question: question,
            onDismiss: { [weak self] in
                self?.close()
                onDismiss()
            },
            onAct: { [weak self] note in
                self?.close()
                onAct(note)
            }
        )

        let hosting = NSHostingController(rootView: contentView)

        let win = KeyableWindow(contentViewController: hosting)
        win.styleMask = [.borderless, .fullSizeContentView]
        win.level = .mainMenu + 1
        win.isOpaque = false
        win.backgroundColor = .clear
        win.hasShadow = false
        win.ignoresMouseEvents = false
        win.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
        win.makeKeyAndOrderFront(nil)

        if let screen = NSScreen.main {
            win.setFrame(screen.frame, display: true)
        }

        self.window = win
    }

    func close() {
        window?.close()
        window = nil
    }
}
