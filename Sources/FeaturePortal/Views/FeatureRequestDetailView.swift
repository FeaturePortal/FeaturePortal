import SwiftUI

struct FeatureRequestDetailView: View {
    let model: FeaturePortalModel
    let request: FeatureWishResponse

    @State private var comments: [FeatureWishComment] = []
    @State private var isLoadingComments = true
    @State private var commentsFailed = false
    @State private var draft = ""
    @State private var isPosting = false
    @State private var isVoting = false
    @State private var notice: Notice?
    @FocusState private var commentFocused: Bool

    private var currentRequest: FeatureWishResponse {
        model.request(withID: request.id) ?? request
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                requestHeader
                Divider()
                discussion
            }
            .frame(maxWidth: 640, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.vertical, 24)
            .frame(maxWidth: .infinity)
        }
        .background(Color.featurePortalBackground)
        .tint(.featurePortalPrimary)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        .scrollDismissesKeyboard(.interactively)
        .toolbar(.hidden, for: .tabBar)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 0) {
                Divider()
                mobileComposer
            }
            .background(Color.featurePortalCardBackground)
        }
        #endif
        .alert(item: $notice) { notice in
            Alert(title: Text(notice.title), message: Text(notice.message), dismissButton: .default(Text("OK")))
        }
        .task(id: request.id) {
            model.trackView(for: request)
            await loadComments()
        }
    }

    private var requestHeader: some View {
        VStack(alignment: .leading, spacing: 16) {
            StatusBadge(status: currentRequest.status)

            Text(currentRequest.title)
                .font(.system(.largeTitle, design: .serif).weight(.semibold))
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .textSelection(.enabled)

            Text(currentRequest.description)
                .font(.body)
                .lineSpacing(3)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)

            if !currentRequest.tags.isEmpty {
                ScrollView(.horizontal) {
                    HStack(spacing: 6) {
                        ForEach(currentRequest.tags) { tag in TagView(tag: tag) }
                    }
                }
                .scrollIndicators(.hidden)
            }

            ViewThatFits(in: .horizontal) {
                HStack {
                    submittedDate
                    Spacer(minLength: 12)
                    vote
                }
                VStack(alignment: .leading, spacing: 12) {
                    submittedDate
                    vote
                }
            }
        }
    }

    private var submittedDate: some View {
        let date = Date(timeIntervalSince1970: currentRequest.createdAt)
        return Label {
            Text(date, format: .dateTime.month(.abbreviated).day().year())
        } icon: {
            Image(systemName: "calendar")
        }
        .foregroundStyle(Color.featurePortalMutedInk)
        .font(.subheadline)
        .accessibilityLabel(Text("Submitted \(date.formatted(date: .long, time: .omitted))"))
    }

    private var vote: some View {
        VStack(alignment: .trailing, spacing: 4) {
            VoteButton(votes: currentRequest.upvoteCount, isVoted: currentRequest.upvotedByCurrentUser,
                       onVote: toggleVote)
                .disabled(isVoting)

            if let remaining = model.remainingUndoTime(for: currentRequest) {
                let deadline = Date.now.addingTimeInterval(remaining)
                TimelineView(.explicit([.now, deadline])) { context in
                    if context.date < deadline {
                        Text("Undo by \(deadline.formatted(date: .omitted, time: .shortened))")
                            .font(.caption)
                            .foregroundStyle(Color.featurePortalMutedInk)
                    }
                }
            }
        }
    }

    private var discussion: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("Discussion")
                    .font(.title2.weight(.semibold))
                if !isLoadingComments && !commentsFailed && !comments.isEmpty {
                    Text(comments.count, format: .number)
                        .font(.headline.monospacedDigit())
                        .foregroundStyle(Color.featurePortalMutedInk)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)

            if isLoadingComments {
                ProgressView("Loading comments…")
                    .controlSize(.small)
            } else if commentsFailed {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Couldn’t load comments.").foregroundStyle(Color.featurePortalMutedInk)
                    Button("Try again") { Task { await loadComments() } }
                        .disabled(isPosting)
                }
            } else if comments.isEmpty {
                Text("No comments yet.")
                    .font(.subheadline)
                    .foregroundStyle(Color.featurePortalMutedInk)
            }

            if !comments.isEmpty {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(comments) { comment in
                        if comment.id != comments.first?.id { Divider() }
                        CommentView(comment: comment)
                    }
                }
                .padding(.horizontal, 16)
                .featurePortalCard()
            }

            #if os(macOS)
            VStack(alignment: .leading, spacing: 12) {
                commentField
                HStack {
                    lengthWarning
                    Spacer()
                    postButton
                }
            }
            .padding(16)
            .featurePortalCard()
            #endif
        }
    }

    #if os(iOS)
    private var mobileComposer: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .bottom, spacing: 8) {
                commentField
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .frame(minHeight: 44)
                    .background(Color.featurePortalBackground, in: .rect(cornerRadius: 14))
                postButton
                    .labelStyle(.iconOnly)
                    .buttonBorderShape(.circle)
                    .controlSize(.large)
            }
            lengthWarning
        }
        .frame(maxWidth: 640)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
    #endif

    private var commentField: some View {
        TextField("Add a comment…", text: $draft, axis: .vertical)
            .font(.body)
            .textFieldStyle(.plain)
            .focused($commentFocused)
            .disabled(isPosting)
            #if os(iOS)
            .lineLimit(1...4)
            .textInputAutocapitalization(.sentences)
            #else
            .lineLimit(2...7)
            #endif
            .accessibilityLabel("Add a comment")
    }

    @ViewBuilder private var lengthWarning: some View {
        if trimmedDraft.utf16.count > 5_000 {
            Text("5,000 character limit")
                .font(.caption)
                .foregroundStyle(Color.featurePortalRed)
        }
    }

    private var postButton: some View {
        Button(action: postComment) {
            if isPosting {
                ProgressView().controlSize(.small)
            } else {
                Label("Post comment", systemImage: "arrow.up")
            }
        }
        .accessibilityLabel(isPosting ? "Posting comment" : "Post comment")
        .buttonStyle(.borderedProminent)
        .tint(.featurePortalActionFill)
        .keyboardShortcut(.return, modifiers: .command)
        .disabled(!canPost)
    }

    private var trimmedDraft: String { draft.trimmingCharacters(in: .whitespacesAndNewlines) }

    private var canPost: Bool {
        !trimmedDraft.isEmpty && trimmedDraft.utf16.count <= 5_000 && !isPosting && !isLoadingComments
    }

    private func loadComments() async {
        isLoadingComments = true
        defer { isLoadingComments = false }
        do {
            comments = try await model.fetchComments(for: request)
            commentsFailed = false
        } catch {
            if !Task.isCancelled { commentsFailed = true }
        }
    }

    private func toggleVote() {
        guard !isVoting else { return }
        let target = currentRequest
        if target.upvotedByCurrentUser && !model.canUndoVote(for: target) {
            notice = .permanentVote
            return
        }
        isVoting = true
        Task {
            defer { isVoting = false }
            do {
                try await model.toggleVote(for: target)
            } catch {
                FeaturePortalLog.ui.error("Vote toggle failed")
                notice = .voteFailed
            }
        }
    }

    private func postComment() {
        guard canPost else { return }
        let body = trimmedDraft
        isPosting = true
        Task {
            defer { isPosting = false }
            do {
                let posted = try await model.addComment(body, to: request)
                comments.append(posted)
                draft = ""
                commentFocused = false
            } catch {
                FeaturePortalLog.ui.error("Comment submission failed")
                notice = .postFailed
            }
        }
    }

    private enum Notice: String, Identifiable {
        case permanentVote, voteFailed, postFailed
        var id: Self { self }
        var title: LocalizedStringKey {
            switch self {
            case .permanentVote: "Vote is permanent"
            case .voteFailed: "Couldn’t update vote"
            case .postFailed: "Couldn’t post comment"
            }
        }
        var message: LocalizedStringKey {
            switch self {
            case .permanentVote: "You can undo a vote for five minutes after voting."
            case .voteFailed: "Try again in a moment."
            case .postFailed: "Your comment is still in the editor. Try posting it again."
            }
        }
    }
}

private struct CommentView: View {
    let comment: FeatureWishComment

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline) {
                    author
                    Spacer()
                    date
                }
                VStack(alignment: .leading, spacing: 4) {
                    author
                    date
                }
            }

            Text(comment.body)
                .font(.body)
                .fixedSize(horizontal: false, vertical: true)
                .textSelection(.enabled)
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var author: some View {
        Label(comment.isByAdmin ? "Team" : "Community member",
              systemImage: comment.isByAdmin ? "checkmark.seal.fill" : "person.crop.circle")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(comment.isByAdmin ? Color.featurePortalPrimary : .primary)
    }

    private var date: some View {
        Text(Date(timeIntervalSince1970: comment.createdAt), style: .relative)
            .font(.caption)
            .foregroundStyle(Color.featurePortalMutedInk)
    }
}

#Preview {
    NavigationStack {
        FeatureRequestDetailView(
            model: FeaturePortalModel(useMockData: true),
            request: FeatureWishResponse(
                title: "Offline mode",
                description: "Keep recent projects available when there’s no connection.",
                upvoteCount: 28,
                createdAt: Date.now.timeIntervalSince1970,
                status: .approved
            )
        )
    }
}
