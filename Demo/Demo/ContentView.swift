import SwiftUI
import FeaturePortal

struct ContentView: View {
    @State private var sampleModel: FeaturePortalModel?

    init(useSampleData: Bool = ProcessInfo.processInfo.arguments.contains("--sample-data")) {
        _sampleModel = State(initialValue: useSampleData ? FeaturePortalModel(useMockData: true) : nil)
    }

    var body: some View {
        PromptPreviewScreen()
            .environment(sampleModel)
    }
}

#Preview {
    ContentView(useSampleData: true)
}
