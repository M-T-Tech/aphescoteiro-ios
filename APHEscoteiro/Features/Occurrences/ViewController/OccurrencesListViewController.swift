import Foundation
import Observation

@MainActor
protocol OccurrencesListDisplayLogic: AnyObject {
    func displayLoad(viewModel: OccurrencesList.Load.ViewModel)
}

@MainActor
@Observable
final class OccurrencesListViewController: OccurrencesListDisplayLogic {
    private(set) var state: LoadState<OccurrencesList.Content> = .idle
    private(set) var draftBanner: OccurrencesList.DraftBanner?

    @ObservationIgnored var interactor: OccurrencesListBusinessLogic?

    func onAppear() {
        if state.value == nil { state = .loading }
        Task { await interactor?.load(request: .init()) }
    }

    func refresh() async {
        await interactor?.load(request: .init())
    }

    func displayLoad(viewModel: OccurrencesList.Load.ViewModel) {
        draftBanner = viewModel.draftBanner
        if case .failed = viewModel.state, state.value != nil { return }
        state = viewModel.state
    }
}

@MainActor
protocol OccurrenceDetailDisplayLogic: AnyObject {
    func displayLoad(viewModel: OccurrenceDetail.Load.ViewModel)
}

@MainActor
@Observable
final class OccurrenceDetailViewController: OccurrenceDetailDisplayLogic {
    let occurrenceID: UUID
    private(set) var state: LoadState<OccurrenceDetail.Content> = .idle

    @ObservationIgnored var interactor: OccurrenceDetailBusinessLogic?

    init(occurrenceID: UUID) {
        self.occurrenceID = occurrenceID
    }

    func onAppear() {
        guard case .idle = state else { return }
        load()
    }

    func load() {
        state = .loading
        let request = OccurrenceDetail.Load.Request(occurrenceID: occurrenceID)
        Task { await interactor?.load(request: request) }
    }

    func displayLoad(viewModel: OccurrenceDetail.Load.ViewModel) {
        state = viewModel.state
    }
}
