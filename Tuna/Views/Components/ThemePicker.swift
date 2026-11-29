import SwiftUI

/// Every theme as a swatch: its background with an accent dot.
struct ThemePicker: View {
    @Binding var selection: Theme

    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 72), spacing: 12)], spacing: 14) {
            ForEach(Theme.allCases) { theme in
                let selected = selection == theme
                Button { selection = theme } label: {
                    VStack(spacing: 6) {
                        swatch(theme)
                            .frame(height: 52)
                            .overlay(Circle().fill(theme.accent).frame(width: 14, height: 14))
                            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                            .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(selected ? selection.accent : selection.secondary.opacity(0.3), lineWidth: selected ? 2.5 : 1))
                        Text(theme.title)
                            .font(.footnote.weight(.medium))
                            .foregroundStyle(selected ? selection.accent : selection.secondary)
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(Squish())
                .accessibilityLabel(theme.title)
                .accessibilityAddTraits(selected ? .isSelected : [])
            }
        }
        .animation(.snappy, value: selection)
    }

    @ViewBuilder
    private func swatch(_ theme: Theme) -> some View {
        if theme == .system {
            // Follows light and dark mode, so show both halves.
            HStack(spacing: 0) {
                Color(hex: 0xF5F3EE)
                Color(hex: 0x0B0E14)
            }
        } else {
            theme.background
        }
    }
}
