import Accelerate
import Foundation

/// A detected note: the nearest (or locked) note and how far off it the string is.
nonisolated struct Reading: Equatable {
    let midi: Int
    let cents: Double
}

/// Pitch detection (YIN) and note math. Pure, so it runs on the audio thread and in Tools/PitchCheck.
nonisolated enum Pitch {
    /// Fundamental frequency of `samples` in Hz, or nil for silence and noise.
    static func detect(_ samples: [Float], sampleRate: Double, minLevel: Float = 0.002,
                       minFrequency: Double = 50, maxFrequency: Double = 1200) -> Double? {
        var rms: Float = 0
        vDSP_rmsqv(samples, 1, &rms, vDSP_Length(samples.count))
        // The default is low enough for a softly picked string; YIN's threshold below still rejects room noise.
        guard rms > minLevel else { return nil }
        let window = samples.count / 2
        let tauMin = max(2, Int(sampleRate / maxFrequency))
        let tauMax = min(window - 1, Int(sampleRate / minFrequency))
        guard tauMax > tauMin + 2 else { return nil }

        // Cumulative mean normalised difference (YIN steps 2–3).
        var cmnd = [Float](repeating: 1, count: tauMax + 1)
        var running: Float = 0
        samples.withUnsafeBufferPointer { x in
            for tau in 1...tauMax {
                var d: Float = 0
                vDSP_distancesq(x.baseAddress!, 1, x.baseAddress! + tau, 1, &d, vDSP_Length(window))
                running += d
                cmnd[tau] = running > 0 ? d * Float(tau) / running : 1
            }
        }
        // First dip under the threshold, walked down to its local minimum (YIN step 4).
        guard var tau = (tauMin..<tauMax).first(where: { cmnd[$0] < 0.15 }) else { return nil }
        while tau + 1 < tauMax, cmnd[tau + 1] < cmnd[tau] { tau += 1 }
        // Parabolic interpolation for sub-sample accuracy (YIN step 5).
        let (a, b, c) = (cmnd[tau - 1], cmnd[tau], cmnd[tau + 1])
        let denominator = a - 2 * b + c
        let shift = denominator != 0 ? Double(0.5 * (a - c) / denominator) : 0
        return sampleRate / (Double(tau) + shift)
    }

    /// Nearest note to `frequency`.
    static func reading(frequency: Double, a4: Double) -> Reading {
        let midi = 69 + 12 * log2(frequency / a4)
        let note = Int(midi.rounded())
        return Reading(midi: note, cents: (midi - Double(note)) * 100)
    }

    /// Scientific octave number (A4 = 440 Hz).
    static func octave(ofMidi midi: Int) -> Int { midi / 12 - 1 }

    /// Enter "in tune" at `tolerance`, leave only past 1.6× it, so the thump doesn't stutter at the edge.
    static func inTune(was: Bool, cents: Double?, tolerance: Double) -> Bool {
        guard let cents else { return false }
        return abs(cents) <= (was ? tolerance * 1.6 : tolerance)
    }
}
