import SwiftUI

struct ContentView: View {
    @Environment(Settings.self) private var settings
    @Environment(AppState.self) private var app
    @State private var detector = PitchDetector()
    @State private var inTune = false
    @Environment(\.scenePhase) private var phase
    @Environment(\.openURL) private var openURL

    private var reading: Reading? {
        detector.frequency.map { Pitch.reading(frequency: $0, a4: settings.a4) }
    }

    private var tick: Int? {
        reading.flatMap { abs($0.cents) < 30 ? Int(($0.cents / 5).rounded()) : nil }
    }

    private var theme: Theme { settings.theme }

    var body: some View {
        @Bindable var app = app
        Group {
            if case .onboarding(let page) = app.screen {
                WelcomeView(page: page) {
                    Task {
                        await detector.requestAccess()
                        settings.onboarded = true
                        withAnimation(.smooth) { app.screen = .main }
                    }
                }
                .transition(.opacity)
            } else {
                tunerView
            }
        }
        .preferredColorScheme(theme.scheme)
        .onChange(of: phase == .active && app.screen == .main, initial: true) { _, listening in
            if listening { Task { await detector.start() } } else { detector.stop() }
        }
        .onAppear { RatingPrompt.scheduleFirstPrompt(&settings.ratingPromptDueDate) }
        .onChange(of: settings.inputGain, initial: true) { detector.gain = settings.inputGain }
        .onChange(of: reading, initial: true) {
            inTune = Pitch.inTune(was: inTune, cents: reading?.cents, tolerance: Double(settings.tolerance))
        }
        .sensoryFeedback(.selection, trigger: tick) { _, new in settings.haptics && new != nil && !inTune }
        .sensoryFeedback(.impact(weight: .heavy, intensity: 1), trigger: inTune) { _, new in settings.haptics && new }
        .sheet(isPresented: $app.showsSettings) { SettingsView() }
    }

    private var tunerView: some View {
        GeometryReader { proxy in
            tunerLayout(scale: max(1, min(proxy.size.width / 430, proxy.size.height / 760, 1.8)), width: proxy.size.width)
        }
    }

    private func tunerLayout(scale: CGFloat, width: CGFloat) -> some View {
        ZStack {
            theme.background.ignoresSafeArea()
            if settings.style == .wash {
                ColorWash(cents: reading?.cents).ignoresSafeArea()
            }
            VStack(spacing: 0) {
                HStack {
                    Text(settings.tuning.title)
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(theme.secondary)
                    Spacer()
                    Button { app.screen = .settings } label: {
                        Image(systemName: "slider.horizontal.3")
                            .font(.title3.weight(.medium))
                            .foregroundStyle(theme.primary)
                            .frame(width: 44, height: 44)
                            .background(Circle().fill(theme.primary.opacity(0.08)))
                    }
                    .buttonStyle(Squish())
                    .accessibilityLabel("Settings")
                    .sensoryFeedback(.impact(weight: .light), trigger: app.showsSettings) { _, new in settings.haptics && new }
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)

                if detector.access != .granted {
                    MicBanner(access: detector.access, theme: theme) {
                        Task {
                            await detector.requestAccess()
                            await detector.start()
                        }
                    }
                    .frame(maxWidth: 520)
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .transition(.move(edge: .top).combined(with: .opacity))
                } else if RatingPrompt.isDue(settings.ratingPromptDueDate) {
                    Banner(icon: "star.fill", iconColor: .yellow, title: "Do you like Tuna?",
                           message: "A rating in the App Store helps a lot.", button: "Rate", theme: theme) {
                        RatingPrompt.rated(&settings.ratingPromptDueDate)
                        openURL(Links.review)
                    } onDismiss: {
                        withAnimation(.smooth) { RatingPrompt.dismissed(&settings.ratingPromptDueDate) }
                    }
                    .frame(maxWidth: 520)
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .transition(.move(edge: .top).combined(with: .opacity))
                }

                Spacer()
                VStack(spacing: 36) {
                    if settings.style == .needle {
                        NeedleGauge(cents: reading?.cents, inTune: inTune, theme: theme)
                    }
                    NoteLabel(reading: reading, inTune: inTune, theme: theme, naming: settings.naming, showOctave: settings.showOctave, size: settings.style == .wash ? 160 : 112)
                    if settings.style == .strip {
                        DialStrip(cents: reading?.cents, inTune: inTune, theme: theme)
                    }
                }
                .frame(width: width / scale)
                .scaleEffect(scale)
                Spacer()
            }
            .animation(.smooth, value: detector.access)
        }
    }
}

#Preview {
    previewContent()
}

// Outside `#Preview`, because macro expansions can't see the init `@ObservableDefaults` generates.
private func previewContent() -> some View {
    ContentView()
        .environment(Settings())
        .environment(AppState(onboarded: true))
}
