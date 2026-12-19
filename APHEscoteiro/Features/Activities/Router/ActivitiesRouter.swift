import SwiftUI

@MainActor
enum ActivitiesRouter {
    static func makeList(container: DependencyContainer) -> ActivitiesListView {
        let viewController = ActivitiesListViewController()
        let presenter = ActivitiesListPresenter()
        let interactor = ActivitiesListInteractor(presenter: presenter, worker: container.activitiesWorker)
        presenter.viewController = viewController
        viewController.interactor = interactor
        return ActivitiesListView(viewController: viewController)
    }

    static func makeDetail(container: DependencyContainer, activityID: UUID) -> ActivityDetailView {
        let viewController = ActivityDetailViewController(activityID: activityID)
        let presenter = ActivityDetailPresenter()
        let interactor = ActivityDetailInteractor(presenter: presenter, worker: container.activitiesWorker)
        presenter.viewController = viewController
        viewController.interactor = interactor
        return ActivityDetailView(viewController: viewController)
    }
}
