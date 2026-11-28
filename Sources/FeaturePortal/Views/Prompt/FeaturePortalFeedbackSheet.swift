import SwiftUI

extension View {
    func featurePortalFeedbackSheet(isPresented: Binding<Bool>) -> some View {
        sheet(isPresented: isPresented) {
            FeaturePortal.FeatureListView()
                #if os(macOS)
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    VStack(spacing: 0) {
                        Divider()
                        HStack {
                            Spacer()
                            Button("Done") { isPresented.wrappedValue = false }
                                .keyboardShortcut(.cancelAction)
                        }
                        .padding(.horizontal, 20)
                        .padding(.vertical, 10)
                    }
                    .background(Color.featurePortalBackground)
                }
                #else
                .presentationDragIndicator(.visible)
                .accessibilityElement(children: .contain)
                .accessibilityAction(.escape) { isPresented.wrappedValue = false }
                #endif
        }
    }
}
