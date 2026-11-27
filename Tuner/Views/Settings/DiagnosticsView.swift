import AVFoundation
import SwiftUI

/// Hidden behind a long-press on the version row. Developer-facing, so strings aren't translated.
struct DiagnosticsView: View {
    @AppStorage(RatingPrompt.dueDateKey) private var ratingPromptDueDate: Double = 0
    @AppStorage("onboarded") private var onboarded = false

    private var ratingPromptDueText: String {
        switch ratingPromptDueDate {
        case 0: "not scheduled"
        case .greatestFiniteMagnitude: "never (rated)"
        default: Date(timeIntervalSince1970: ratingPromptDueDate).formatted(date: .abbreviated, time: .shortened)
        }
    }

    private var microphone: String {
        switch AVAudioApplication.shared.recordPermission {
        case .granted: "granted"
        case .denied: "denied"
        default: "not asked"
        }
    }

    var body: some View {
        let session = AVAudioSession.sharedInstance()
        List {
            Section {
                DiagnosticRow("Version", "\(Bundle.main.appVersion) (\(Bundle.main.buildNumber))", icon: "info.circle")
                DiagnosticRow("iOS", UIDevice.current.systemVersion, icon: "iphone")
                DiagnosticRow("Language", Locale.current.identifier, icon: "globe")
            } header: {
                Text(verbatim: "App")
            }
            Section {
                DiagnosticRow("Permission", microphone, icon: "mic")
                DiagnosticRow("Input", session.currentRoute.inputs.first?.portName ?? "none", icon: "waveform")
                DiagnosticRow("Sample rate", "\(Int(session.sampleRate)) Hz", icon: "metronome")
                DiagnosticRow("Input gain", session.isInputGainSettable ? "\(Int(session.inputGain * 100)) %" : "fixed", icon: "dial.medium")
            } header: {
                Text(verbatim: "Microphone")
            }
            Section {
                DiagnosticRow("Rating prompt due", ratingPromptDueText, icon: "star")
                Button {
                    ratingPromptDueDate = 1
                } label: {
                    Label { Text(verbatim: "Show rating prompt now") } icon: { Image(systemName: "star.bubble") }
                }
                Button {
                    onboarded = false
                } label: {
                    Label { Text(verbatim: "Show onboarding again") } icon: { Image(systemName: "arrow.counterclockwise") }
                }
            } header: {
                Text(verbatim: "Prompts")
            }
            Section {
                ForEach((UserDefaults.standard.persistentDomain(forName: Bundle.main.bundleIdentifier ?? "") ?? [:])
                    .sorted { $0.key < $1.key }, id: \.key) { key, value in
                    LabeledContent { Text(verbatim: "\(value)") } label: { Text(verbatim: key) }
                }
            } header: {
                Text(verbatim: "App defaults")
            }
        }
        .navigationTitle(Text(verbatim: "Diagnostics"))
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct DiagnosticRow: View {
    let title: String
    let value: String
    let icon: String

    init(_ title: String, _ value: String, icon: String) {
        self.title = title
        self.value = value
        self.icon = icon
    }

    var body: some View {
        LabeledContent {
            Text(verbatim: value)
        } label: {
            Label { Text(verbatim: title) } icon: { Image(systemName: icon) }
        }
    }
}
