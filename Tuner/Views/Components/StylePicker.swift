import SwiftUI

/// The three display styles as small previews, drawn with the real views in the current theme.
struct StylePicker: View {
    @Binding var selection: DisplayStyle
    let theme: Theme

    var body: some View {
        HStack(spacing: 12) {
            ForEach(DisplayStyle.allCases) { style in
                let selected = selection == style
                Button { selection = style } label: {
                    VStack(spacing: 8) {
                        // The dial's ruler is drawn far wider than the tile; clipping hides it but it would still
                        // catch taps meant for the neighbouring tile, so the previews take no touches at all.
                        preview(style)
                            .allowsHitTesting(false)
                            .frame(maxWidth: .infinity)
                            .frame(height: 64)
                            .background(theme.background)
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(selected ? theme.accent : theme.secondary.opacity(0.3), lineWidth: selected ? 2.5 : 1))
                        Text(style.title)
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(selected ? theme.accent : theme.secondary)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(Squish())
                .accessibilityLabel(style.title)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .animation(.snappy, value: selection)
    }

    @ViewBuilder
    private func preview(_ style: DisplayStyle) -> some View {
        switch style {
        case .needle:
            NeedleGauge(cents: 12, inTune: false, theme: theme)
                .scaleEffect(0.32)
                .frame(width: 96, height: 52)
        case .strip:
            DialStrip(cents: 12, inTune: false, theme: theme)
                .frame(width: 300)
                .scaleEffect(0.32)
                .frame(width: 96, height: 32)
        case .wash:
            ZStack {
                ColorWash(cents: 30)
                Text(verbatim: "A")
                    .font(.system(size: 30, weight: .semibold, design: .rounded))
                    .foregroundStyle(theme.primary)
            }
        }
    }
}
