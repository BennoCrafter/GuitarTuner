import SwiftUI

struct WelcomeView: View {
    let theme: Theme
    let onContinue: () -> Void
    @AppStorage("style") private var style = DisplayStyle.preferred
    @AppStorage("tuning") private var tuning = Tuning.standard

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            Image("Logo")
                .resizable()
                .frame(width: 104, height: 104)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .shadow(color: theme.accent.opacity(0.35), radius: 24, y: 10)
                .accessibilityHidden(true)
            Text(verbatim: "Tuner")
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .padding(.top, 24)
            Text("Tune your guitar in seconds.")
                .foregroundStyle(theme.secondary)
                .padding(.top, 6)
            Spacer()

            VStack(alignment: .leading, spacing: 10) {
                Text("Look")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.secondary)
                StylePicker(selection: $style, theme: theme)
            }
            HStack {
                Text("Tuning")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(theme.secondary)
                Spacer()
                Picker("Tuning", selection: $tuning) {
                    ForEach(Tuning.allCases) { Text($0.title).tag($0) }
                }
                .tint(theme.accent)
            }
            .padding(.leading, 16)
            .padding(.vertical, 4)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(theme.primary.opacity(0.06)))
            .padding(.top, 24)

            Button(action: onContinue) {
                Text("Allow Microphone")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Capsule().fill(theme.accent))
                    .foregroundStyle(theme.background)
            }
            .buttonStyle(Squish())
            .padding(.top, 32)
        }
        .padding(.horizontal, 28)
        .padding(.bottom, 16)
        .frame(maxWidth: 480)
        .frame(maxWidth: .infinity)
        .foregroundStyle(theme.primary)
        .background(theme.background.ignoresSafeArea())
    }
}
