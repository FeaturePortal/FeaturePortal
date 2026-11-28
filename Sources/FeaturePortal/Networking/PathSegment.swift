import Foundation

/// A resource identifier that is safe to interpolate into a URL path segment.
///
/// Server-supplied ids (feature-wish ids, comment ids) flow from decoded JSON into
/// URL construction like `feature-wishes/\(id)/upvote`. `URL.appending(path:)` does
/// **not** percent-encode `/` or `..`, so an id such as `x/../../app-users` would
/// silently redirect the request to a sibling endpoint. This wrapper enforces a
/// strict allowlist at the URL-construction boundary — the single choke point every
/// endpoint passes through — so a malformed or adversarial id can never reach the
/// network layer, regardless of which model decoded it.
///
/// Allowed: 1–128 chars of `[A-Za-z0-9._-]`. This covers UUIDs, ULIDs, numeric ids,
/// and slugs while excluding path separators, `..`, whitespace, and URL metacharacters.
struct PathSegment {
    let rawValue: String

    /// Characters permitted in a resource id. Deliberately excludes `/`, `.` runs,
    /// and everything outside a conservative id alphabet.
    private static let allowed = CharacterSet(charactersIn:
        "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789._-")

    private static let maxLength = 128

    /// Creates a validated segment, or throws `APIError.invalidResponse` if the id
    /// is empty, too long, contains a disallowed character, or is a traversal token.
    init(_ rawValue: String) throws {
        guard !rawValue.isEmpty,
              rawValue.count <= Self.maxLength,
              rawValue != ".", rawValue != "..",
              rawValue.unicodeScalars.allSatisfy({ Self.allowed.contains($0) })
        else {
            throw APIError.invalidResponse
        }
        self.rawValue = rawValue
    }
}
