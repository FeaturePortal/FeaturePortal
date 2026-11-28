import SwiftUI

extension FeatureStatus {
    var tint: Color {
        switch self {
        case .pending: return .featurePortalMutedInk
        case .approved: return .featurePortalPrimary
        case .inProgress: return .featurePortalOrange
        case .completed: return .featurePortalGreen
        case .rejected: return .featurePortalRed
        }
    }
}

struct StatusBadge: View {
    let status: FeatureStatus
    var size: BadgeSize = .medium

    var body: some View {
        Label {
            Text(status.displayName)
        } icon: {
            Image(systemName: status.icon)
                .accessibilityHidden(true)
        }
        .font(size.font.weight(.semibold))
        .foregroundStyle(status.tint)
        .padding(.horizontal, size == .large ? 10 : 8)
        .padding(.vertical, 4)
        .background(status.tint.opacity(0.10), in: Capsule())
        .accessibilityElement(children: .combine)
    }

    enum BadgeSize {
        case small, medium, large

        var font: Font {
            switch self {
            case .small: return .caption2
            case .medium: return .caption
            case .large: return .subheadline
            }
        }
    }
}

#Preview("Status Badges") {
    VStack(spacing: 16) {
        StatusBadge(status: .pending)
        StatusBadge(status: .approved)
        StatusBadge(status: .inProgress)
        StatusBadge(status: .completed)
        StatusBadge(status: .rejected)
    }
    .padding()
}

#Preview("Badge Sizes") {
    VStack(spacing: 16) {
        StatusBadge(status: .inProgress, size: .small)
        StatusBadge(status: .inProgress, size: .medium)
        StatusBadge(status: .inProgress, size: .large)
    }
    .padding()
}
