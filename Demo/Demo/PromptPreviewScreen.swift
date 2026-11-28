import FeaturePortal
import SwiftUI

struct PromptPreviewScreen: View {
    @State private var showPrompt = false
    @State private var message = "Help shape this app!"
    @State private var callToAction = "Share a Feature Request"

    @State private var icon = PreviewIcon.portal
    @State private var shape = FeaturePortal.LauncherShape.roundedSquare
    @State private var palette = Palette.evergreen

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                HStack {
                    Text("FeaturePortal")
                        .font(.system(.largeTitle, design: .serif).weight(.semibold))
                    Spacer()
                    FeaturePortal.LauncherButton()
                }

                launcherSettings

                VStack(alignment: .leading, spacing: 16) {
                    Text("Preview the invitation")
                        .font(.title3.weight(.semibold))
                    field("Message", text: $message)
                    field("Button text", text: $callToAction)

                    Button("Show invitation") { showPrompt = true }
                        .buttonStyle(.borderedProminent)
                        .disabled(message.isEmpty || callToAction.isEmpty)
                }
                .padding(20)
                .background(Color.featurePortalCardBackground, in: .rect(cornerRadius: 16))
            }
            .padding(20)
            .frame(maxWidth: 560)
            .frame(maxWidth: .infinity)
        }
        .background(Color.featurePortalBackground)
        .tint(.featurePortalPrimary)
        #if os(macOS)
        .frame(minWidth: 480, idealWidth: 600, minHeight: 520, idealHeight: 700)
        #endif
        .featurePrompt(message: message, ctaText: callToAction, forceShow: $showPrompt)
        .featurePortalLauncherStyle(icon: icon.artwork, shape: shape, background: palette.color)
    }

    private var launcherSettings: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Launcher")
                .font(.title3.weight(.semibold))

            LazyVGrid(columns: [GridItem(.adaptive(minimum: 56), spacing: 6)], spacing: 12) {
                ForEach(PreviewIcon.allCases, id: \.self) { option in
                    VStack(spacing: 6) {
                        FeaturePortal.LauncherButton { icon = option }
                            .featurePortalLauncherStyle(icon: option.artwork, shape: shape, background: palette.color)
                            .padding(4)
                            .overlay {
                                if option == icon {
                                    RoundedRectangle(cornerRadius: 16)
                                        .strokeBorder(Color.featurePortalPrimary, lineWidth: 2)
                                        .allowsHitTesting(false)
                                }
                            }
                            .accessibilityLabel(option.rawValue)
                            .accessibilityAddTraits(option == icon ? .isSelected : [])
                            .help(option.rawValue)
                        Text(option.rawValue)
                            .font(.caption)
                            .accessibilityHidden(true)
                    }
                }
            }

            HStack {
                Text("Shape").accessibilityHidden(true)
                Spacer()
                Picker("Shape", selection: $shape) {
                    Text("Rounded").tag(FeaturePortal.LauncherShape.roundedSquare)
                    Text("Circle").tag(FeaturePortal.LauncherShape.circle)
                }
                .labelsHidden()
                .pickerStyle(.menu)
            }

            HStack {
                Text("Color").accessibilityHidden(true)
                Spacer()
                Picker("Color", selection: $palette) {
                    ForEach(Palette.allCases, id: \.self) { color in
                        Text(color.rawValue).tag(color)
                    }
                }
                .labelsHidden()
                .pickerStyle(.menu)
            }
        }
        .padding(20)
        .background(Color.featurePortalCardBackground, in: .rect(cornerRadius: 16))
    }

    private func field(_ label: LocalizedStringKey, text: Binding<String>) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(label).font(.subheadline.weight(.medium))
            TextField(label, text: text)
                .labelsHidden()
                .textFieldStyle(.roundedBorder)
        }
    }
}

private enum PreviewIcon: String, CaseIterable {
    case portal = "Portal"
    case bulb = "Bulb"
    case chat = "Chat"
    case sparkles = "Sparkles"
    case custom = "Custom"

    var artwork: FeaturePortal.LauncherIcon {
        switch self {
        case .portal: .portal
        case .bulb: .bulb
        case .chat: .chat
        case .sparkles: .sparkles
        case .custom: .custom(Image("FeedbackLeaf").renderingMode(.original))
        }
    }
}

private enum Palette: String, CaseIterable {
    case evergreen = "Evergreen"
    case indigo = "Indigo"
    case clay = "Clay"

    var color: Color? {
        switch self {
        case .evergreen: nil
        case .indigo: Color(red: 0.26, green: 0.20, blue: 0.52)
        case .clay: Color(red: 0.52, green: 0.24, blue: 0.16)
        }
    }
}
