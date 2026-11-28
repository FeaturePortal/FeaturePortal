import SwiftUI

#if os(macOS)
import AppKit
private typealias PortalPlatformColor = NSColor
#else
import UIKit
private typealias PortalPlatformColor = UIColor
#endif

private extension PortalPlatformColor {
    convenience init(portalRGB rgb: UInt32) {
        self.init(
            red: CGFloat((rgb >> 16) & 255) / 255,
            green: CGFloat((rgb >> 8) & 255) / 255,
            blue: CGFloat(rgb & 255) / 255,
            alpha: 1
        )
    }
}

private extension Color {
    static func portalColor(light: UInt32, dark: UInt32) -> Color {
        #if os(macOS)
        Color(nsColor: NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            return NSColor(portalRGB: isDark ? dark : light)
        })
        #else
        Color(uiColor: UIColor { traits in
            UIColor(portalRGB: traits.userInterfaceStyle == .dark ? dark : light)
        })
        #endif
    }
}

public extension Color {
    static let featurePortalPrimary = portalColor(light: 0x126053, dark: 0x8EDBC4)
    static let featurePortalSecondary = portalColor(light: 0x3C756B, dark: 0xB3E5D3)

    static let featurePortalOrange = portalColor(light: 0x925319, dark: 0xF3BA82)
    static let featurePortalBlue = portalColor(light: 0x345D8B, dark: 0xA4C8F1)
    static let featurePortalGreen = portalColor(light: 0x326345, dark: 0xA1DAAD)
    static let featurePortalRed = portalColor(light: 0xA04441, dark: 0xF4AAA4)
    static let featurePortalPurple = portalColor(light: 0x715588, dark: 0xD5B7E9)

    static let featurePortalBackground = portalColor(light: 0xF5F5EF, dark: 0x141916)
    static let featurePortalCardBackground = portalColor(light: 0xFFFEFA, dark: 0x202622)
    static let featurePortalBorder = portalColor(light: 0xD9DDD4, dark: 0x404A43)

    // MARK: - Tag Colors
    enum TagColor: String, CaseIterable {
        case blue = "BLUE"
        case red = "RED"
        case green = "GREEN"
        case purple = "PURPLE"
        case orange = "ORANGE"

        var color: Color {
            switch self {
            case .blue: return .featurePortalBlue
            case .red: return .featurePortalRed
            case .green: return .featurePortalGreen
            case .purple: return .featurePortalPurple
            case .orange: return .featurePortalOrange
            }
        }

        var lightColor: Color {
            color.opacity(0.15)
        }
    }
}

// MARK: - Shadow Styles
public extension View {
    func featurePortalCardShadow() -> some View {
        self.shadow(
            color: Color.black.opacity(0.05),
            radius: 8,
            x: 0,
            y: 2
        )
    }

    func featurePortalButtonShadow() -> some View {
        self.shadow(
            color: Color.black.opacity(0.1),
            radius: 4,
            x: 0,
            y: 2
        )
    }
}


extension Color {
    static let featurePortalMutedInk = portalColor(light: 0x56615C, dark: 0xBAC5BD)
    static let featurePortalActionFill = Color(red: 0.07, green: 0.34, blue: 0.29)
}

extension View {
    func featurePortalCard() -> some View {
        let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)
        return background(Color.featurePortalCardBackground, in: shape)
            .overlay {
                shape.strokeBorder(Color.featurePortalBorder, lineWidth: 1)
                    .allowsHitTesting(false)
            }
    }
}
