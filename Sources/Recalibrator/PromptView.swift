import SwiftUI

struct PromptContentView: View {
    let question: String
    let onDismiss: () -> Void
    let onAct: (String?) -> Void

    @State private var note = ""
    @State private var showNote = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.65)
                .edgesIgnoringSafeArea(.all)

            VStack(spacing: 24) {
                Text("Recalibrate")
                    .font(.system(size: 32, weight: .bold))
                    .foregroundColor(.white)

                Text(question)
                    .font(.system(size: 22))
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 32)

                if showNote {
                    TextField("Optional note...", text: $note)
                        .textFieldStyle(.plain)
                        .foregroundColor(.white)
                        .font(.system(size: 16))
                        .frame(maxWidth: 360)
                        .background(
                            Divider().background(Color.white.opacity(0.4)),
                            alignment: .bottom
                        )
                }

                HStack(spacing: 20) {
                    Button("Dismiss") {
                        onDismiss()
                    }
                    .keyboardShortcut(.escape)
                    .controlSize(.large)

                    Button("I will act now") {
                        onAct(note.isEmpty ? nil : note)
                    }
                    .keyboardShortcut(.defaultAction)
                    .controlSize(.large)
                }

                Button(showNote ? "Hide note" : "Add note") {
                    withAnimation { showNote.toggle() }
                }
                .buttonStyle(.plain)
                .foregroundColor(.gray)
                .font(.caption)
            }
            .padding(48)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color(red: 0.15, green: 0.15, blue: 0.18))
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.white.opacity(0.1), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.4), radius: 30)
            )
            .frame(maxWidth: 540)
        }
    }
}
