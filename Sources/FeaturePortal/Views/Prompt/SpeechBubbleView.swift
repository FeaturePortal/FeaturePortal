import SwiftUI

struct SpeechBubbleView: View {
    let message: String
    let ctaText: String
    let onTap: () -> Void
    let onClose: () -> Void
    let onDontShowAgain: (() -> Void)?
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    #if os(macOS)
    private let controlHeight: CGFloat = 32
    #else
    private let controlHeight: CGFloat = 44
    #endif

    var body: some View {
        ViewThatFits(in: .vertical) {
            cardContent.fixedSize(horizontal: false, vertical: true)
            ScrollView { cardContent }
        }
        .lineLimit(nil)
        .frame(maxWidth: 344)
        .background(Color.featurePortalCardBackground, in: .rect(cornerRadius: 22))
        .overlay {
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(Color.featurePortalBorder, lineWidth: 1)
        }
        .shadow(color: .black.opacity(0.13), radius: 14, y: 5)
        .accessibilityElement(children: .contain)
        .accessibilityAction(.escape, onClose)
    }

    private var cardContent: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: 12) {
                launcher
                if dynamicTypeSize.isAccessibilitySize {
                    Spacer(minLength: 0)
                } else {
                    headline.padding(.top, 4)
                }

                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color.featurePortalMutedInk)
                        .padding(6)
                        .background(.secondary.opacity(0.09), in: Circle())
                        .frame(minWidth: controlHeight, minHeight: controlHeight, alignment: .topTrailing)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Dismiss prompt")
                .help("Dismiss prompt")
            }
            .padding([.horizontal, .top], 16)
            if dynamicTypeSize.isAccessibilitySize {
                headline.padding([.horizontal, .top], 16)
            }

            Button(action: onTap) {
                HStack(spacing: 12) {
                    Text(ctaText)
                        .font(.subheadline.weight(.semibold))
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                    Image(systemName: "arrow.forward")
                        .font(.subheadline.weight(.semibold))
                        .accessibilityHidden(true)
                }
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .frame(minHeight: controlHeight)
                .foregroundStyle(.white)
                .background(Color.featurePortalActionFill, in: .rect(cornerRadius: 12))
            }
            .buttonStyle(.plain)
            .padding(.top, 12)
            .padding(.horizontal, 16)
            .padding(.bottom, onDontShowAgain == nil ? 16 : 0)

            if let onDontShowAgain {
                Button(action: onDontShowAgain) {
                    Text("Don't show again")
                        .font(.footnote)
                        .foregroundStyle(Color.featurePortalMutedInk)
                        .frame(maxWidth: .infinity, minHeight: controlHeight)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 16)
            }
        }
    }

    private var headline: some View {
        Text(message)
            .font(.headline)
            .foregroundStyle(.primary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }

    private var launcher: some View {
        FeaturePortal.LauncherButton(action: onTap)
            .simultaneousGesture(
                DragGesture(minimumDistance: 16)
                    .onEnded { drag in
                        if drag.translation.height > 48,
                           drag.translation.height > abs(drag.translation.width) {
                            onClose()
                        }
                    }
            )
    }
}
