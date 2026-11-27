import SwiftUI

/// Sits at the top of Settings while the prompt is due.
struct RatingPromptCard: View {
    @AppStorage(RatingPrompt.dueDateKey) private var dueDate: Double = 0
    @Environment(\.openURL) private var openURL

    var body: some View {
        if RatingPrompt.isDue(dueDate) {
            HStack(spacing: 12) {
                Image(systemName: "star.fill")
                    .foregroundStyle(.yellow)
                    .font(.title2)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Do you like Tuner?")
                        .font(.subheadline.weight(.semibold))
                    Text("A rating in the App Store helps a lot.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer(minLength: 0)
                Button("Rate") {
                    RatingPrompt.rated(&dueDate)
                    openURL(Links.review)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
                Button {
                    withAnimation { RatingPrompt.dismissed(&dueDate) }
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
