# Feature Prompt — Engagement-Based Feature Request Prompt

The Feature Prompt invites engaged users to open the feedback board on iOS and macOS.

![The feedback launcher and invitation on iOS](feedback-invitation.png)

## How It Works

When the host view is visible in an active scene, the SDK checks the configured engagement thresholds and cooldown. Eligible users see a compact card at the trailing bottom edge of the view. The invitation, launcher icon, and controls appear together. The prompt respects Reduce Motion.

The launcher icon and the call-to-action both open `FeaturePortal.FeatureListView` in a sheet. The close button dismisses this invitation. “Don't show again” opts the user out of future automatic invitations.

## Quick Start

```swift
import FeaturePortal

@main
struct MyApp: App {
    init() {
        FeaturePortal.configure(apiKey: "your-api-key")
        FeaturePortal.logAppLaunch()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .featurePrompt()
        }
    }
}
```

Then, whenever the user does something meaningful in your app:

```swift
FeaturePortal.logSignificantEvent()
```

That's it. The SDK handles the rest — tracking, eligibility, presentation, cooldowns, and opt-out.

## Engagement Signals

The prompt requires **all** of these conditions to be met simultaneously (AND logic):

| Signal | Default | Description |
|--------|---------|-------------|
| App launches | >= 5 | User has opened the app multiple times |
| Days since install | >= 7 | User is not brand new |
| Significant events | >= 3 | User has done meaningful things (you define what's meaningful) |
| Recent sessions (14-day window) | >= 3 | User is currently active |
| Cooldown | 30 days | Minimum gap between prompts |
| Annual cap | 12 | Max prompts per rolling 365-day period |

### What counts as a "significant event"?

You decide. Call `FeaturePortal.logSignificantEvent()` when the user completes actions that indicate real engagement. Examples:

- Completed a purchase
- Finished onboarding
- Used a core feature for the first time
- Reached a milestone
- Created content

## Custom Configuration

Pass a `FeaturePromptConfiguration` to customize thresholds:

```swift
var config = FeaturePromptConfiguration(
    minAppLaunchCount: 10,          // More launches required
    minDaysSinceFirstLaunch: 14,    // Wait 2 weeks
    minSignificantEventCount: 5,    // More engagement needed
    cooldownDays: 14,               // Show every 2 weeks
    maxPromptsPerYear: 12           // Up to monthly
)

FeaturePortal.configure(apiKey: "your-api-key", promptConfiguration: config)
```

All parameters have sensible defaults — you only need to override what you want to change.

### Disabling the Prompt

Pass `nil` to disable automatic invitations. Hosts can still open the board or present a prompt from an explicit user action.

```swift
FeaturePortal.configure(apiKey: "your-api-key", promptConfiguration: nil)
```

## Custom Messages

The host can customize the invitation and button title.

```swift
ContentView()
    .featurePrompt(
        message: "We'd love your input!",
        ctaText: "Suggest a Feature"
    )
```

## Launcher artwork

Apply `.featurePortalLauncherStyle` after `.featurePrompt()` on the same container to style the invitation icon and its standalone launchers. The built-in icons are `.portal`, `.bulb`, `.chat`, and `.sparkles`. Choose `.roundedSquare` or `.circle` and supply optional SwiftUI colors for the tile and artwork.

```swift
ContentView()
    .featurePrompt()
    .featurePortalLauncherStyle(
        icon: .custom(Image("FeedbackLogo").renderingMode(.original)),
        shape: .circle,
        background: .indigo
    )
```

Setting only the background automatically selects black or white for contrast. Supply a foreground for an exact brand treatment. A custom image fits inside the tile with its original aspect ratio. Use `.renderingMode(.template)` and `foreground:` for a tinted asset, or pass an SF Symbol with `.custom(Image(systemName: "paperplane.fill"))`.

## Manual Invocation (forceShow)

To invite feedback from a settings screen or another explicit action, use the SDK's launcher button and the `forceShow` binding.

```swift
struct SettingsView: View {
    @State private var showPrompt = false

    var body: some View {
        Form {
            FeaturePortal.LauncherButton { showPrompt = true }
        }
        .featurePrompt(forceShow: $showPrompt)
    }
}
```

Setting `forceShow` to `true` presents the invitation immediately and bypasses automatic eligibility checks. The binding resets to `false` after handling the request.

You can combine `forceShow` with custom messages:

```swift
.featurePrompt(
    message: "You just hit a milestone! Got ideas for what's next?",
    ctaText: "Suggest a Feature",
    forceShow: $showPrompt
)
```

## Dismiss Interactions

- Swipe down on the launcher icon or select the close button to dismiss the invitation.
- Select “Don't show again” to opt out of future automatic invitations.
- After opening the board, drag the sheet down on iOS or select Done on macOS to return to the host.

## User Opt-Out

When a user selects “Don't show again,” the SDK remembers their preference for automatic invitations. You can provide a way to re-enable them from settings.

```swift
// Re-enable prompts (e.g., from a settings toggle)
FeaturePortal.promptTrigger?.resetOptOut()

// Check current opt-out status
let isOptedOut = FeaturePortal.promptTrigger?.isOptedOut ?? false
```

## API Reference

### FeaturePortal (Static Methods)

| Method | Description |
|--------|-------------|
| `configure(apiKey:promptConfiguration:)` | Initialize the SDK. Prompt configuration is optional (defaults included). |
| `logAppLaunch()` | Log an app launch. Call once per launch in your `App.init` or `AppDelegate`. |
| `logSignificantEvent()` | Log a meaningful user action. |
| `promptTrigger` | Access the shared `FeaturePromptTrigger` instance (read-only). |

### FeaturePromptConfiguration

| Property | Type | Default | Description |
|----------|------|---------|-------------|
| `minAppLaunchCount` | `Int` | 5 | Minimum app launches |
| `minDaysSinceFirstLaunch` | `Int` | 7 | Minimum days since first launch |
| `minSignificantEventCount` | `Int` | 3 | Minimum significant events |
| `minRecentSessionCount` | `Int` | 3 | Minimum sessions in recent window |
| `recentSessionWindowDays` | `Int` | 14 | Days in "recent" session window |
| `cooldownDays` | `Int` | 30 | Minimum days between prompts |
| `maxPromptsPerYear` | `Int` | 12 | Max prompts per 365-day period |

### FeaturePromptTrigger

| Method / Property | Description |
|-------------------|-------------|
| `shouldShowPrompt() -> Bool` | Check eligibility (used internally by the modifier) |
| `recordPromptShown()` | Record that the prompt was displayed |
| `userDidOptOut()` | Permanently suppress the prompt |
| `resetOptOut()` | Re-enable after opt-out |
| `resetAllData()` | Clear all engagement data (useful for testing / logout) |
| `isOptedOut: Bool` | Whether the user opted out |
| `totalPromptsShown: Int` | Total prompts shown to date |
| `currentLaunchCount: Int` | Current app launch count |
| `currentSignificantEventCount: Int` | Current significant event count |

### View Modifier

```swift
.featurePrompt(
    message: String = "Help shape this app!",
    ctaText: String = "Share a Feature Request",
    forceShow: Binding<Bool> = .constant(false)
)
```

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `message` | `String` | `"Help shape this app!"` | Invitation displayed beside the launcher icon |
| `ctaText` | `String` | `"Share a Feature Request"` | Label on the call-to-action button |
| `forceShow` | `Binding<Bool>` | `.constant(false)` | Set to `true` to show the invitation immediately, bypassing eligibility. Resets to `false` after triggering. |

## Data Storage

All engagement data is stored in a dedicated `UserDefaults` suite (`com.featureportal.engagement`), keeping it isolated from your app's standard `UserDefaults`. Data is local-only and never sent to any server.

## Testing

### Using forceShow (simplest)

During development, use the `forceShow` binding to preview the invitation on demand.

```swift
struct DebugView: View {
    @State private var trigger = false

    var body: some View {
        Form {
            Button("Preview feedback prompt") { trigger = true }
        }
        .featurePrompt(forceShow: $trigger)
    }
}
```

### Resetting engagement data

Use `resetAllData()` to clear all persisted engagement state:

```swift
#if DEBUG
FeaturePortal.promptTrigger?.resetAllData()
#endif
```

### Lowering thresholds

To make the automatic prompt appear immediately, configure with minimal thresholds:

```swift
#if DEBUG
let config = FeaturePromptConfiguration(
    minAppLaunchCount: 1,
    minDaysSinceFirstLaunch: 0,
    minSignificantEventCount: 0,
    minRecentSessionCount: 1,
    cooldownDays: 0,
    maxPromptsPerYear: 999
)
FeaturePortal.configure(apiKey: "test-key", promptConfiguration: config)
FeaturePortal.logAppLaunch()
FeaturePortal.logSignificantEvent()
#endif
```
