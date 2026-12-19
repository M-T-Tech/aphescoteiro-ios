import Foundation
import Observation

@MainActor
protocol ParticipantProfileDisplayLogic: AnyObject {
    func displayLoad(viewModel: ParticipantProfile.Load.ViewModel)
}

@MainActor
@Observable
final class ParticipantProfileViewController: ParticipantProfileDisplayLogic {
    let registrationNumber: String
    private(set) var state: LoadState<ParticipantProfile.Content> = .idle

    @ObservationIgnored var interactor: ParticipantProfileBusinessLogic?

    init(registrationNumber: String) {
        self.registrationNumber = registrationNumber
    }

    func onAppear() {
        guard case .idle = state else { return }
        load()
    }

    func load() {
        if state.value == nil { state = .loading }
        let request = ParticipantProfile.Load.Request(registrationNumber: registrationNumber)
        Task { await interactor?.load(request: request) }
    }

    func displayLoad(viewModel: ParticipantProfile.Load.ViewModel) {
        if case .failed = viewModel.state, state.value != nil { return }
        state = viewModel.state
    }
}

@MainActor
protocol ActivityParticipantsDisplayLogic: AnyObject {
    func displayLoad(viewModel: ActivityParticipants.Load.ViewModel)
}

@MainActor
@Observable
final class ActivityParticipantsViewController: ActivityParticipantsDisplayLogic {
    let activityID: UUID
    let activityName: String
    var filter = ""
    private(set) var state: LoadState<ActivityParticipants.Content> = .idle

    @ObservationIgnored var interactor: ActivityParticipantsBusinessLogic?

    init(activityID: UUID, activityName: String) {
        self.activityID = activityID
        self.activityName = activityName
    }

    /// Filtro local por nome ou registro (a lista já veio do backend).
    var filteredRows: [ParticipantRowViewModel] {
        guard let rows = state.value?.rows else { return [] }
        let term = filter.trimmed
        guard !term.isEmpty else { return rows }
        return rows.filter {
            $0.name.localizedStandardContains(term) || $0.id.contains(term)
        }
    }

    func onAppear() {
        guard case .idle = state else { return }
        load()
    }

    func load() {
        state = .loading
        let request = ActivityParticipants.Load.Request(activityID: activityID)
        Task { await interactor?.load(request: request) }
    }

    func displayLoad(viewModel: ActivityParticipants.Load.ViewModel) {
        state = viewModel.state
    }
}
