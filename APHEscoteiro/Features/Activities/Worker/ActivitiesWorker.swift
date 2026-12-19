import Foundation

protocol ActivitiesWorkerProtocol {
    func fetchActivities(scope: ActivityScope) async throws -> [Activity]
    func fetchActivity(id: UUID) async throws -> Activity
    func fetchMembers(activityID: UUID) async throws -> [ActivityMember]
    func fetchInvitations() async throws -> [Invitation]
    func acceptInvitation(id: UUID) async throws
    func declineInvitation(id: UUID) async throws
    func requestParticipation(activityID: UUID) async throws
}

final class ActivitiesWorker: ActivitiesWorkerProtocol {
    private let api: APIClientProtocol

    init(api: APIClientProtocol) {
        self.api = api
    }

    func fetchActivities(scope: ActivityScope) async throws -> [Activity] {
        try await api.request(.get("/api/activities", query: [URLQueryItem(name: "scope", value: scope.rawValue)]),
                              as: [Activity].self)
    }

    func fetchActivity(id: UUID) async throws -> Activity {
        try await api.request(.get("/api/activities/\(id.uuidString)"), as: Activity.self)
    }

    func fetchMembers(activityID: UUID) async throws -> [ActivityMember] {
        try await api.request(.get("/api/activities/\(activityID.uuidString)/members"), as: [ActivityMember].self)
    }

    func fetchInvitations() async throws -> [Invitation] {
        try await api.request(.get("/api/me/invitations"), as: [Invitation].self)
    }

    func acceptInvitation(id: UUID) async throws {
        try await api.requestVoid(.post("/api/invitations/\(id.uuidString)/accept"))
    }

    func declineInvitation(id: UUID) async throws {
        try await api.requestVoid(.post("/api/invitations/\(id.uuidString)/decline"))
    }

    func requestParticipation(activityID: UUID) async throws {
        try await api.requestVoid(.post("/api/activities/\(activityID.uuidString)/requests"))
    }
}

final class MockActivitiesWorker: ActivitiesWorkerProtocol {
    private let store: MockStore

    init(store: MockStore) {
        self.store = store
    }

    func fetchActivities(scope: ActivityScope) async throws -> [Activity] {
        try await MockLatency.wait()
        let activities = await store.activities
        switch scope {
        case .mine:
            return activities.filter { activity in
                guard let status = activity.myMembership?.status else { return false }
                return status == .approved || status == .requested
            }
        case .available:
            return activities.filter { $0.status != .finished && $0.myMembership?.status != .approved }
        }
    }

    func fetchActivity(id: UUID) async throws -> Activity {
        try await MockLatency.wait()
        return try await store.activity(id: id)
    }

    func fetchMembers(activityID: UUID) async throws -> [ActivityMember] {
        try await MockLatency.wait(150...300)
        let activity = try await store.activity(id: activityID)
        return Array(MockData.members.prefix(activity.aphTeamCount))
    }

    func fetchInvitations() async throws -> [Invitation] {
        try await MockLatency.wait(150...300)
        return await store.invitations
    }

    func acceptInvitation(id: UUID) async throws {
        try await MockLatency.wait()
        guard let invitation = await store.removeInvitation(id: id) else { throw APIError.notFound }
        await store.setMembership(activityID: invitation.activityId, status: .approved)
    }

    func declineInvitation(id: UUID) async throws {
        try await MockLatency.wait()
        guard let invitation = await store.removeInvitation(id: id) else { throw APIError.notFound }
        await store.setMembership(activityID: invitation.activityId, status: .declined)
    }

    func requestParticipation(activityID: UUID) async throws {
        try await MockLatency.wait()
        await store.setMembership(activityID: activityID, status: .requested)
    }
}
