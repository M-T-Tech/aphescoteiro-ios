import Foundation
import Observation

@MainActor
protocol ParticipantSearchDisplayLogic: AnyObject {
    func displaySearch(viewModel: ParticipantSearch.Search.ViewModel)
}

@MainActor
@Observable
final class ParticipantSearchViewController: ParticipantSearchDisplayLogic {
    var query = ""
    private(set) var state: ParticipantSearch.State = .hint

    @ObservationIgnored var interactor: ParticipantSearchBusinessLogic?
    @ObservationIgnored private var searchTask: Task<Void, Never>?

    /// Debounce de 250 ms para não consultar a cada tecla.
    func queryDidChange() {
        searchTask?.cancel()
        let request = ParticipantSearch.Search.Request(query: query)
        searchTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(250))
            guard !Task.isCancelled else { return }
            await self?.interactor?.search(request: request)
        }
    }

    func submit() {
        searchTask?.cancel()
        let request = ParticipantSearch.Search.Request(query: query)
        Task { await interactor?.search(request: request) }
    }

    func clear() {
        query = ""
        searchTask?.cancel()
        state = .hint
    }

    func displaySearch(viewModel: ParticipantSearch.Search.ViewModel) {
        // Ignora respostas de buscas antigas.
        guard viewModel.query == query else { return }
        state = viewModel.state
    }
}
