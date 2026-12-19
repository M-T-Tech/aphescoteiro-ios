import Foundation
import Observation

@MainActor
protocol MedicalRecordDisplayLogic: AnyObject {
    func displayLoad(viewModel: MedicalRecordScene.Load.ViewModel)
}

@MainActor
@Observable
final class MedicalRecordViewController: MedicalRecordDisplayLogic {
    let registrationNumber: String
    let participantName: String
    private(set) var state: LoadState<MedicalRecordScene.Content> = .idle

    @ObservationIgnored var interactor: MedicalRecordBusinessLogic?

    init(registrationNumber: String, participantName: String) {
        self.registrationNumber = registrationNumber
        self.participantName = participantName
    }

    func onAppear() {
        guard case .idle = state else { return }
        load()
    }

    func load() {
        state = .loading
        let request = MedicalRecordScene.Load.Request(registrationNumber: registrationNumber)
        Task { await interactor?.load(request: request) }
    }

    /// Dados sensíveis não ficam em memória depois que a tela sai.
    func onDisappear() {
        state = .idle
    }

    func displayLoad(viewModel: MedicalRecordScene.Load.ViewModel) {
        state = viewModel.state
    }
}
