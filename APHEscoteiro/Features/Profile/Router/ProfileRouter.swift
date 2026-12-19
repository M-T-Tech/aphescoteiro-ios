import SwiftUI

@MainActor
enum ProfileRouter {
    static func makeProfile(container: DependencyContainer) -> ProfileView {
        let viewController = ProfileViewController()
        let presenter = ProfilePresenter()
        let interactor = ProfileInteractor(presenter: presenter, worker: container.authWorker,
                                           session: container.session, draftStore: container.draftStore)
        presenter.viewController = viewController
        viewController.interactor = interactor
        return ProfileView(viewController: viewController)
    }
}
