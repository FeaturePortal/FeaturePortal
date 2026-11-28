import os

/// Central, redacting loggers for the FeaturePortal SDK.
///
/// All logging in the SDK routes through the unified logging system rather than
/// `print()`. This matters for security: `print()` output is not rate-limited,
/// not structured, and (in some launch configurations) ends up in captured logs
/// verbatim — which previously leaked the API key, the per-device user id, and
/// full response bodies. `Logger` defaults interpolated values to `.private`, so
/// any value logged without an explicit `.public` privacy level is elided in
/// release builds. Only log non-sensitive, `.public`-marked shape data (paths,
/// status codes); never log headers, request/response bodies, or errors that may
/// embed server-supplied strings or PII.
enum FeaturePortalLog {
    static let networking = Logger(subsystem: "com.featureportal.sdk", category: "networking")
    static let ui = Logger(subsystem: "com.featureportal.sdk", category: "ui")
}
