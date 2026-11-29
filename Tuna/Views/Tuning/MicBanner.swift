import SwiftUI

/// Shown above the tuner while the microphone is off.
struct MicBanner: View {
    let access: PitchDetector.Access
    let theme: Theme
    let onAllow: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        Banner(icon: "mic.slash.fill", iconColor: theme.accent, title: "Microphone is off",
               message: "Tuna needs it to hear your guitar.", button: access == .denied ? "Settings" : "Allow",
               theme: theme) {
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
        }
    }
}
