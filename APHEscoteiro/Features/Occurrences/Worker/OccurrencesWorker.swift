import Foundation

protocol OccurrencesWorkerProtocol {
    func fetchMyOccurrences() async throws -> [Occurrence]
    func fetchOccurrence(id: UUID) async throws -> Occurrence
    /// `idempotencyKey` é reutilizada em todas as tentativas do mesmo atendimento,
    /// para um reenvio após falha de rede não duplicar o registro.
    func createOccurrence(_ body: CreateOccurrenceBody, idempotencyKey: UUID) async throws -> Occurrence
}

final class OccurrencesWorker: OccurrencesWorkerProtocol {
    private let api: APIClientProtocol

    init(api: APIClientProtocol) {
        self.api = api
    }

    func fetchMyOccurrences() async throws -> [Occurrence] {
        try await api.request(.get("/api/occurrences", query: [URLQueryItem(name: "mine", value: "true")]),
                              as: [Occurrence].self)
    }

    func fetchOccurrence(id: UUID) async throws -> Occurrence {
        try await api.request(.get("/api/occurrences/\(id.uuidString)"), as: Occurrence.self)
    }

    func createOccurrence(_ body: CreateOccurrenceBody, idempotencyKey: UUID) async throws -> Occurrence {
        let endpoint = try Endpoint.post("/api/occurrences", body: body,
                                         headers: ["Idempotency-Key": idempotencyKey.uuidString])
        return try await api.request(endpoint, as: Occurrence.self)
    }
}

final class MockOccurrencesWorker: OccurrencesWorkerProtocol {
    private let store: MockStore
    private var createdByKey: [UUID: Occurrence] = [:]

    init(store: MockStore) {
        self.store = store
    }

    func fetchMyOccurrences() async throws -> [Occurrence] {
        try await MockLatency.wait()
        return await store.occurrences.sorted { $0.occurredAt > $1.occurredAt }
    }

    func fetchOccurrence(id: UUID) async throws -> Occurrence {
        try await MockLatency.wait(250...500)
        guard let occurrence = await store.occurrences.first(where: { $0.id == id }) else { throw APIError.notFound }
        return occurrence
    }

    func createOccurrence(_ body: CreateOccurrenceBody, idempotencyKey: UUID) async throws -> Occurrence {
        try await MockLatency.wait(700...1200)
        if body.chiefComplaint.contains("#offline") { throw APIError.offline }
        if let existing = createdByKey[idempotencyKey] { return existing }

        let participant = await store.participants.first { $0.registrationNumber == body.participantRegistrationNumber }
        let activity = try await store.activity(id: body.activityId)
        let occurrence = Occurrence(
            id: UUID(),
            participant: ParticipantSummary(registrationNumber: body.participantRegistrationNumber,
                                            name: participant?.name ?? "Participante"),
            activity: ActivitySummary(id: activity.id, name: activity.name),
            occurredAt: body.occurredAt, type: body.type,
            chiefComplaint: body.chiefComplaint, initialDescription: body.initialDescription,
            procedures: body.procedures, interventions: body.interventions,
            vitalSigns: body.vitalSigns, referral: body.referral, finalNotes: body.finalNotes,
            registeredBy: MockData.user().name, createdAt: .now)
        createdByKey[idempotencyKey] = occurrence
        await store.addOccurrence(occurrence)
        return occurrence
    }
}
