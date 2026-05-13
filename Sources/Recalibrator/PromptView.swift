import SwiftUI

struct PromptContentView: View {
    let question: String
    let onDismiss: () -> Void
    let onAct: (String?) -> Void

    @State private var note = ""
    @State private var showNote = false

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(.windowBackgroundColor).opacity(0.88),
                    Color(.controlBackgroundColor).opacity(0.72),
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
                .edgesIgnoringSafeArea(.all)

            VStack(spacing: 22) {
                VStack(spacing: 10) {
                    Image(systemName: "target")
                        .font(.system(size: 34, weight: .semibold))
                        .foregroundColor(.blue)
                        .frame(width: 58, height: 58)
                        .background(
                            Circle()
                                .fill(Color.blue.opacity(0.12))
                        )

                    Text("Recalibrate")
                        .font(.system(size: 34, weight: .bold))
                        .foregroundColor(.primary)
                }

                Text(question)
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 520)

                VStack(spacing: 12) {
                    if showNote {
                        TextField("Optional note", text: $note)
                            .textFieldStyle(.roundedBorder)
                            .font(.system(size: 16))
                            .frame(maxWidth: 420)
                            .transition(.opacity.combined(with: .move(edge: .top)))
                    }

                    Button {
                        withAnimation(.easeInOut(duration: 0.16)) { showNote.toggle() }
                    } label: {
                        Label(showNote ? "Hide note" : "Add note", systemImage: showNote ? "minus.circle" : "plus.circle")
                    }
                    .buttonStyle(.plain)
                    .foregroundColor(.secondary)
                    .font(.caption)
                }

                HStack(spacing: 20) {
                    Button {
                        onDismiss()
                    } label: {
                        Label("Dismiss", systemImage: "xmark")
                    }
                    .keyboardShortcut(.escape)
                    .buttonStyle(PromptButtonStyle(kind: .secondary))

                    Button {
                        onAct(note.isEmpty ? nil : note)
                    } label: {
                        Label("I will act now", systemImage: "checkmark")
                    }
                    .keyboardShortcut(.defaultAction)
                    .buttonStyle(PromptButtonStyle(kind: .primary))
                }
                .padding(.top, 4)
            }
            .padding(.horizontal, 52)
            .padding(.vertical, 46)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Color(.windowBackgroundColor))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18)
                            .stroke(Color.secondary.opacity(0.16), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.16), radius: 32, x: 0, y: 16)
            )
            .frame(maxWidth: 640)
        }
    }
}

private struct PromptButtonStyle: ButtonStyle {
    enum Kind {
        case primary
        case secondary
    }

    let kind: Kind

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 15, weight: .semibold))
            .labelStyle(.titleAndIcon)
            .padding(.horizontal, 20)
            .padding(.vertical, 11)
            .frame(minWidth: 150)
            .foregroundColor(kind == .primary ? .white : .primary)
            .background(background(isPressed: configuration.isPressed))
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }

    private func background(isPressed: Bool) -> some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(kind == .primary ? Color.blue.opacity(isPressed ? 0.82 : 1) : Color(.controlBackgroundColor))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(kind == .primary ? Color.blue.opacity(0.35) : Color.secondary.opacity(0.2))
            )
    }
}
