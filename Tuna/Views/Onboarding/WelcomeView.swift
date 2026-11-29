import SwiftUI

/// Two pages side by side that slide: look and tuning first, then the theme with a live preview.
struct WelcomeView: View {
    let page: Int
    let onFinish: () -> Void
    @Environment(Settings.self) private var settings
    @Environment(AppState.self) private var app

    private var theme: Theme { settings.theme }

    var body: some View {
        GeometryReader { proxy in
            HStack(spacing: 0) {
                lookPage
                    .frame(width: proxy.size.width)
                    .accessibilityHidden(page != 0)
                themePage
                    .frame(width: proxy.size.width)
                    .accessibilityHidden(page != 1)
            }
            .offset(x: -CGFloat(page) * proxy.size.width)
        }
        .clipped()
        .foregroundStyle(theme.primary)
        .background(theme.background.ignoresSafeArea())
        .animation(.smooth, value: page)
        .animation(.smooth, value: theme)
    }

    private var lookPage: some View {
        @Bindable var settings = settings
        return VStack(spacing: 0) {
            Spacer()
            Image("Logo")
                .resizable()
                .frame(width: 104, height: 104)
                .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                .shadow(color: theme.accent.opacity(0.35), radius: 24, y: 10)
                .accessibilityHidden(true)
            Text(verbatim: "Tuna")
                .font(.custom("Fredoka-Bold", size: 48))
                .padding(.top, 24)
            Text("Tune your guitar in seconds.")
                .foregroundStyle(theme.secondary)
                .padding(.top, 6)

            VStack(alignment: .leading, spacing: 10) {
                sectionTitle("Look")
                StylePicker(selection: $settings.style, theme: theme)
            }
            .padding(.top, 40)
            HStack {
                sectionTitle("Tuning")
                Spacer()
                Picker("Tuning", selection: $settings.tuning) {
                    ForEach(Tuning.allCases) { Text($0.title).tag($0) }
                }
                .tint(theme.accent)
            }
            .padding(.leading, 16)
            .padding(.vertical, 4)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(theme.primary.opacity(0.06)))
            .padding(.top, 24)
            Spacer()

            primaryButton("Continue") { app.screen = .onboarding(page: 1) }
        }
        .modifier(PageLayout())
    }

    private var themePage: some View {
        @Bindable var settings = settings
        return VStack(spacing: 0) {
            Spacer()
            Text("Pick a theme")
                .font(.title.bold())
            Text("You can change it anytime in Settings.")
                .foregroundStyle(theme.secondary)
                .multilineTextAlignment(.center)
                .padding(.top, 6)
            ThemePicker(selection: $settings.theme)
                .padding(.top, 32)
            Spacer()

            HStack(spacing: 12) {
                Button { app.screen = .onboarding(page: 0) } label: {
                    Image(systemName: "chevron.left")
                        .font(.headline)
                        .frame(width: 54, height: 54)
                        .background(Circle().fill(theme.primary.opacity(0.08)))
                }
                .buttonStyle(Squish())
                .accessibilityLabel("Back")
                primaryButton("Allow Microphone", action: onFinish)
            }
        }
        .modifier(PageLayout())
    }

    private func sectionTitle(_ title: LocalizedStringKey) -> some View {
        Text(title)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(theme.secondary)
    }

    private func primaryButton(_ title: LocalizedStringKey, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(Capsule().fill(theme.accent))
                .foregroundStyle(theme.background)
        }
        .buttonStyle(Squish())
    }
}

private struct PageLayout: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 28)
            .padding(.bottom, 16)
            .frame(maxWidth: 480)
            .frame(maxWidth: .infinity)
    }
}
