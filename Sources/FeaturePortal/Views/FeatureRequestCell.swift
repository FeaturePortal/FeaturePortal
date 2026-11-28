import SwiftUI

struct FeatureRequestCell: View {
    let model: FeaturePortalModel
    let request: FeatureWishResponse
    let onVote: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: .grid(3)) {
            VoteButton(votes: request.upvoteCount, isVoted: request.upvotedByCurrentUser, onVote: onVote)
                .disabled(model.isLoading)
                .accessibilityHint("Vote on \(request.title)")

            NavigationLink {
                FeatureRequestDetailView(model: model, request: request)
            } label: {
                VStack(alignment: .leading, spacing: .grid(2)) {
                    HStack {
                        StatusBadge(status: request.status, size: .small)
                        Spacer(minLength: 4)
                        Image(systemName: "chevron.forward")
                            .font(.caption2.weight(.bold))
                            .foregroundStyle(.tertiary)
                            .accessibilityHidden(true)
                    }

                    Text(request.title)
                        .font(.headline)
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(request.description)
                        .font(.subheadline)
                        .foregroundStyle(Color.featurePortalMutedInk)
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)

                    RequestMetadata(request: request)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .padding(.grid(4))
        .featurePortalCard()
    }
}

/// Keep the complete set of tags available in detail, with a compact preview in each row.
struct RequestMetadata: View {
    let request: FeatureWishResponse

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: .grid(2)) {
                tags
                Spacer(minLength: .grid(1))
                activity
            }
            VStack(alignment: .leading, spacing: .grid(2)) {
                tags
                activity
            }
        }
        .padding(.top, .grid(1))
    }

    @ViewBuilder
    private var tags: some View {
        if let first = request.tags.first {
            HStack(spacing: .grid(1)) {
                TagView(tag: first, size: .small)
                if request.tags.count > 1 {
                    Text("+\(request.tags.count - 1)")
                        .font(.caption2.weight(.medium))
                        .foregroundStyle(Color.featurePortalMutedInk)
                        .accessibilityLabel("\(request.tags.count - 1) more tags")
                }
            }
        }
    }

    private var activity: some View {
        HStack(spacing: .grid(2)) {
            if request.commentCount > 0 {
                Label("\(request.commentCount)", systemImage: "bubble.left")
                    .accessibilityLabel("\(request.commentCount) comments")
            }
            Text(Date(timeIntervalSince1970: request.createdAt), format: .dateTime.month(.abbreviated).day())
        }
        .font(.caption)
        .foregroundStyle(Color.featurePortalMutedInk)
    }
}

struct VoteButton: View {
    let votes: Int
    let isVoted: Bool
    let onVote: () -> Void

    var body: some View {
        Button(action: onVote) {
            VStack(spacing: .grid(1)) {
                Image(systemName: isVoted ? "checkmark" : "chevron.up")
                    .font(.subheadline.weight(.bold))
                Text(votes, format: .number)
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
            }
            .padding(.horizontal, .grid(1))
            .padding(.vertical, .grid(2))
            .frame(minWidth: 44, minHeight: 52)
            .foregroundStyle(isVoted ? Color.white : .featurePortalPrimary)
            .background(isVoted ? Color.featurePortalActionFill : Color.featurePortalPrimary.opacity(0.04),
                        in: RoundedRectangle(cornerRadius: 11))
            .overlay {
                RoundedRectangle(cornerRadius: 11)
                    .strokeBorder(Color.featurePortalPrimary.opacity(isVoted ? 0.44 : 0.24), lineWidth: 1)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(isVoted ? "Voted" : "Upvote")
        .accessibilityValue(votes == 1 ? "1 vote" : "\(votes) votes")
        .accessibilityAddTraits(isVoted ? .isSelected : [])
        .help(isVoted ? "View or undo your vote" : "Upvote this request")
    }
}

#Preview {
    let request = FeatureWishResponse(title: "Dark mode", description: "A quieter reading experience at night.",
                                      upvoteCount: 42, upvotedByCurrentUser: true, status: .inProgress)
    NavigationStack {
        FeatureRequestCell(model: FeaturePortalModel(useMockData: true), request: request, onVote: {})
            .padding()
    }
}
