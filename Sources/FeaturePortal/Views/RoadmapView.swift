import SwiftUI

public struct RoadmapView: View {
    let model: FeaturePortalModel

    @Environment(\.dynamicTypeSize) private var typeSize

    public var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                let usesColumns = geometry.size.width >= 900 && !typeSize.isAccessibilitySize
                ScrollView {
                    roadmap(usesColumns: usesColumns)
                        .padding(.horizontal, usesColumns ? 24 : 16)
                        .padding(.top, 12)
                        .padding(.bottom, 24)
                        .frame(maxWidth: usesColumns ? 1320 : 740)
                        .frame(maxWidth: .infinity)
                }
                .background(Color.featurePortalBackground)
                .refreshable { try? await model.loadFeatureRequests() }
            }
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
        }
    }

    private func roadmap(usesColumns: Bool) -> some View {
        let groups = Dictionary(grouping: model.roadmapRequests, by: \.status)
        let stages = usesColumns
            ? AnyLayout(HStackLayout(alignment: .top, spacing: 16))
            : AnyLayout(VStackLayout(alignment: .leading, spacing: 16))

        return VStack(alignment: .leading, spacing: 16) {
            BoardHeading("Roadmap") {
                #if os(macOS)
                BoardRefreshButton(model: model)
                #endif
            }

            if model.error != nil {
                BoardLoadError(model: model)
            }
            if !groups.isEmpty {
                stages {
                    ForEach(FeatureStatus.roadmapOrder, id: \.self) { status in
                        RoadmapSection(model: model, status: status, requests: groups[status] ?? [])
                            .frame(maxWidth: .infinity, alignment: .topLeading)
                    }
                }
            } else if model.isLoading {
                ProgressView("Loading roadmap…")
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 32)
            } else if model.error == nil {
                ContentUnavailableView {
                    Label("No roadmap updates yet", systemImage: "point.3.connected.trianglepath.dotted")
                } description: {
                    Text("Planned, in-progress, and completed requests will appear here.")
                }
            }
        }
    }
}

private struct RoadmapSection: View {
    let model: FeaturePortalModel
    let status: FeatureStatus
    let requests: [FeatureWishResponse]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: .grid(2)) {
                Image(systemName: status.icon)
                    .foregroundStyle(status.tint)
                Text(status.displayName)
                    .font(.headline)
                Spacer()
                Text(requests.count, format: .number)
                    .font(.subheadline.monospacedDigit().weight(.semibold))
                    .foregroundStyle(Color.featurePortalMutedInk)
            }
            .padding(.horizontal, .grid(4))
            .padding(.vertical, .grid(3))
            .background(status.tint.opacity(0.07))
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isHeader)

            ForEach(requests) { request in
                Divider()
                NavigationLink {
                    FeatureRequestDetailView(model: model, request: request)
                } label: {
                    VStack(alignment: .leading, spacing: .grid(1)) {
                        HStack(alignment: .firstTextBaseline, spacing: .grid(2)) {
                            Text(request.title)
                                .font(.headline)
                                .foregroundStyle(.primary)
                            Spacer(minLength: .grid(1))
                            Label {
                                Text(request.upvoteCount, format: .number)
                            } icon: {
                                Image(systemName: "chevron.up")
                            }
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.featurePortalMutedInk)
                            .accessibilityLabel("\(request.upvoteCount) votes")
                            Image(systemName: "chevron.forward")
                                .font(.caption2.weight(.bold))
                                .foregroundStyle(.tertiary)
                                .accessibilityHidden(true)
                        }

                        Text(request.description)
                            .font(.subheadline)
                            .lineLimit(2)
                            .foregroundStyle(Color.featurePortalMutedInk)

                        RequestMetadata(request: request)
                    }
                    .multilineTextAlignment(.leading)
                    .padding(.horizontal, .grid(4))
                    .padding(.vertical, .grid(3))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .featurePortalCard()
    }
}

#Preview {
    RoadmapView(model: FeaturePortalModel(useMockData: true))
}
