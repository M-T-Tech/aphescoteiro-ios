import Foundation

/// "Backend" em memória compartilhado pelos Workers de mock, para que aceitar um convite
/// ou registrar um atendimento apareça nas outras telas.
actor MockStore {
    private(set) var activities = MockData.activities
    private(set) var invitations = MockData.invitations
    private(set) var occurrences = MockData.occurrences
    let participants = MockData.participants
    let medicalRecords = MockData.medicalRecords

    func activity(id: UUID) throws -> Activity {
        guard let activity = activities.first(where: { $0.id == id }) else { throw APIError.notFound }
        return activity
    }

    func setMembership(activityID: UUID, status: MembershipStatus) {
        guard let index = activities.firstIndex(where: { $0.id == activityID }) else { return }
        var membership = activities[index].myMembership ?? Membership(status: status, role: nil, permissions: [])
        membership.status = status
        membership.invitationId = nil
        if status == .approved {
            membership.permissions = ["participants.read", "medical_record.read", "occurrences.write"]
        }
        activities[index].myMembership = membership
    }

    func removeInvitation(id: UUID) -> Invitation? {
        guard let index = invitations.firstIndex(where: { $0.id == id }) else { return nil }
        return invitations.remove(at: index)
    }

    func addOccurrence(_ occurrence: Occurrence) {
        occurrences.insert(occurrence, at: 0)
    }
}

enum MockLatency {
    static func wait(_ range: ClosedRange<Int> = 350...800) async throws {
        try await Task.sleep(for: .milliseconds(Int.random(in: range)))
    }
}
