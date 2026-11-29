import SwiftUI

/// Sits at the top of Settings while the prompt is due.
struct RatingPromptCard: View {
    @Environment(Settings.self) private var settings
    @Environment(\.openURL) private var openURL

    var body: some View {
        if RatingPrompt.isDue(settings.ratingPromptDueDate) {
            HStack(spacing: 12) {
                Image(systemName: "star.fill")
                    .foregroundStyle(.yellow)
                    .font(.title2)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Do you like Tuna?")
                        .font(.subheadline.weight(.semibold))
                    Text("A rating in the App Store helps a lot.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                Button("Rate") {
                    RatingPrompt.rated(&settings.ratingPromptDueDate)
                    openURL(Links.review)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
                Button {
                    withAnimation { RatingPrompt.dismissed(&settings.ratingPromptDueDate) }
                } label: {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Dismiss")
                }
                .buttonStyle(.plain)
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color(uiColor: .secondarySystemGroupedBackground)))
        }
    }
}
