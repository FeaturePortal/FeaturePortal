import SwiftUI

struct FeaturePromptModifier: ViewModifier {
    let message: String
    let ctaText: String
    @Binding var forceShow: Bool

    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var isPresented = false
    @State private var showFeatureList = false
    @State private var hasPresentedThisSession = false

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .bottomTrailing) {
                if isPresented {
                    SpeechBubbleView(
                        message: message,
                        ctaText: ctaText,
                        onTap: openFeatureList,
                        onClose: dismiss,
                        onDontShowAgain: optOutAction
                    )
                    .padding(16)
                    .transition(reduceMotion ? .opacity : .offset(y: 10).combined(with: .opacity))
                }
            }
            .featurePortalFeedbackSheet(isPresented: $showFeatureList)
            .task(id: scenePhase) { await showIfEligible() }
            .onChange(of: forceShow, initial: true) { _, requested in
                guard requested else { return }
                forceShow = false
                if !showFeatureList { showPrompt() }
            }
    }

    @MainActor
    private func showIfEligible() async {
        guard scenePhase == .active, !hasPresentedThisSession,
              let trigger = FeaturePortal.promptTrigger, trigger.shouldShowPrompt() else { return }
        do {
            try await Task.sleep(for: .seconds(1.5))
        } catch {
            return
        }
        guard !Task.isCancelled, !hasPresentedThisSession, trigger === FeaturePortal.promptTrigger,
              trigger.shouldShowPrompt() else { return }
        trigger.recordPromptShown()
        showPrompt()
    }

    private func showPrompt() {
        hasPresentedThisSession = true
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) {
            isPresented = true
        }
    }

    private func openFeatureList() {
        guard isPresented else { return }
        isPresented = false
        showFeatureList = true
    }

    private func dismiss() {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.15)) {
            isPresented = false
        }
    }

    private var optOutAction: (() -> Void)? {
        guard let trigger = FeaturePortal.promptTrigger, !trigger.isOptedOut else { return nil }
        return {
            trigger.userDidOptOut()
            dismiss()
        }
    }
}

public extension View {
    /// Shows a feedback invitation when the engagement criteria are met.
    /// The launcher icon and call-to-action both open the feedback board in a sheet.
    ///
    /// - Parameters:
    ///   - message: The invitation displayed beside the feedback icon.
    ///   - ctaText: The title of the button that opens the board.
    ///   - forceShow: Set to `true` to present the prompt manually, bypassing eligibility.
    ///     Resets to `false` after handling the request.
    func featurePrompt(
        message: String = "Help shape this app!",
        ctaText: String = "Share a Feature Request",
        forceShow: Binding<Bool> = .constant(false)
    ) -> some View {
        modifier(FeaturePromptModifier(message: message, ctaText: ctaText, forceShow: forceShow))
    }
}
