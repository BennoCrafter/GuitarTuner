import SwiftUI

/// Full-screen tint from red (far off) to green (in tune).
struct ColorWash: View {
    let cents: Double?

    var body: some View {
        let closeness = 1 - min(abs(cents ?? 50), 50) / 50
        Color(hue: 0.33 * closeness, saturation: 0.8, brightness: 0.9)
            .opacity(cents == nil ? 0 : 0.45)
            .animation(.easeOut(duration: 0.35), value: cents)
    }
}
