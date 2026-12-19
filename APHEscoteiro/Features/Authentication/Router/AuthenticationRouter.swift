import SwiftUI

/// Monta a cena VIP (configurator) e define a navegação da funcionalidade.
/// Após o login, a troca para a tab bar é feita pelo AppRootView ao observar a sessão.
@MainActor
enum AuthenticationRouter {
    static func makeLogin(container: DependencyContainer) -> LoginView {
        let viewController = LoginViewController()
        let presenter = LoginPresenter()
        let interactor = LoginInteractor(presenter: presenter, worker: container.authWorker, session: container.session)
        presenter.viewController = viewController
        viewController.interactor = interactor
        return LoginView(viewController: viewController)
    }
}
