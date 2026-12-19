import Foundation

@MainActor
protocol DashboardBusinessLogic: AnyObject {
    func load(request: Dashboard.Load.Request) async
}

@MainActor
final class DashboardInteractor: DashboardBusinessLogic {
    private let presenter: DashboardPresentationLogic
    private let worker: DashboardWorkerProtocol
    private let session: SessionManager

    init(presenter: DashboardPresentationLogic, worker: DashboardWorkerProtocol, session: SessionManager) {
        self.presenter = presenter
        self.worker = worker
        self.session = session
    }

    func load(request: Dashboard.Load.Request) async {
        do {
            let summary = try await worker.fetchDashboard()
            presenter.presentLoad(response: .success(summary, user: session.currentUser))
        } catch {
            presenter.presentLoad(response: .failure(error))
        }
    }
}
