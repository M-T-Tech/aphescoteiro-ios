import Foundation

protocol DashboardWorkerProtocol {
    func fetchDashboard() async throws -> DashboardSummary
}

final class DashboardWorker: DashboardWorkerProtocol {
    private let api: APIClientProtocol

    init(api: APIClientProtocol) {
        self.api = api
    }

    func fetchDashboard() async throws -> DashboardSummary {
        try await api.request(.get("/api/me/dashboard"), as: DashboardSummary.self)
    }
}

final class MockDashboardWorker: DashboardWorkerProtocol {
    private let store: MockStore

    init(store: MockStore) {
        self.store = store
    }

    func fetchDashboard() async throws -> DashboardSummary {
        try await MockLatency.wait()
        let activities = await store.activities
        let invitations = await store.invitations
        let occurrences = await store.occurrences
        let approved = activities.filter { $0.isApproved && $0.status != .finished }
        return DashboardSummary(
            totalOccurrences: occurrences.count,
            linkedActivities: approved.count,
            pendingItems: invitations.count + activities.filter { $0.myMembership?.status == .requested }.count,
            currentActivity: approved.first { $0.status == .inProgress },
            recentOccurrences: Array(occurrences.sorted { $0.occurredAt > $1.occurredAt }.prefix(3))
        )
    }
}
