import Foundation
import Observation

@MainActor
protocol ActivityDetailDisplayLogic: AnyObject {
    func displayLoad(viewModel: ActivityDetail.Load.ViewModel)
    func displayAct(viewModel: ActivityDetail.Act.ViewModel)
}

@MainActor
@Observable
final class ActivityDetailViewController: ActivityDetailDisplayLogic {
    let activityID: UUID
    private(set) var state: LoadState<ActivityDetail.Content> = .idle
    private(set) var isActing = false
    var isDeclineConfirmationPresented = false
    var toast: ToastMessage?

    @ObservationIgnored var interactor: ActivityDetailBusinessLogic?

    init(activityID: UUID) {
        self.activityID = activityID
    }

    func onAppear() {
        guard case .idle = state else { return }
        load()
    }

    func load() {
        if state.value == nil { state = .loading }
        let request = ActivityDetail.Load.Request(activityID: activityID)
        Task { await interactor?.load(request: request) }
    }

    func accept(invitationID: UUID) { perform(.accept(invitationID: invitationID)) }
    func decline(invitationID: UUID) { perform(.decline(invitationID: invitationID)) }
    func requestParticipation() { perform(.requestParticipation) }

    private func perform(_ kind: ActivityDetail.Act.Kind) {
        guard !isActing else { return }
        isActing = true
        let request = ActivityDetail.Act.Request(activityID: activityID, kind: kind)
        Task { await interactor?.act(request: request) }
    }

    // MARK: - ActivityDetailDisplayLogic

    func displayLoad(viewModel: ActivityDetail.Load.ViewModel) {
        state = viewModel.state
    }

    func displayAct(viewModel: ActivityDetail.Act.ViewModel) {
        isActing = false
        toast = viewModel.toast
        if viewModel.shouldReload { load() }
    }
}
