import SwiftUI

struct SettingsView: View {
    @Environment(Settings.self) private var settings
    @Environment(AppState.self) private var app
    @Environment(\.openURL) private var openURL

    private var theme: Theme { settings.theme }

    var body: some View {
        @Bindable var settings = settings
        @Bindable var app = app
        NavigationStack {
            Form {
                if RatingPrompt.isDue(settings.ratingPromptDueDate) {
                    Section {
                        RatingPromptCard()
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
                Section("Look") {
                    StylePicker(selection: $settings.style, theme: theme)
                        .padding(.vertical, 4)
                }
                Section("Theme") {
                    ThemePicker(selection: $settings.theme)
                        .padding(.vertical, 4)
                }
                Section("Notes") {
                    Picker("Note names", selection: $settings.naming) {
                        ForEach(NoteNaming.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.navigationLink)
                    Toggle("Show octave", isOn: $settings.showOctave)
                }
                Section("Tuning") {
                    NavigationLink {
                        Form {
                            Section {
                                Picker("Tuning", selection: $settings.tuning) {
                                    ForEach(Tuning.allCases) { tuning in
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(tuning.title)
                                            Text(verbatim: tuning.strings.map { settings.naming.name(ofMidi: $0) }.joined(separator: " "))
                                                .font(.caption)
                                                .foregroundStyle(.secondary)
                                        }
                                        .tag(tuning)
                                    }
                                }
                                .pickerStyle(.inline)
                                .labelsHidden()
                            } footer: {
                                Link("Missing a tuning?", destination: Links.missingTuning)
                            }
                        }
                        .navigationTitle("Tuning")
                    } label: {
                        LabeledContent("Tuning", value: settings.tuning.title)
                    }
                    Stepper(value: $settings.a4, in: 430...450, step: 1) {
                        LabeledContent("Reference A4", value: "\(Int(settings.a4)) Hz")
                    }
                    if settings.a4 != 440 {
                        Button("Reset to 440 Hz") { withAnimation { settings.a4 = 440 } }
                    }
                }
                Section {
                    Toggle("Haptics", isOn: $settings.haptics)
                    LabeledContent("In-tune range") {
                        Picker("In-tune range", selection: $settings.tolerance) {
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
                    LabeledContent("Input gain", value: settings.inputGain.formatted(.percent.precision(.fractionLength(0))))
                    Slider(value: $settings.inputGain, in: 0.1...1, step: 0.05) {
                        Text("Input gain")
                    } minimumValueLabel: {
                        Image(systemName: "mic").foregroundStyle(.secondary)
                    } maximumValueLabel: {
                        Image(systemName: "mic.fill").foregroundStyle(.secondary)
                    }
                    if settings.inputGain != 1 {
                        Button("Reset to 100 %") { withAnimation { settings.inputGain = 1 } }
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
                        RatingPrompt.rated(&settings.ratingPromptDueDate)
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
                    .onLongPressGesture { app.screen = .diagnostics }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(isPresented: $app.showsDiagnostics) { DiagnosticsView() }
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { app.screen = .main }
                }
            }
        }
        .tint(theme.accent)
        .preferredColorScheme(theme.scheme)
        .sensoryFeedback(.selection, trigger: "\(settings.style)\(settings.theme)\(settings.tuning)\(settings.a4)\(settings.tolerance)\(settings.haptics)\(settings.naming)\(settings.showOctave)\(settings.inputGain)") { _, _ in settings.haptics }
        .sensoryFeedback(.impact(weight: .medium), trigger: app.showsDiagnostics) { _, new in new }
    }

    private func row(_ title: LocalizedStringKey, systemImage: String, color: Color) -> some View {
        Label {
            Text(title).foregroundStyle(.primary)
        } icon: {
            Image(systemName: systemImage).foregroundStyle(color)
        }
    }
}
