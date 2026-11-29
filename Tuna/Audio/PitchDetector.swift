import AVFoundation
import Observation

/// Listens to the microphone and publishes the pitch of the string being played.
///
/// How it works:
/// 1. A tap on the input node hands over audio buffers on the audio thread.
/// 2. `Window` keeps the latest 4096 samples (~90 ms at 44.1 kHz), long enough to hold
///    a few periods of low D (73 Hz).
/// 3. `Pitch.detect` runs YIN on that window: it compares the signal with delayed copies
///    of itself, and the smallest delay where both line up is one period. Frequency is
///    `sampleRate / period`. Quiet or noisy windows return nil.
/// 4. On the main actor, the median of the last three readings hides single-window glitches
///    (mostly octave jumps on the attack), and the last note is held for 0.8 s of silence
///    so the display doesn't flicker as the string decays.
@Observable final class PitchDetector {
    enum Access { case unknown, granted, denied }

    private(set) var access = Access.unknown
    /// Smoothed frequency in Hz; nil while nothing is playing.
    private(set) var frequency: Double?

    @ObservationIgnored private let engine = AVAudioEngine()
    @ObservationIgnored private var recent: [Double] = []
    @ObservationIgnored private var lastHeard = Date.distantPast
    /// Lets a `stop()` that arrives during the async setup in `start()` win.
    @ObservationIgnored private var listening = false
    /// Input gain from Settings, 0.1–1; applied on the next `start()`.
    @ObservationIgnored var gain = 1.0
    /// A fixed frequency instead of the microphone, for the screenshot UI test (`-demoFrequency 110`).
    @ObservationIgnored private let demo = UserDefaults.standard.double(forKey: "demoFrequency")

    init() {
        if demo > 0 {
            access = .granted
            frequency = demo
            return
        }
        refreshAccess()
        // The engine stops itself when the input changes (headphones, AirPods), so restart on the new one.
        NotificationCenter.default.addObserver(forName: .AVAudioEngineConfigurationChange, object: engine, queue: .main) { _ in
            Task { @MainActor in
                self.stop()
                await self.start()
            }
        }
    }

    func requestAccess() async {
        _ = await AVAudioApplication.requestRecordPermission()
        refreshAccess()
    }

    private func refreshAccess() {
        access = switch AVAudioApplication.shared.recordPermission {
        case .granted: .granted
        case .denied: .denied
        default: .unknown
        }
    }

    /// Starts listening if the microphone is allowed. Asking is left to the onboarding and the banner.
    func start() async {
        guard demo == 0 else { return }
        listening = true
        refreshAccess()
        guard access == .granted, !engine.isRunning else { return }
        let input = engine.inputNode
        do {
            // Session calls can block, so keep them off the main thread.
            let gain = gain
            let hardwareGain = try await Task.detached { try Self.configureSession(gain: gain) }.value
            // Inputs without hardware gain get the setting as a lower silence threshold instead.
            let minLevel = hardwareGain ? 0.002 : Float(0.002 / gain)
            guard listening, !engine.isRunning else { return }
            // installTap throws an uncatchable exception on a second tap or a 0 Hz format (seen right after launch).
            input.removeTap(onBus: 0)
            let format = input.outputFormat(forBus: 0)
            guard format.sampleRate > 0, format.channelCount > 0 else {
                print("PitchDetector: no usable microphone input yet")
                return
            }
            input.installTap(onBus: 0, bufferSize: 4096, format: format,
                             block: Self.tap(minLevel: minLevel) { f in Task { @MainActor in self.receive(f) } })
            try engine.start()
        } catch {
            input.removeTap(onBus: 0)
            print("PitchDetector: audio failed to start: \(error)")
        }
    }

    func stop() {
        guard demo == 0 else { return }
        listening = false
        // On device, touching inputNode before the user has answered shows the mic prompt.
        if access == .granted {
            engine.inputNode.removeTap(onBus: 0)
            engine.stop()
        }
        frequency = nil
        recent.removeAll()
    }

    private func receive(_ detected: Double?) {
        guard let detected else {
            if Date().timeIntervalSince(lastHeard) > 0.8 {
                frequency = nil
                recent.removeAll()
            }
            return
        }
        lastHeard = Date()
        recent = Array((recent + [detected]).suffix(3))
        frequency = recent.sorted()[recent.count / 2]
    }

    /// Returns whether the input accepted the gain.
    nonisolated private static func configureSession(gain: Double) throws -> Bool {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.record, mode: .measurement)
        // iOS mutes haptics while recording unless asked not to, and the in-tune thump is a haptic.
        try session.setAllowHapticsAndSystemSoundsDuringRecording(true)
        try session.setActive(true)
        // Measurement mode turns off automatic gain, so the level comes from Settings where the device allows it.
        guard session.isInputGainSettable else { return false }
        try session.setInputGain(Float(gain))
        return true
    }

    /// Built outside the main actor because the block runs on the audio thread.
    nonisolated private static func tap(minLevel: Float, _ onPitch: @escaping @Sendable (Double?) -> Void) -> AVAudioNodeTapBlock {
        let window = Window()
        return { buffer, _ in
            guard let channel = buffer.floatChannelData?[0] else { return }
            window.append(UnsafeBufferPointer(start: channel, count: Int(buffer.frameLength)))
            guard window.samples.count == Window.size else { return }
            onPitch(Pitch.detect(window.samples, sampleRate: buffer.format.sampleRate, minLevel: minLevel))
        }
    }
}

/// The latest 4096 samples. Only touched from the audio thread.
nonisolated private final class Window: @unchecked Sendable {
    static let size = 4096
    private(set) var samples: [Float] = []

    func append(_ new: UnsafeBufferPointer<Float>) {
        samples = Array((samples + new).suffix(Self.size))
    }
}
