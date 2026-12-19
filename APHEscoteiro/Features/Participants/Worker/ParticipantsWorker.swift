import Foundation

/// O backend restringe todas as consultas aos jovens das atividades em que o profissional
/// está aprovado e registra cada acesso (auditoria).
protocol ParticipantsWorkerProtocol {
    func search(query: String) async throws -> [Participant]
    func fetchParticipant(registrationNumber: String) async throws -> Participant
    func fetchOccurrences(registrationNumber: String) async throws -> [Occurrence]
    func fetchActivityParticipants(activityID: UUID) async throws -> [Participant]
}

final class ParticipantsWorker: ParticipantsWorkerProtocol {
    private let api: APIClientProtocol

    init(api: APIClientProtocol) {
        self.api = api
    }

    func search(query: String) async throws -> [Participant] {
        try await api.request(.get("/api/participants", query: [URLQueryItem(name: "query", value: query)]),
                              as: [Participant].self)
    }

    func fetchParticipant(registrationNumber: String) async throws -> Participant {
        try await api.request(.get("/api/participants/\(registrationNumber)"), as: Participant.self)
    }

    func fetchOccurrences(registrationNumber: String) async throws -> [Occurrence] {
        try await api.request(.get("/api/participants/\(registrationNumber)/occurrences"), as: [Occurrence].self)
    }

    func fetchActivityParticipants(activityID: UUID) async throws -> [Participant] {
        try await api.request(.get("/api/activities/\(activityID.uuidString)/participants"), as: [Participant].self)
    }
}

final class MockParticipantsWorker: ParticipantsWorkerProtocol {
    private let store: MockStore

    init(store: MockStore) {
        self.store = store
    }

    func search(query: String) async throws -> [Participant] {
        try await MockLatency.wait(250...550)
        let normalized = query.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current)
        return await store.participants.filter {
            $0.registrationNumber.contains(query)
                || $0.name.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: .current).contains(normalized)
        }
    }

    func fetchParticipant(registrationNumber: String) async throws -> Participant {
        try await MockLatency.wait()
        guard let participant = await store.participants.first(where: { $0.registrationNumber == registrationNumber }) else {
            throw APIError.notFound
        }
        return participant
    }

    func fetchOccurrences(registrationNumber: String) async throws -> [Occurrence] {
        try await MockLatency.wait(200...400)
        return await store.occurrences
            .filter { $0.participant.registrationNumber == registrationNumber }
            .sorted { $0.occurredAt > $1.occurredAt }
    }

    func fetchActivityParticipants(activityID: UUID) async throws -> [Participant] {
        try await MockLatency.wait()
        let activity = try await store.activity(id: activityID)
        guard activity.isApproved else { throw APIError.forbidden(nil) }
        return await store.participants.sorted { $0.name < $1.name }
    }
}
