import SwiftUI

public struct FeatureRequestList: View {
    @Bindable var model: FeaturePortalModel
    @State private var showingAddSheet = false
    @State private var showingFilterSheet = false
    @State private var voteNotice: VoteNotice?

    public init(model: FeaturePortalModel) {
        self.model = model
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: .grid(3)) {
                    BoardHeading("Feature requests") {
                        #if os(macOS)
                        BoardRefreshButton(model: model)
                        #endif
                        Button {
                            showingAddSheet = true
                        } label: {
                            Label("New request", systemImage: "plus")
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.featurePortalActionFill)
                        #if os(macOS)
                        .keyboardShortcut("n")
                        #endif
                    }
                    searchField
                    controls
                    results
                }
                .padding(.horizontal, .grid(4))
                .padding(.top, .grid(3))
                .padding(.bottom, .grid(6))
                .frame(maxWidth: 740)
                .frame(maxWidth: .infinity)
            }
            .background(Color.featurePortalBackground)
            .refreshable { try? await model.loadFeatureRequests() }
            #if os(iOS)
            .scrollDismissesKeyboard(.interactively)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .alert(item: $voteNotice) { notice in
                Alert(title: Text(notice.title), message: Text(notice.message), dismissButton: .default(Text("OK")))
            }
        }
        .sheet(isPresented: $showingAddSheet) {
            SubmitFeatureRequestView(model: model)
                #if os(macOS)
                .frame(minWidth: 440, idealWidth: 480, minHeight: 510, idealHeight: 600)
                #endif
        }
        .sheet(isPresented: $showingFilterSheet) {
            FilterSheet(model: model)
                #if os(iOS)
                .presentationDetents([.medium, .large])
                .presentationDragIndicator(.visible)
                #elseif os(macOS)
                .frame(minWidth: 340, idealWidth: 380, minHeight: 300, idealHeight: 420)
                #endif
        }
    }

    private var searchField: some View {
        HStack(spacing: .grid(2)) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(Color.featurePortalMutedInk)
                .accessibilityHidden(true)
            TextField("Search requests", text: $model.searchText)
                .textFieldStyle(.plain)
                .submitLabel(.search)
            if !model.searchText.isEmpty {
                Button {
                    model.searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.featurePortalMutedInk)
                        .frame(minWidth: 32, minHeight: 36)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Clear search")
            }
        }
        .padding(.horizontal, .grid(3))
        .frame(minHeight: 44)
        .background(Color.featurePortalCardBackground, in: RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(Color.featurePortalBorder, lineWidth: 1)
                .allowsHitTesting(false)
        }
    }

    private var controls: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: .grid(3)) {
                resultCount
                Spacer(minLength: .grid(2))
                filterControls
            }
            VStack(alignment: .leading, spacing: .grid(1)) {
                resultCount
                filterControls
            }
        }
    }

    private var resultCount: some View {
        Text(model.featureRequests.count == 1 ? "1 request" : "\(model.featureRequests.count) requests")
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Color.featurePortalMutedInk)
            .monospacedDigit()
            .opacity(model.isLoading && model.featureRequests.isEmpty ? 0 : 1)
    }

    private var filterControls: some View {
        HStack(spacing: .grid(3)) {
            Menu {
                Picker("Sort by", selection: $model.sortOption) {
                    ForEach(SortOption.allCases, id: \.self) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
            } label: {
                Label(model.sortOption.rawValue, systemImage: "arrow.up.arrow.down")
                    .frame(minHeight: 40)
                    .contentShape(Rectangle())
            }
            #if os(macOS)
            .menuStyle(.button)
            .buttonStyle(.plain)
            .menuIndicator(.hidden)
            #endif
            .accessibilityLabel("Sort requests")
            .accessibilityValue(model.sortOption.rawValue)

            Button {
                showingFilterSheet = true
            } label: {
                Label(model.selectedTags.isEmpty ? "Filter" : "Filter (\(model.selectedTags.count))",
                      systemImage: "line.3.horizontal.decrease")
                    .frame(minHeight: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
        .font(.subheadline.weight(.medium))
        .foregroundStyle(Color.featurePortalPrimary)
    }

    @ViewBuilder
    private var results: some View {
        if model.isLoading && model.featureRequests.isEmpty {
            ProgressView("Loading requests…")
                .frame(maxWidth: .infinity)
                .padding(.vertical, .grid(8))
        } else {
            if model.error != nil {
                BoardLoadError(model: model)
            }
            if !model.featureRequests.isEmpty {
                ForEach(model.featureRequests) { request in
                    FeatureRequestCell(model: model, request: request) { vote(on: request) }
                }
            } else if model.error == nil {
                if !model.selectedTags.isEmpty || !model.searchText.isEmpty {
                    ContentUnavailableView {
                        Label("No matching requests", systemImage: "magnifyingglass")
                    } description: {
                        Text("Try another search or clear your filters.")
                    } actions: {
                        Button("Show all requests") {
                            model.searchText = ""
                            model.selectedTags.removeAll()
                        }
                    }
                } else {
                    ContentUnavailableView {
                        Label("No requests yet", systemImage: "bubble.left.and.text.bubble.right")
                    } description: {
                        Text("Share the first idea for this app.")
                    } actions: {
                        Button("New request") { showingAddSheet = true }
                    }
                }
            }
        }
    }

    private func vote(on request: FeatureWishResponse) {
        guard !model.isLoading else { return }
        guard !request.upvotedByCurrentUser || model.canUndoVote(for: request) else {
            voteNotice = .permanent
            return
        }
        Task {
            do {
                try await model.toggleVote(for: request)
            } catch {
                FeaturePortalLog.ui.error("Vote toggle failed")
                voteNotice = .failed
            }
        }
    }

    private enum VoteNotice: Int, Identifiable {
        case permanent, failed

        var id: Self { self }
        var title: String { self == .permanent ? "Your vote is permanent" : "Couldn’t update your vote" }
        var message: String {
            self == .permanent ? "Votes can be undone for five minutes after voting." : "Please try again."
        }
    }
}

struct BoardHeading<Actions: View>: View {
    let title: LocalizedStringKey
    let actions: Actions

    init(_ title: LocalizedStringKey, @ViewBuilder actions: () -> Actions) {
        self.title = title
        self.actions = actions()
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: .grid(3)) {
                heading.fixedSize()
                Spacer(minLength: 0)
                HStack { actions }.fixedSize()
            }
            VStack(alignment: .leading, spacing: .grid(2)) {
                heading
                HStack { actions }
            }
        }
        .padding(.bottom, .grid(1))
    }

    private var heading: some View {
        Text(title)
            .font(.system(.largeTitle, design: .serif).weight(.semibold))
            .accessibilityAddTraits(.isHeader)
    }
}

#if os(macOS)
struct BoardRefreshButton: View {
    let model: FeaturePortalModel

    var body: some View {
        Button {
            Task { try? await model.loadFeatureRequests() }
        } label: {
            Label("Refresh", systemImage: "arrow.clockwise")
                .labelStyle(.iconOnly)
        }
        .keyboardShortcut("r")
        .disabled(model.isLoading)
        .help("Refresh requests")
    }
}
#endif

struct BoardLoadError: View {
    let model: FeaturePortalModel

    var body: some View {
        ContentUnavailableView {
            Label("Couldn’t load requests", systemImage: "arrow.clockwise.circle")
        } actions: {
            Button("Try again") { Task { try? await model.loadFeatureRequests() } }
        }
    }
}

private struct FilterSheet: View {
    @Bindable var model: FeaturePortalModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: .grid(3)) {
            HStack {
                Text("Filter by tag")
                    .font(.system(.title2, design: .serif).weight(.semibold))
                    .accessibilityAddTraits(.isHeader)
                Spacer()
                Button("Done") { dismiss() }
                    .buttonStyle(.borderedProminent)
                    .tint(.featurePortalActionFill)
                    .keyboardShortcut(.defaultAction)
            }

            if model.availableTags.isEmpty {
                ContentUnavailableView("No tags yet", systemImage: "tag",
                                       description: Text("Tags appear here when requests are tagged."))
            } else {
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(model.availableTags) { tag in
                            Button {
                                if model.selectedTags.contains(tag.id) {
                                    model.selectedTags.remove(tag.id)
                                } else {
                                    model.selectedTags.insert(tag.id)
                                }
                            } label: {
                                HStack(spacing: .grid(3)) {
                                    Circle().fill(tag.color.color).frame(width: 8, height: 8)
                                    Text(tag.name)
                                    Spacer()
                                    Image(systemName: model.selectedTags.contains(tag.id) ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(model.selectedTags.contains(tag.id) ? Color.featurePortalPrimary : .secondary)
                                }
                                .padding(.horizontal, .grid(3))
                                .frame(minHeight: 46)
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                            .accessibilityAddTraits(model.selectedTags.contains(tag.id) ? .isSelected : [])
                        }
                    }
                    .featurePortalCard()
                }

                Button("Clear selection") { model.selectedTags.removeAll() }
                    .disabled(model.selectedTags.isEmpty)
            }
        }
        .padding(.grid(5))
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(Color.featurePortalBackground)
    }
}

#Preview {
    FeatureRequestList(model: FeaturePortalModel(useMockData: true))
}
