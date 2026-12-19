import SwiftUI

@MainActor
enum MedicalRecordRouter {
    static func makeMedicalRecord(container: DependencyContainer, registrationNumber: String,
                                  participantName: String) -> MedicalRecordView {
        let viewController = MedicalRecordViewController(registrationNumber: registrationNumber, participantName: participantName)
        let presenter = MedicalRecordPresenter()
        let interactor = MedicalRecordInteractor(presenter: presenter, worker: container.medicalRecordWorker)
        presenter.viewController = viewController
        viewController.interactor = interactor
        return MedicalRecordView(viewController: viewController)
    }
}
