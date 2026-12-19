import Foundation
import Observation

@MainActor
protocol DashboardDisplayLogic: AnyObject {
    func displayLoad(viewModel: Dashboard.Load.ViewModel)
}

@MainActor
@Observable
final class DashboardViewController: DashboardDisplayLogic {
    private(set) var state: LoadState<Dashboard.Content> = .idle

    @ObservationIgnored var interactor: DashboardBusinessLogic?

    func onAppear() {
        guard case .idle = state else { return }
        state = .loading
        Task { await interactor?.load(request: .init()) }
    }

    func retry() {
        state = .loading
        Task { await interactor?.load(request: .init()) }
    }

    /// Recarrega sem trocar o conteúdo atual por um spinner (pull-to-refresh).
    func refresh() async {
        await interactor?.load(request: .init())
    }

    func displayLoad(viewModel: Dashboard.Load.ViewModel) {
        // Mantém o conteúdo anterior se uma atualização em segundo plano falhar.
        if case .failed = viewModel.state, state.value != nil { return }
        state = viewModel.state
    }
}
