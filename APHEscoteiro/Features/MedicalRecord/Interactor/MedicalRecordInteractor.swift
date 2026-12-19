import Foundation

@MainActor
protocol MedicalRecordBusinessLogic: AnyObject {
    func load(request: MedicalRecordScene.Load.Request) async
}

@MainActor
final class MedicalRecordInteractor: MedicalRecordBusinessLogic {
    private let presenter: MedicalRecordPresentationLogic
    private let worker: MedicalRecordWorkerProtocol

    init(presenter: MedicalRecordPresentationLogic, worker: MedicalRecordWorkerProtocol) {
        self.presenter = presenter
        self.worker = worker
    }

    func load(request: MedicalRecordScene.Load.Request) async {
        do {
            let record = try await worker.fetchMedicalRecord(registrationNumber: request.registrationNumber)
            presenter.presentLoad(response: .success(record))
        } catch {
            presenter.presentLoad(response: .failure(error))
        }
    }
}
