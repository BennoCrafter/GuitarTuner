import AVFoundation
import Observation

/// Listens to the microphone and publishes the smoothed pitch.
@Observable final class Tuner {
    enum Access { case unknown, granted, denied }

    private(set) var access = Access.unknown
    /// Smoothed fundamental in Hz; nil while nothing is playing.
    private(set) var frequency: Double?

    @ObservationIgnored private let engine = AVAudioEngine()
    @ObservationIgnored private var recent: [Double] = []
    @ObservationIgnored private var lastHeard = Date.distantPast
    /// Whether the app wants the mic on; a `stop()` during the async setup in `start()` wins.
    @ObservationIgnored private var listening = false
    /// Input gain from Settings, 0.1–1; applied on the next `start()`.
    @ObservationIgnored var gain = 1.0

    init() {
        refreshAccess()
        // The engine stops itself when the route changes (headphones, AirPods); start it again on the new input.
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

    /// Starts listening if the microphone is allowed; asking is up to the onboarding and the banner.
    func start() async {
        listening = true
        refreshAccess()
        guard access == .granted, !engine.isRunning else { return }
        let input = engine.inputNode
        do {
            // Session calls can block for a while, so they stay off the main thread.
            let gain = gain
            let hardwareGain = try await Task.detached { try Self.configureSession(gain: gain) }.value
            // Without hardware gain (some inputs), the same setting moves how quiet a string may be instead.
            let minLevel = hardwareGain ? 0.002 : Float(0.002 / gain)
            guard listening, !engine.isRunning else { return }
            // installTap raises an uncatchable exception on a second tap or a 0 Hz format (seen right after launch).
            input.removeTap(onBus: 0)
            let format = input.outputFormat(forBus: 0)
            guard format.sampleRate > 0, format.channelCount > 0 else {
                print("Tuner: no usable microphone input yet")
                return
            }
            input.installTap(onBus: 0, bufferSize: 4096, format: format,
                             block: Self.tap(minLevel: minLevel) { f in Task { @MainActor in self.receive(f) } })
            try engine.start()
        } catch {
            input.removeTap(onBus: 0)
            print("Tuner: audio failed to start: \(error)")
        }
    }

    func stop() {
        listening = false
        // Touching inputNode before the user answered pops the mic prompt on device; only the onboarding button may ask.
        if access == .granted {
            engine.inputNode.removeTap(onBus: 0)
            engine.stop()
        }
        frequency = nil
        recent.removeAll()
    }

    private func receive(_ detected: Double?) {
        guard let detected else {
            // Hold the last note briefly so the display doesn't flicker as a string decays.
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

    /// Returns whether the input took the gain.
    nonisolated private static func configureSession(gain: Double) throws -> Bool {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.record, mode: .measurement)
        // iOS mutes haptics while recording unless told otherwise, and the tuner's feel depends on them.
        try session.setAllowHapticsAndSystemSoundsDuringRecording(true)
        try session.setActive(true)
        // Measurement mode skips the automatic gain, so the hardware gain comes from Settings where the device allows it.
        guard session.isInputGainSettable else { return false }
        try session.setInputGain(Float(gain))
        return true
    }

    /// Built outside the main actor: the block runs on the audio thread.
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

/// The latest 4096 samples, enough for low D. Only touched from the audio thread.
nonisolated private final class Window: @unchecked Sendable {
    static let size = 4096
    private(set) var samples: [Float] = []

    func append(_ new: UnsafeBufferPointer<Float>) {
        samples = Array((samples + new).suffix(Self.size))
    }
}
