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

/// Atraso simulado dos Workers de mock. Por padrão é curto (~10% do valor) para o app
/// ficar ágil no dia a dia; passe `-slowNetwork` nos argumentos do scheme para simular
/// rede de acampamento e testar os estados de carregamento.
enum MockLatency {
    static let factor: Double = ProcessInfo.processInfo.arguments.contains("-slowNetwork") ? 1 : 0.1

    static func wait(_ range: ClosedRange<Int> = 350...800) async throws {
        let milliseconds = Double(Int.random(in: range)) * factor
        try await Task.sleep(for: .milliseconds(Int(milliseconds)))
    }
}
