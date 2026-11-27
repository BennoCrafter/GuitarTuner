import SwiftUI

struct ContentView: View {
    @AppStorage("style") private var style = DisplayStyle.preferred
    @AppStorage("theme") private var theme = Theme.midnight
    @AppStorage("tuning") private var tuning = Tuning.standard
    @AppStorage("a4") private var a4 = 440.0
    @AppStorage("haptics") private var haptics = true
    @AppStorage("tolerance") private var tolerance = 5
    @AppStorage("naming") private var naming = NoteNaming.preferred
    @AppStorage("showOctave") private var showOctave = true
    @AppStorage("onboarded") private var onboarded = false
    @AppStorage("inputGain") private var inputGain = 1.0
    @AppStorage(RatingPrompt.dueDateKey) private var ratingPromptDueDate: Double = 0

    @State private var tuner = Tuner()
    @State private var inTune = false
    @State private var showSettings = false
    @Environment(\.scenePhase) private var phase

    private var reading: Reading? {
        tuner.frequency.map { Pitch.reading(frequency: $0, a4: a4) }
    }

    /// Approach ticks: one haptic step per 5¢ inside ±30¢.
    private var tick: Int? {
        reading.flatMap { abs($0.cents) < 30 ? Int(($0.cents / 5).rounded()) : nil }
    }


    var body: some View {
        Group {
            if onboarded {
                tunerView
            } else {
                WelcomeView(theme: theme) {
                    Task {
                        await tuner.requestAccess()
                        await tuner.start()
                        withAnimation(.smooth) { onboarded = true }
                    }
                }
                .transition(.opacity)
            }
        }
        .preferredColorScheme(theme.scheme)
        .onChange(of: phase == .active && !showSettings, initial: true) { _, listening in
            if listening { Task { await tuner.start() } } else { tuner.stop() }
        }
        .onAppear { RatingPrompt.scheduleFirstPrompt(&ratingPromptDueDate) }
        .onChange(of: inputGain, initial: true) { tuner.gain = inputGain }
        .onChange(of: reading) {
            inTune = Pitch.inTune(was: inTune, cents: reading?.cents, tolerance: Double(tolerance))
        }
        .sensoryFeedback(.selection, trigger: tick) { _, new in haptics && new != nil && !inTune }
        .sensoryFeedback(.impact(weight: .heavy, intensity: 1), trigger: inTune) { _, new in haptics && new }
        .sheet(isPresented: $showSettings) { SettingsView() }
    }

    private var tunerView: some View {
        GeometryReader { proxy in
            tunerLayout(scale: max(1, min(proxy.size.width / 430, proxy.size.height / 760, 1.8)), width: proxy.size.width)
        }
    }

    /// On iPad and Mac the tuner is laid out at phone width and scaled up, so it keeps its proportions.
    private func tunerLayout(scale: CGFloat, width: CGFloat) -> some View {
        ZStack {
            theme.background.ignoresSafeArea()
            if style == .wash {
                ColorWash(cents: reading?.cents).ignoresSafeArea()
            }
            VStack(spacing: 0) {
                HStack {
                    Text(tuning.title)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(theme.secondary)
                    Spacer()
                    Button { showSettings = true } label: {
                        Image(systemName: "slider.horizontal.3")
                            .font(.title3.weight(.medium))
                            .foregroundStyle(theme.primary)
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(theme.primary.opacity(0.08)))
                    }
                    .buttonStyle(Squish())
                    .accessibilityLabel("Settings")
                    .sensoryFeedback(.impact(weight: .light), trigger: showSettings) { _, new in haptics && new }
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)

                if tuner.access != .granted {
                    MicBanner(access: tuner.access, theme: theme) {
                        Task {
                            await tuner.requestAccess()
                            await tuner.start()
                        }
                    }
                    .frame(maxWidth: 520)
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }

                Spacer()
                VStack(spacing: 36) {
                    if style == .needle {
                        NeedleGauge(cents: reading?.cents, inTune: inTune, theme: theme)
                    }
                    NoteLabel(reading: reading, inTune: inTune, theme: theme, naming: naming, showOctave: showOctave, size: style == .wash ? 160 : 112)
                    if style == .strip {
                        DialStrip(cents: reading?.cents, inTune: inTune, theme: theme)
                    }
                }
                .frame(width: width / scale)
                .scaleEffect(scale)
                Spacer()
            }
            .animation(.smooth, value: tuner.access)
        }
    }
}

#Preview {
    ContentView()
}
