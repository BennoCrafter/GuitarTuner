import SwiftUI

/// A horizontal dial that slides under a fixed marker, like an analog radio.
struct DialStrip: View {
    let cents: Double?
    let inTune: Bool
    let theme: Theme
    private let pointsPerCent: CGFloat = 4

    var body: some View {
        // The wide canvas lives in an overlay so it never widens the layout.
        Color.clear.overlay {
            Canvas { context, size in
                let mid = size.width / 2
                for value in stride(from: -100, through: 100, by: 5) {
                    let x = mid + CGFloat(value) * pointsPerCent
                    let major = value % 25 == 0
                    var tick = Path()
                    tick.move(to: CGPoint(x: x, y: 30))
                    tick.addLine(to: CGPoint(x: x, y: major ? 62 : 50))
                    context.stroke(tick, with: .color(value == 0 ? theme.inTune : theme.secondary.opacity(major ? 0.9 : 0.45)),
                                   style: StrokeStyle(lineWidth: major ? 3 : 2, lineCap: .round))
                    if major {
                        context.draw(Text(verbatim: value > 0 ? "+\(value)" : "\(value)")
                            .font(.caption.monospacedDigit()).foregroundStyle(theme.secondary), at: CGPoint(x: x, y: 80))
                    }
                }
            }
            .frame(width: 200 * pointsPerCent + 80, height: 96)
            .offset(x: -CGFloat(min(max(cents ?? 0, -60), 60)) * pointsPerCent)
            .animation(needleSpring, value: cents)
        }
        .overlay {
            Capsule()
                .fill(inTune ? theme.inTune : theme.accent)
                .frame(width: 4, height: 64)
                .shadow(color: (inTune ? theme.inTune : theme.accent).opacity(0.6), radius: inTune ? 12 : 4)
                .offset(y: -8)
                .opacity(cents == nil ? 0.25 : 1)
                .animation(.snappy, value: inTune)
        }
        .frame(height: 96)
        .clipped()
        .mask(LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.3),
                                     .init(color: .black, location: 0.7), .init(color: .clear, location: 1)],
                             startPoint: .leading, endPoint: .trailing))
        .accessibilityHidden(true)
    }
}
