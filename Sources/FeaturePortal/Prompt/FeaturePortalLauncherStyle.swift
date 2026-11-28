import SwiftUI

public extension FeaturePortal {
    /// The artwork inside a feedback launcher tile.
    enum LauncherIcon {
        case portal
        case bulb
        case chat
        case sparkles

        /// A host-provided asset or SF Symbol. The image keeps its rendering mode and aspect ratio.
        case custom(Image)
    }

    enum LauncherShape {
        case roundedSquare
        case circle
    }
}

struct LauncherAppearance {
    var icon: FeaturePortal.LauncherIcon = .portal
    var shape: FeaturePortal.LauncherShape = .roundedSquare
    var background: Color?
    var foreground: Color?

    /// A nil result keeps the portal's original two-tone artwork.
    func customInk(in environment: EnvironmentValues) -> Color? {
        if let foreground { return foreground }
        guard let background else { return nil }
        let sample = background.resolve(in: environment)
        let luminance = 0.2126 * sample.linearRed + 0.7152 * sample.linearGreen + 0.0722 * sample.linearBlue
        let backdrop: Float = environment.colorScheme == .dark ? 0 : 1
        let composite = luminance * sample.opacity + backdrop * (1 - sample.opacity)
        // Choose the larger WCAG contrast ratio against black or white.
        return (composite + 0.05) / 0.05 > 1.05 / (composite + 0.05) ? .black : .white
    }
}

private enum LauncherAppearanceKey: EnvironmentKey {
    static let defaultValue = LauncherAppearance()
}

extension EnvironmentValues {
    var featurePortalLauncherAppearance: LauncherAppearance {
        get { self[LauncherAppearanceKey.self] }
        set { self[LauncherAppearanceKey.self] = newValue }
    }
}

public extension View {
    /// Sets the appearance of feedback launchers in this view hierarchy.
    ///
    /// Apply this after `.featurePrompt()` to style both its invitation and any
    /// standalone launchers inside the host view. Supply an original-rendering
    /// image to keep a multicolor logo, or a template image to use the foreground.
    /// A custom background picks a contrasting foreground unless you supply one.
    func featurePortalLauncherStyle(
        icon: FeaturePortal.LauncherIcon = .portal,
        shape: FeaturePortal.LauncherShape = .roundedSquare,
        background: Color? = nil,
        foreground: Color? = nil
    ) -> some View {
        environment(\.featurePortalLauncherAppearance, LauncherAppearance(
            icon: icon, shape: shape, background: background, foreground: foreground
        ))
    }
}
