import Foundation
import Observation

@MainActor
protocol ActivitiesListDisplayLogic: AnyObject {
    func displayLoad(viewModel: ActivitiesList.Load.ViewModel)
    func displayRespondInvitation(viewModel: ActivitiesList.RespondInvitation.ViewModel)
}

@MainActor
@Observable
final class ActivitiesListViewController: ActivitiesListDisplayLogic {
    /// Alterado pelo seletor; a View chama `loadIfNeeded()` quando muda.
    var scope: ActivityScope = .mine
    private(set) var mineState: LoadState<ActivitiesList.Content> = .idle
    private(set) var availableState: LoadState<ActivitiesList.Content> = .idle
    private(set) var respondingInvitationID: UUID?
    var toast: ToastMessage?

    @ObservationIgnored var interactor: ActivitiesListBusinessLogic?

    var currentState: LoadState<ActivitiesList.Content> { scope == .mine ? mineState : availableState }

    func onAppear() {
        // Recarrega ao voltar do detalhe (a participação pode ter mudado).
        if currentState.value != nil {
            Task { await refresh() }
        } else {
            loadIfNeeded()
        }
    }

    func loadIfNeeded() {
        guard currentState.value == nil, !currentState.isLoading else { return }
        setState(.loading, for: scope)
        let request = ActivitiesList.Load.Request(scope: scope)
        Task { await interactor?.load(request: request) }
    }

    func retry() {
        setState(.idle, for: scope)
        loadIfNeeded()
    }

    func refresh() async {
        await interactor?.load(request: .init(scope: scope))
    }

    func respond(to invitation: ActivitiesList.InvitationViewModel, accept: Bool) {
        guard respondingInvitationID == nil else { return }
        respondingInvitationID = invitation.id
        let request = ActivitiesList.RespondInvitation.Request(invitationID: invitation.id,
                                                               activityName: invitation.activityName,
                                                               accept: accept)
        Task { await interactor?.respondInvitation(request: request) }
    }

    // MARK: - ActivitiesListDisplayLogic

    func displayLoad(viewModel: ActivitiesList.Load.ViewModel) {
        let previous = viewModel.scope == .mine ? mineState : availableState
        if case .failed = viewModel.state, previous.value != nil { return }
        setState(viewModel.state, for: viewModel.scope)
    }

    func displayRespondInvitation(viewModel: ActivitiesList.RespondInvitation.ViewModel) {
        respondingInvitationID = nil
        toast = viewModel.toast
        // A participação mudou nas duas listas.
        availableState = .idle
        Task { await refresh() }
    }

    private func setState(_ state: LoadState<ActivitiesList.Content>, for scope: ActivityScope) {
        switch scope {
        case .mine: mineState = state
        case .available: availableState = state
        }
    }
}
