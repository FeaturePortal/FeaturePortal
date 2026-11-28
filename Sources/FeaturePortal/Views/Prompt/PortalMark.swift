import SwiftUI

/// The default launcher tile doubles as the FeaturePortal brand mark.
struct PortalMark: View {
    @Environment(\.self) private var environment
    let size: CGFloat
    var appearance = LauncherAppearance()

    private var ink: Color {
        appearance.customInk(in: environment) ?? Color(red: 0.98, green: 0.98, blue: 0.91)
    }

    var body: some View {
        let isCircle = appearance.shape == .circle
        let tile = RoundedRectangle(
            cornerRadius: size * (isCircle ? 0.5 : 0.29),
            style: isCircle ? .circular : .continuous
        )
        glyph
            .frame(width: size, height: size)
            .background {
                if let color = appearance.background {
                    tile.fill(color)
                } else {
                    tile.fill(LinearGradient(
                        colors: [Color(red: 0.12, green: 0.36, blue: 0.30),
                                 Color(red: 0.035, green: 0.19, blue: 0.17)],
                        startPoint: .topLeading, endPoint: .bottomTrailing
                    ))
                }
            }
            .overlay { tile.strokeBorder(.white.opacity(0.18), lineWidth: 1) }
            .accessibilityHidden(true)
    }

    @ViewBuilder
    private var glyph: some View {
        switch appearance.icon {
        case .portal:
            portalGlyph
        case .bulb:
            symbol("lightbulb")
        case .chat:
            symbol("bubble.left.and.bubble.right")
        case .sparkles:
            symbol("sparkles")
        case .custom(let image):
            image.resizable()
                .scaledToFit()
                .foregroundStyle(ink)
                .frame(width: size * 0.62, height: size * 0.62)
        }
    }

    private func symbol(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: size * 0.49, weight: .semibold))
            .foregroundStyle(ink)
    }

    private var portalGlyph: some View {
        Canvas { originalContext, canvasSize in
            var context = originalContext
            context.scaleBy(x: canvasSize.width / 64, y: canvasSize.height / 64)

            var loop = Path()
            loop.move(to: CGPoint(x: 34, y: 17))
            loop.addLine(to: CGPoint(x: 27, y: 17))
            loop.addQuadCurve(to: CGPoint(x: 15, y: 29), control: CGPoint(x: 15, y: 17))
            loop.addLine(to: CGPoint(x: 15, y: 33))
            loop.addQuadCurve(to: CGPoint(x: 22, y: 43), control: CGPoint(x: 15, y: 40))
            loop.addLine(to: CGPoint(x: 22, y: 50))
            loop.addLine(to: CGPoint(x: 32, y: 43))
            loop.addLine(to: CGPoint(x: 37, y: 43))
            loop.addQuadCurve(to: CGPoint(x: 49, y: 31), control: CGPoint(x: 49, y: 43))
            loop.addLine(to: CGPoint(x: 49, y: 29))
            let stroke = StrokeStyle(lineWidth: 5.2, lineCap: .round, lineJoin: .round)
            context.stroke(loop, with: .color(ink), style: stroke)

            var dash = Path()
            dash.move(to: CGPoint(x: 42, y: 23))
            dash.addLine(to: CGPoint(x: 48, y: 17))
            let accent = appearance.customInk(in: environment) ?? Color(red: 0.64, green: 0.95, blue: 0.73)
            context.stroke(dash, with: .color(accent), style: stroke)
        }
    }
}

public extension FeaturePortal {
    /// An icon button that opens the feedback board or performs a host-provided action.
    struct LauncherButton: View {
        @Environment(\.featurePortalLauncherAppearance) private var appearance
        @State private var showFeatureList = false
        private let action: (() -> Void)?

        /// Presents the standard feedback board in a sheet.
        public init() {
            action = nil
        }

        /// Runs a custom action, for example setting a feedback prompt's `forceShow` binding.
        public init(action: @escaping () -> Void) {
            self.action = action
        }

        public var body: some View {
            if let action {
                button(action: action)
            } else {
                button { showFeatureList = true }
                    .featurePortalFeedbackSheet(isPresented: $showFeatureList)
            }
        }

        private func button(action: @escaping () -> Void) -> some View {
            Button(action: action) {
                #if os(macOS)
                PortalMark(size: 38, appearance: appearance)
                #else
                PortalMark(size: 48, appearance: appearance)
                #endif
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Open feedback")
            .help("Open feedback")
        }
    }
}
