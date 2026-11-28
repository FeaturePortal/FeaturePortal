import SwiftUI
import Testing
@testable import FeaturePortal

@Suite("Launcher appearance")
struct LauncherAppearanceTests {
    @Test func foregroundFollowsTheTileAndRespectsOverrides() {
        let environment = EnvironmentValues()
        #expect(LauncherAppearance().customInk(in: environment) == nil)
        #expect(LauncherAppearance(background: .yellow).customInk(in: environment) == .black)
        #expect(LauncherAppearance(background: .black).customInk(in: environment) == .white)
        #expect(LauncherAppearance(background: .white, foreground: .purple).customInk(in: environment) == .purple)
    }
}
