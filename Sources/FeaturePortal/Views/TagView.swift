import SwiftUI

struct TagView: View {
    let tag: Tag
    var size: TagSize = .medium

    var body: some View {
        HStack(spacing: 5) {
            Circle()
                .fill(tag.color.color)
                .frame(width: 5, height: 5)
                .accessibilityHidden(true)

            Text(tag.name)
                .font(size.font)
                .foregroundStyle(Color.featurePortalMutedInk)
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }

    enum TagSize {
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

#Preview("Tag Sizes") {
    VStack(spacing: 16) {
        TagView(tag: Tag(name: "Feature", color: .blue), size: .small)
        TagView(tag: Tag(name: "Feature", color: .blue), size: .medium)
        TagView(tag: Tag(name: "Feature", color: .blue), size: .large)
    }
    .padding()
}

#Preview("Tag Colors") {
    VStack(spacing: 12) {
        TagView(tag: Tag(name: "UI", color: .blue))
        TagView(tag: Tag(name: "Bug", color: .red))
        TagView(tag: Tag(name: "Enhancement", color: .green))
        TagView(tag: Tag(name: "Feature", color: .purple))
        TagView(tag: Tag(name: "Export", color: .orange))
    }
    .padding()
}
