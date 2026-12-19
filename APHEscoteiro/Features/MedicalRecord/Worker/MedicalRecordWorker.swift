import Foundation

/// A ficha vem do PAXTU sempre intermediada pelo backend. Nada é guardado no aparelho.
protocol MedicalRecordWorkerProtocol {
    func fetchMedicalRecord(registrationNumber: String) async throws -> MedicalRecord
}

final class MedicalRecordWorker: MedicalRecordWorkerProtocol {
    private let api: APIClientProtocol

    init(api: APIClientProtocol) {
        self.api = api
    }

    func fetchMedicalRecord(registrationNumber: String) async throws -> MedicalRecord {
        try await api.request(.get("/api/participants/\(registrationNumber)/medical-record"), as: MedicalRecord.self)
    }
}

final class MockMedicalRecordWorker: MedicalRecordWorkerProtocol {
    private let store: MockStore

    init(store: MockStore) {
        self.store = store
    }

    func fetchMedicalRecord(registrationNumber: String) async throws -> MedicalRecord {
        try await MockLatency.wait(600...1200)
        if registrationNumber == "7890123" { throw APIError.paxtuUnavailable }
        guard let record = await store.medicalRecords[registrationNumber] else { throw APIError.medicalRecordUnavailable }
        return record
    }
}
