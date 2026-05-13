import SwiftUI

struct SettingsView: View {
    @ObservedObject var settingsStore: SettingsStore
    @State private var newQuestionText = ""

    var body: some View {
        TabView {
            scheduleTab
                .tabItem { Label("Schedule", systemImage: "clock") }
            questionsTab
                .tabItem { Label("Questions", systemImage: "questionmark") }
        }
        .padding()
    }

    private var scheduleTab: some View {
        Form {
            Toggle("Enable prompts", isOn: $settingsStore.settings.isEnabled)

            Section {
                HStack {
                    TimePicker(
                        label: "Start",
                        hour: $settingsStore.settings.activeStartHour,
                        minute: $settingsStore.settings.activeStartMinute
                    )
                    Text("to").foregroundColor(.secondary)
                    TimePicker(
                        label: "End",
                        hour: $settingsStore.settings.activeEndHour,
                        minute: $settingsStore.settings.activeEndMinute
                    )
                }
            } header: {
                Text("Active Time Window")
            }

            Section {
                HStack {
                    Stepper(
                        "Min: \(settingsStore.settings.minIntervalMinutes) min",
                        value: $settingsStore.settings.minIntervalMinutes,
                        in: 5...480
                    )
                    Stepper(
                        "Max: \(settingsStore.settings.maxIntervalMinutes) min",
                        value: $settingsStore.settings.maxIntervalMinutes,
                        in: 5...480
                    )
                }
            } header: {
                Text("Prompt Interval")
            }
        }
    }

    private var questionsTab: some View {
        VStack {
            List {
                ForEach(settingsStore.questions) { question in
                    Text(question.text)
                }
                .onDelete { indexSet in
                    settingsStore.questions.remove(atOffsets: indexSet)
                }
            }

            HStack {
                TextField("New question", text: $newQuestionText)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit { addQuestion() }
                Button("Add", action: addQuestion)
                    .disabled(newQuestionText.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
    }

    private func addQuestion() {
        let trimmed = newQuestionText.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        settingsStore.questions.append(.init(text: trimmed))
        newQuestionText = ""
    }
}

struct TimePicker: View {
    let label: String
    @Binding var hour: Int
    @Binding var minute: Int

    var body: some View {
        HStack(spacing: 0) {
            Text(label)
                .foregroundColor(.secondary)
                .padding(.trailing, 4)
            Picker("", selection: $hour) {
                ForEach(0..<24) { h in
                    Text(String(format: "%02d", h)).tag(h)
                }
            }
            .labelsHidden()
            .frame(width: 50)
            Text(":")
                .foregroundColor(.secondary)
                .padding(.horizontal, 2)
            Picker("", selection: $minute) {
                ForEach(0..<60) { m in
                    Text(String(format: "%02d", m)).tag(m)
                }
            }
            .labelsHidden()
            .frame(width: 50)
        }
    }
}
