import SwiftUI

@MainActor
public final class FeaturePortal {
    // MARK: - Properties
    static var apiKey = ""

    /// Shared prompt trigger instance, created during `configure()`.
    public private(set) static var promptTrigger: FeaturePromptTrigger?

    // MARK: - Configuration

    /// Configure the SDK with your API key and optional prompt configuration.
    ///
    /// - Parameters:
    ///   - apiKey: Your FeaturePortal API key.
    ///   - promptConfiguration: Custom engagement thresholds for the feature prompt.
    ///     Pass `nil` to disable the engagement prompt entirely.
    public static func configure(
        apiKey: String,
        promptConfiguration: FeaturePromptConfiguration? = FeaturePromptConfiguration()
    ) {
        self.apiKey = apiKey
        if let config = promptConfiguration {
            self.promptTrigger = FeaturePromptTrigger(configuration: config)
        } else {
            self.promptTrigger = nil
        }
    }

    /// Convenience: log an app launch event for engagement tracking.
    public static func logAppLaunch() {
        promptTrigger?.logAppLaunch()
    }

    /// Convenience: log a significant event for engagement tracking.
    public static func logSignificantEvent() {
        promptTrigger?.logSignificantEvent()
    }
    
    // MARK: - View Factory
    public struct FeatureListView: View {
        @Environment(FeaturePortalModel.self) private var suppliedModel: FeaturePortalModel?
        @State private var ownedModel: FeaturePortalModel?

        public init() {}

        public var body: some View {
            Group {
                if let model = suppliedModel ?? ownedModel {
                    PortalNavigation(model: model)
                } else {
                    ProgressView("Loading feedback")
                        .onAppear { ownedModel = FeaturePortalModel() }
                }
            }
            .tint(Color.featurePortalPrimary)
            #if os(macOS)
            .frame(minWidth: 460, idealWidth: 580, minHeight: 480, idealHeight: 680)
            #endif
        }
    }

    // MARK: - Private Init
    private init() {}
}

private struct PortalNavigation: View {
    let model: FeaturePortalModel

    #if os(macOS)
    private enum Section { case requests, roadmap }
    @State private var section = Section.requests
    #endif

    var body: some View {
        #if os(macOS)
        VStack(spacing: 0) {
            HStack(spacing: 9) {
                PortalMark(size: 28)
                Text("FeaturePortal")
                    .font(.headline)
                Spacer()
                Picker("Feedback section", selection: $section) {
                    Text("Requests").tag(Section.requests)
                    Text("Roadmap").tag(Section.roadmap)
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
            .background(Color.featurePortalCardBackground)

            Divider()

            switch section {
            case .requests: FeatureRequestList(model: model)
            case .roadmap: RoadmapView(model: model)
            }
        }
        #else
        TabView {
            FeatureRequestList(model: model)
                .tabItem { Label("Requests", systemImage: "text.bubble") }
            RoadmapView(model: model)
                .tabItem { Label("Roadmap", systemImage: "point.3.connected.trianglepath.dotted") }
        }
        #endif
    }
}

#Preview("Feedback board") {
    FeaturePortal.FeatureListView()
        .environment(FeaturePortalModel(useMockData: true))
}
