import SwiftUI

struct NoteLabel: View {
    let reading: Reading?
    let inTune: Bool
    let theme: Theme
    let naming: NoteNaming
    let showOctave: Bool
    let size: CGFloat

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 20) {
                arrow("chevron.right", lit: direction == .up)
                HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(reading.map { naming.name(ofMidi: $0.midi) } ?? "–")
                    .font(.system(size: size, weight: .semibold, design: .rounded))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .foregroundStyle(inTune ? theme.inTune : theme.primary)
                    .opacity(reading == nil ? 0.2 : 1)
                if showOctave, let reading {
                    Text(verbatim: "\(naming.octave(ofMidi: reading.midi))")
                        .font(.system(size: size * 0.24, weight: .medium, design: .rounded))
                        .foregroundStyle(theme.secondary)
                }
                }
                .contentTransition(.interpolate)
                arrow("chevron.left", lit: direction == .down)
            }
            Text(caption)
                .font(.title3.weight(.medium).monospacedDigit())
                .foregroundStyle(inTune ? theme.inTune : theme.secondary)
                .contentTransition(.numericText())
        }
        .animation(.snappy, value: reading?.midi)
        .animation(.snappy, value: inTune)
        .animation(.snappy, value: direction)
        .accessibilityElement(children: .combine)
    }

    private enum Direction { case up, down }

    /// Which way to turn the peg: flat strings go up, sharp ones down.
    private var direction: Direction? {
        guard let reading, !inTune else { return nil }
        return reading.cents < 0 ? .up : .down
    }

    private func arrow(_ symbol: String, lit: Bool) -> some View {
        Image(systemName: symbol)
            .font(.system(size: size * 0.3, weight: .bold, design: .rounded))
            .foregroundStyle(lit ? theme.accent : theme.secondary.opacity(0.2))
            .scaleEffect(lit ? 1.15 : 1)
            .accessibilityHidden(true)
    }

    private var caption: String {
        guard let reading else { return String(localized: "Play a string") }
        if inTune { return String(localized: "In tune") }
        let cents = Int(reading.cents.rounded())
        let amount = cents > 0 ? "+\(cents)¢" : "\(cents)¢"
        return direction == .up ? String(localized: "\(amount) · tune up") : String(localized: "\(amount) · tune down")
    }
}
