import SwiftUI

struct Banner: View {
    let icon: String
    let iconColor: Color
    let title: LocalizedStringKey
    let message: LocalizedStringKey
    let button: LocalizedStringKey
    let theme: Theme
    let action: () -> Void
    var onDismiss: (() -> Void)?

    var body: some View {
        ViewThatFits(in: .horizontal) {
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 10) {
                    heading.fixedSize()
                    Spacer(minLength: 8)
                    actions
                }
                messageText
            }
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top) {
                    heading
                    Spacer(minLength: 8)
                    dismissButton
                }
                messageText
                actionButton
            }
        }
        .foregroundStyle(theme.primary)
        .padding(14)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(theme.primary.opacity(0.08)))
    }

    private var heading: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(iconColor)
                .accessibilityHidden(true)
            Text(title)
                .font(.subheadline.weight(.semibold))
        }
    }

    private var messageText: some View {
        Text(message)
            .font(.footnote)
            .foregroundStyle(theme.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var actions: some View {
        HStack(spacing: 10) {
            actionButton
            dismissButton
        }
    }

    private var actionButton: some View {
        Button(action: action) {
            Text(button)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Capsule().fill(theme.accent))
                .foregroundStyle(theme.background)
        }
        .buttonStyle(Squish())
    }

    @ViewBuilder
    private var dismissButton: some View {
        if let onDismiss {
            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(theme.secondary)
                    .frame(width: 28, height: 28)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Dismiss")
        }
    }
}
