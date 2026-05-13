import SwiftUI

struct SettingsView: View {
    @ObservedObject var settingsStore: SettingsStore
    let storageService: StorageService
    @State private var newQuestionText = ""
    @State private var logs: [PromptAction] = []

    private static let dayNames: [(Int, String)] = [
        (1, "Sun"), (2, "Mon"), (3, "Tue"), (4, "Wed"),
        (5, "Thu"), (6, "Fri"), (7, "Sat"),
    ]

    var body: some View {
        TabView {
            scheduleTab
                .tabItem { Label("Schedule", systemImage: "clock") }
            questionsTab
                .tabItem { Label("Questions", systemImage: "questionmark") }
            historyTab
                .tabItem { Label("History", systemImage: "clock.arrow.circlepath") }
        }
        .padding()
        .onAppear { loadLogs() }
        .onWindowClose { NSApp.setActivationPolicy(.accessory) }
    }

    private func loadLogs() {
        logs = storageService.loadLogs()
    }

    private var scheduleTab: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Toggle(isOn: $settingsStore.settings.isEnabled) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text("Enable prompts")
                        Text(scheduleSummary)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                }
                .toggleStyle(.switch)

                GroupBox("Active Time Window") {
                    HStack(spacing: 18) {
                        settingBlock("Start") {
                            TimePicker(
                                hour: $settingsStore.settings.activeStartHour,
                                minute: $settingsStore.settings.activeStartMinute
                            )
                        }
                        settingBlock("End") {
                            TimePicker(
                                hour: $settingsStore.settings.activeEndHour,
                                minute: $settingsStore.settings.activeEndMinute
                            )
                        }
                    }
                }

                GroupBox("Active Days") {
                    dayPicker
                }

                GroupBox("Prompt Interval") {
                    HStack(spacing: 18) {
                        settingBlock("Minimum") {
                            intervalControl(value: minIntervalBinding, range: 1...480)
                        }
                        settingBlock("Maximum") {
                            intervalControl(value: maxIntervalBinding, range: 5...480)
                        }
                    }
                }
            }
            .frame(maxWidth: 460, alignment: .leading)
            .padding(.vertical, 10)
        }
    }

    private var scheduleSummary: String {
        let start = String(
            format: "%02d:%02d",
            settingsStore.settings.activeStartHour,
            settingsStore.settings.activeStartMinute
        )
        let end = String(
            format: "%02d:%02d",
            settingsStore.settings.activeEndHour,
            settingsStore.settings.activeEndMinute
        )
        return "\(start)-\(end), every \(settingsStore.settings.minIntervalMinutes)-\(settingsStore.settings.maxIntervalMinutes) min"
    }

    private var dayPicker: some View {
        LazyVGrid(
            columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7),
            spacing: 8
        ) {
            ForEach(Self.dayNames, id: \.0) { index, name in
                Toggle(name, isOn: activeDayBinding(for: index))
                    .toggleStyle(.button)
                    .controlSize(.small)
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(.vertical, 2)
    }

    private func settingBlock(_ label: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondary)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func intervalControl(value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        Stepper(value: value, in: range) {
            HStack(spacing: 6) {
                TextField("", value: value, format: .number)
                    .textFieldStyle(.roundedBorder)
                    .multilineTextAlignment(.trailing)
                    .monospacedDigit()
                    .frame(width: 58)
                Text("min")
                    .foregroundColor(.secondary)
            }
        }
    }

    private var minIntervalBinding: Binding<Int> {
        Binding(
            get: { settingsStore.settings.minIntervalMinutes },
            set: { newValue in
                let clampedValue = min(max(newValue, 1), 480)
                settingsStore.settings.minIntervalMinutes = clampedValue
                if settingsStore.settings.maxIntervalMinutes < max(clampedValue, 5) {
                    settingsStore.settings.maxIntervalMinutes = max(clampedValue, 5)
                }
            }
        )
    }

    private var maxIntervalBinding: Binding<Int> {
        Binding(
            get: { settingsStore.settings.maxIntervalMinutes },
            set: { newValue in
                let clampedValue = min(max(newValue, 5), 480)
                settingsStore.settings.maxIntervalMinutes = clampedValue
                if settingsStore.settings.minIntervalMinutes > clampedValue {
                    settingsStore.settings.minIntervalMinutes = clampedValue
                }
                if settingsStore.settings.minIntervalMinutes < 1 {
                    settingsStore.settings.minIntervalMinutes = 1
                }
            }
        )
    }

    private func activeDayBinding(for index: Int) -> Binding<Bool> {
        Binding(
            get: { settingsStore.settings.activeDays.contains(index) },
            set: { enabled in
                if enabled {
                    if !settingsStore.settings.activeDays.contains(index) {
                        settingsStore.settings.activeDays.append(index)
                        settingsStore.settings.activeDays.sort()
                    }
                } else {
                    settingsStore.settings.activeDays.removeAll { $0 == index }
                }
            }
        )
    }

    private var questionsTab: some View {
        VStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Prompt Questions")
                    .font(.headline)
                Text("\(settingsStore.questions.count) saved")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            if settingsStore.questions.isEmpty {
                emptyState(
                    systemImage: "questionmark.bubble",
                    title: "No questions yet",
                    message: "Add a prompt to start building your recalibration loop."
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(settingsStore.questions) { question in
                            questionRow(question)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }

            HStack(spacing: 8) {
                TextField("New question", text: $newQuestionText)
                    .textFieldStyle(.roundedBorder)
                    .onSubmit { addQuestion() }
                Button(action: addQuestion) {
                    Label("Add", systemImage: "plus")
                }
                    .disabled(newQuestionText.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .padding(.top, 2)
        }
    }

    private var historyTab: some View {
        VStack(spacing: 14) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Prompt History")
                        .font(.headline)
                    Text(historySummary)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Button(action: loadLogs) {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
                .controlSize(.small)
            }

            if logs.isEmpty {
                emptyState(
                    systemImage: "clock.arrow.circlepath",
                    title: "No entries yet",
                    message: "Prompt results will appear here after the first interruption."
                )
            } else {
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(Array(logs.reversed().enumerated()), id: \.offset) { _, entry in
                            historyRow(entry)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
        }
    }

    private var historySummary: String {
        guard !logs.isEmpty else { return "No prompt activity recorded" }
        let actedCount = logs.filter { $0.action == .acted }.count
        return "\(logs.count) entries, \(actedCount) acted"
    }

    private func questionRow(_ question: PromptQuestion) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "text.quote")
                .font(.body)
                .foregroundColor(.secondary)
                .frame(width: 20)
                .padding(.top, 2)

            Text(question.text)
                .lineLimit(3)
                .frame(maxWidth: .infinity, alignment: .leading)

            Button {
                settingsStore.questions.removeAll { $0.id == question.id }
            } label: {
                Image(systemName: "trash")
            }
            .buttonStyle(.borderless)
            .foregroundColor(.secondary)
            .help("Remove question")
        }
        .padding(10)
        .background(rowBackground)
    }

    private func historyRow(_ entry: PromptAction) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Label(
                    entry.action == .acted ? "Acted" : "Dismissed",
                    systemImage: entry.action == .acted
                        ? "checkmark.circle.fill"
                        : "xmark.circle.fill"
                )
                .font(.caption.weight(.medium))
                .foregroundColor(entry.action == .acted ? .blue : .secondary)

                Spacer()

                Text(entry.timestamp, style: .date)
                Text(entry.timestamp, style: .time)
            }
            .font(.caption)
            .foregroundColor(.secondary)

            Text(entry.question)
                .font(.body)
                .frame(maxWidth: .infinity, alignment: .leading)

            if let note = entry.note, !note.isEmpty {
                Text(note)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color(.textBackgroundColor))
                    )
            }
        }
        .padding(10)
        .background(rowBackground)
    }

    private func emptyState(systemImage: String, title: String, message: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.system(size: 28))
                .foregroundColor(.secondary)
            Text(title)
                .font(.headline)
            Text(message)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 260)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(36)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(.controlBackgroundColor))
        )
    }

    private var rowBackground: some View {
        RoundedRectangle(cornerRadius: 8)
            .fill(Color(.controlBackgroundColor))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.secondary.opacity(0.12))
            )
    }

    private func addQuestion() {
        let trimmed = newQuestionText.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        settingsStore.questions.append(.init(text: trimmed))
        newQuestionText = ""
    }
}

struct WindowCloseHandler: NSViewRepresentable {
    let onClose: () -> Void

    func makeNSView(context: Context) -> NSView {
        let v = NSView()
        DispatchQueue.main.async {
            NotificationCenter.default.addObserver(
                context.coordinator,
                selector: #selector(Coordinator.closed),
                name: NSWindow.willCloseNotification,
                object: v.window
            )
        }
        return v
    }

    func updateNSView(_: NSView, context _: Context) {}

    func makeCoordinator() -> Coordinator {
        Coordinator(onClose: onClose)
    }

    class Coordinator: NSObject {
        let onClose: () -> Void
        init(onClose: @escaping () -> Void) { self.onClose = onClose }
        @objc func closed() { onClose() }
    }
}

extension View {
    func onWindowClose(perform: @escaping () -> Void) -> some View {
        background(WindowCloseHandler(onClose: perform))
    }
}

struct TimePicker: View {
    @Binding var hour: Int
    @Binding var minute: Int

    var body: some View {
        HStack(spacing: 0) {
            Picker("", selection: $hour) {
                ForEach(0..<24) { Text(String(format: "%02d", $0)).tag($0) }
            }
            .labelsHidden()
            .frame(width: 50)
            Text(":")
                .foregroundColor(.secondary)
                .padding(.horizontal, 2)
            Picker("", selection: $minute) {
                ForEach(0..<60) { Text(String(format: "%02d", $0)).tag($0) }
            }
            .labelsHidden()
            .frame(width: 50)
        }
    }
}
