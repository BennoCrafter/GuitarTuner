import SwiftUI

/// Shown above the tuner while the microphone is off.
struct MicBanner: View {
    let access: PitchDetector.Access
    let theme: Theme
    let onAllow: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "mic.slash.fill")
                .font(.title3)
                .foregroundStyle(theme.accent)
            VStack(alignment: .leading, spacing: 2) {
                Text("Microphone is off")
                    .font(.subheadline.weight(.semibold))
                Text("Tuna needs it to hear your guitar.")
                    .font(.footnote)
                    .foregroundStyle(theme.secondary)
            }
            Spacer(minLength: 8)
            Button {
                if access == .denied {
                    #if targetEnvironment(macCatalyst)
                        // The Mac keeps microphone access in System Settings, not in an app settings page.
                        openURL(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone")!)
                    #else
                        openURL(URL(string: UIApplication.openSettingsURLString)!)
                    #endif
                } else {
                    onAllow()
                }
            } label: {
                Group {
                    if access == .denied { Text("Settings") } else { Text("Allow") }
                }
                .font(.subheadline.weight(.semibold))
                // "Einstellungen" must stay one word; the message beside it wraps instead.
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(theme.accent))
                .foregroundStyle(theme.background)
            }
            .buttonStyle(Squish())
        }
        .foregroundStyle(theme.primary)
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(theme.primary.opacity(0.08)))
    }
}
