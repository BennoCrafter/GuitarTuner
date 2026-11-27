// Self-check for Pitch.swift. Usage: swiftc Tuner/Audio/Pitch.swift Tools/PitchCheck/main.swift -o /tmp/pc && /tmp/pc
import Foundation

let rate = 48000.0

/// A guitar-ish tone: a weak fundamental under strong overtones, the classic trap for octave errors.
func pluck(_ f: Double, n: Int = 4096) -> [Float] {
    (0..<n).map { i in
        let t = Double(i) / rate
        return Float(0.15 * sin(2 * .pi * f * t) + 0.4 * sin(4 * .pi * f * t) + 0.25 * sin(6 * .pi * f * t))
    }
}

for f in [73.42, 82.41, 110, 146.83, 196, 246.94, 329.63, 440, 880] {
    guard let got = Pitch.detect(pluck(f), sampleRate: rate) else { preconditionFailure("\(f) Hz: nothing detected") }
    let cents = 1200 * log2(got / f)
    precondition(abs(cents) < 1, "\(f) Hz detected as \(got) Hz (\(cents)¢)")
}
precondition(Pitch.detect([Float](repeating: 0, count: 4096), sampleRate: rate) == nil, "silence")
// A softly picked string (peak ≈ 0.01) must still register.
precondition(Pitch.detect(pluck(110).map { $0 * 0.02 }, sampleRate: rate) != nil, "quiet string")
// Lower input gain raises the level gate, so the same quiet string is ignored.
precondition(Pitch.detect(pluck(110).map { $0 * 0.02 }, sampleRate: rate, minLevel: 0.02) == nil, "gate")
// Drop B's low string.
precondition(abs(1200 * log2(Pitch.detect(pluck(61.74), sampleRate: rate)! / 61.74)) < 1, "B1")

let a = Pitch.reading(frequency: 442, a4: 440)
precondition(a.midi == 69 && abs(a.cents - 7.85) < 0.05, "A4 +7.85¢, got \(a)")
precondition(Pitch.octave(ofMidi: 40) == 2 && Pitch.octave(ofMidi: 60) == 4, "octaves")
precondition(!Pitch.inTune(was: false, cents: 6, tolerance: 5) && Pitch.inTune(was: true, cents: 6, tolerance: 5), "hysteresis")
print("PitchCheck ok")
