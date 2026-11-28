import Testing
import Foundation
@testable import FeaturePortal

// MARK: - FP-3: PathSegment validation (server-id URL-injection guard)

@Suite("PathSegment validation")
struct PathSegmentTests {

    @Test("Accepts well-formed resource ids", arguments: [
        "abc123",
        "550e8400-e29b-41d4-a716-446655440000", // UUID
        "01ARZ3NDEKTSV4RRFFQ69G5FAV",            // ULID
        "feature_wish-42",
        "A.B.C",
        "1",
        String(repeating: "a", count: 128),      // max length
    ])
    func acceptsValidIds(_ id: String) throws {
        let segment = try PathSegment(id)
        #expect(segment.rawValue == id)
    }

    @Test("Rejects path-traversal and separator payloads", arguments: [
        "x/../../app-users",   // the audited traversal payload
        "..",
        ".",
        "a/b",                 // embedded separator
        "../secret",
        "%2e%2e%2f",           // pre-encoded traversal
        "a\\b",                // backslash
    ])
    func rejectsTraversal(_ id: String) {
        #expect(throws: (any Error).self) {
            _ = try PathSegment(id)
        }
    }

    @Test("Rejects empty, oversized, and metacharacter ids", arguments: [
        "",
        String(repeating: "a", count: 129),       // over max length
        "id with spaces",
        "id?query=1",
        "id#frag",
        "id\nnewline",
        "café",                                    // non-ASCII
        "a;b",
    ])
    func rejectsMalformed(_ id: String) {
        #expect(throws: (any Error).self) {
            _ = try PathSegment(id)
        }
    }

    @Test("A rejected id cannot round-trip into a URL path")
    func rejectedIdNeverReachesURL() throws {
        // Guard behavior contract: the traversal payload must throw before any
        // URL is built, so the sink `appending(path:)` is never reached with it.
        let payload = "x/../../app-users"
        #expect(throws: (any Error).self) {
            _ = try PathSegment(payload)
        }
    }
}
