import Testing
@testable import FeaturePortal

@Suite("Feedback board")
@MainActor
struct FeedbackBoardTests {
    @Test func filteringDoesNotHideRoadmapOrDetail() async throws {
        let model = FeaturePortalModel(useMockData: true)
        try await model.loadFeatureRequests()
        let request = try #require(model.roadmapRequests.first { $0.status == .inProgress })
        model.searchText = "No matching idea"

        #expect(model.featureRequests.isEmpty)
        #expect(model.roadmapRequests.contains { $0.id == request.id })
        #expect(model.request(withID: request.id) == request)
    }

    @Test func submittedRequestAppearsWithInitialVote() async throws {
        let model = FeaturePortalModel(useMockData: true)
        try await model.loadFeatureRequests()
        let idea = FeatureWishRequest(title: "Reading list", description: "Save things to read later.", authorEmail: nil)
        try await model.submitFeatureRequest(idea)
        try await model.loadFeatureRequests()

        let latest = try #require(model.featureRequests.first)
        #expect(latest.title == idea.title)
        #expect(latest.upvoteCount == 1)
        #expect(latest.upvotedByCurrentUser)
        #expect(model.canUndoVote(for: latest))
    }

    @Test func postedCommentCountSurvivesRefresh() async throws {
        let model = FeaturePortalModel(useMockData: true)
        try await model.loadFeatureRequests()
        let request = try #require(model.featureRequests.first)
        let posted = try await model.addComment("I would use this feature.", to: request)
        #expect(model.request(withID: request.id)?.commentCount == request.commentCount + 1)

        try await model.loadFeatureRequests()
        let comments = try await model.fetchComments(for: request)
        #expect(comments.contains { $0.id == posted.id })
        #expect(model.request(withID: request.id)?.commentCount == comments.count)
    }
}
