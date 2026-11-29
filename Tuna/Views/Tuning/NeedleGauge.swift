import SwiftUI

/// Shared by the needle and the dial so both move with the same weight.
let needleSpring = Animation.interpolatingSpring(stiffness: 170, damping: 16)

/// Classic tuner needle: ±50¢ across ±50°.
struct NeedleGauge: View {
    let cents: Double?
    let inTune: Bool
    let theme: Theme

    var body: some View {
        ZStack(alignment: .bottom) {
            Canvas { context, size in
                let pivot = CGPoint(x: size.width / 2, y: size.height - 12)
                for step in -10...10 {
                    let angle = (Double(step) * 5 - 90) * .pi / 180
                    let major = step % 5 == 0
                    var tick = Path()
                    tick.move(to: CGPoint(x: pivot.x + (major ? 118 : 128) * cos(angle), y: pivot.y + (major ? 118 : 128) * sin(angle)))
                    tick.addLine(to: CGPoint(x: pivot.x + 140 * cos(angle), y: pivot.y + 140 * sin(angle)))
                    let color = step == 0 ? (inTune ? theme.inTune : theme.primary) : theme.secondary.opacity(major ? 0.9 : 0.45)
                    context.stroke(tick, with: .color(color), style: StrokeStyle(lineWidth: major ? 3 : 2, lineCap: .round))
                }
            }
            Capsule()
                .fill(inTune ? theme.inTune : theme.accent)
                .frame(width: 4, height: 128)
                .shadow(color: (inTune ? theme.inTune : theme.accent).opacity(0.5), radius: inTune ? 10 : 4)
                .rotationEffect(.degrees(min(max(cents ?? 0, -50), 50)), anchor: .bottom)
                .padding(.bottom, 12)
                .opacity(cents == nil ? 0.25 : 1)
                .animation(needleSpring, value: cents)
            Circle()
                .fill(theme.primary)
                .frame(width: 16, height: 16)
                .padding(.bottom, 4)
        }
        .frame(width: 300, height: 160)
        .animation(.snappy, value: inTune)
        .accessibilityHidden(true)
    }
}
