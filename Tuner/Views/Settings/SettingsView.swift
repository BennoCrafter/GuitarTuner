import SwiftUI

struct SettingsView: View {
    @AppStorage("style") private var style = DisplayStyle.preferred
    @AppStorage("theme") private var theme = Theme.midnight
    @AppStorage("tuning") private var tuning = Tuning.standard
    @AppStorage("a4") private var a4 = 440.0
    @AppStorage("haptics") private var haptics = true
    @AppStorage("tolerance") private var tolerance = 5
    @AppStorage("naming") private var naming = NoteNaming.preferred
    @AppStorage("showOctave") private var showOctave = true
    @AppStorage("inputGain") private var inputGain = 1.0
    @AppStorage(RatingPrompt.dueDateKey) private var ratingPromptDueDate: Double = 0
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var showDiagnostics = false

    var body: some View {
        NavigationStack {
            Form {
                if RatingPrompt.isDue(ratingPromptDueDate) {
                    Section {
                        RatingPromptCard()
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
                Section("Look") {
                    StylePicker(selection: $style, theme: theme)
                        .padding(.vertical, 4)
                    Picker("Theme", selection: $theme) {
                        ForEach(Theme.allCases) { Text($0.title).tag($0) }
                    }
                }
                Section("Notes") {
                    Picker("Note names", selection: $naming) {
                        ForEach(NoteNaming.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.navigationLink)
                    Toggle("Show octave", isOn: $showOctave)
                }
                Section("Tuning") {
                    Picker("Tuning", selection: $tuning) {
                        ForEach(Tuning.allCases) { tuning in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(tuning.title)
                                Text(verbatim: tuning.strings.map { naming.name(ofMidi: $0) }.joined(separator: " "))
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .tag(tuning)
                        }
                    }
                    .pickerStyle(.navigationLink)
                    Stepper(value: $a4, in: 430...450, step: 1) {
                        LabeledContent("Reference A4", value: "\(Int(a4)) Hz")
                    }
                    if a4 != 440 {
                        Button("Reset to 440 Hz") { withAnimation { a4 = 440 } }
                    }
                }
                Section {
                    Toggle("Haptics", isOn: $haptics)
                    LabeledContent("In-tune range") {
                        Picker("In-tune range", selection: $tolerance) {
                            ForEach([3, 5, 10], id: \.self) { Text(verbatim: "±\($0)¢").tag($0) }
                        }
                        .pickerStyle(.segmented)
                        .fixedSize()
                    }
                } header: {
                    Text("Feel")
                } footer: {
                    Text("Light ticks as you get close, a firm thump when the string is in tune.")
                }
                Section {
                    LabeledContent("Input gain", value: inputGain.formatted(.percent.precision(.fractionLength(0))))
                    Slider(value: $inputGain, in: 0.1...1, step: 0.05) {
                        Text("Input gain")
                    } minimumValueLabel: {
                        Image(systemName: "mic").foregroundStyle(.secondary)
                    } maximumValueLabel: {
                        Image(systemName: "mic.fill").foregroundStyle(.secondary)
                    }
                    if inputGain != 1 {
                        Button("Reset to 100 %") { withAnimation { inputGain = 1 } }
                    }
                } header: {
                    Text("Microphone")
                } footer: {
                    Text("Lower it if loud playing jumps around, raise it if quiet strings aren't picked up.")
                }
                Section("About") {
                    Link(destination: Links.website) {
                        row("Website", systemImage: "globe", color: .blue)
                    }
                    Link(destination: Links.feedback) {
                        row("Feedback", systemImage: "envelope.fill", color: .green)
                    }
                    Button {
                        RatingPrompt.rated(&ratingPromptDueDate)
                        openURL(Links.review)
                    } label: {
                        row("Leave a Review", systemImage: "heart.circle.fill", color: .pink)
                    }
                    LabeledContent {
                        Text(verbatim: "\(Bundle.main.appVersion) (\(Bundle.main.buildNumber))")
                    } label: {
                        row("Version", systemImage: "info.circle", color: .gray)
                    }
                    .contentShape(Rectangle())
                    // Hidden on purpose: diagnostics for bug reports, not a feature.
                    .onLongPressGesture { showDiagnostics = true }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(isPresented: $showDiagnostics) { DiagnosticsView() }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .tint(theme.accent)
        .preferredColorScheme(theme.scheme)
        .sensoryFeedback(.selection, trigger: "\(style)\(theme)\(tuning)\(a4)\(tolerance)\(haptics)\(naming)\(showOctave)\(inputGain)") { _, _ in haptics }
        .sensoryFeedback(.impact(weight: .medium), trigger: showDiagnostics) { _, new in new }
    }

    private func row(_ title: LocalizedStringKey, systemImage: String, color: Color) -> some View {
        Label {
            Text(title).foregroundStyle(.primary)
        } icon: {
            Image(systemName: systemImage).foregroundStyle(color)
        }
    }
}
