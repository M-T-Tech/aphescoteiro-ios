import SwiftUI

@MainActor
enum DashboardRouter {
    static func makeDashboard(container: DependencyContainer) -> DashboardView {
        let viewController = DashboardViewController()
        let presenter = DashboardPresenter()
        let interactor = DashboardInteractor(presenter: presenter, worker: container.dashboardWorker, session: container.session)
        presenter.viewController = viewController
        viewController.interactor = interactor
        return DashboardView(viewController: viewController)
    }
}
