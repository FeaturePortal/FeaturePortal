import SwiftUI

public struct AddButton: View {
    @Environment(\.self) private var environment
    @Environment(\.featurePortalLauncherAppearance) private var appearance
    private let action: () -> Void

    public init(action: @escaping () -> Void) {
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            PortalMark(size: 48, appearance: appearance)
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: "plus")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(appearance.background ?? Color(red: 0.04, green: 0.21, blue: 0.17))
                        .frame(width: 18, height: 18)
                        .background(appearance.customInk(in: environment) ?? Color(red: 0.68, green: 0.95, blue: 0.76), in: Circle())
                        .overlay { Circle().strokeBorder(Color.featurePortalCardBackground, lineWidth: 1) }
                        .accessibilityHidden(true)
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Add feature request")
        .help("Add feature request")
    }
}

#Preview {
    AddButton(action: {})
}
