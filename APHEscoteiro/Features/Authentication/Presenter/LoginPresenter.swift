import Foundation

@MainActor
protocol LoginPresentationLogic: AnyObject {
    func presentSubmit(response: Login.Submit.Response)
    func presentPasswordReset(response: Login.PasswordReset.Response)
}

@MainActor
final class LoginPresenter: LoginPresentationLogic {
    weak var viewController: LoginDisplayLogic?

    func presentSubmit(response: Login.Submit.Response) {
        let viewModel: Login.Submit.ViewModel
        switch response {
        case .success:
            viewModel = .init(emailError: nil, passwordError: nil, generalError: nil, didSucceed: true)
        case let .validationFailed(invalidEmail, emptyPassword):
            viewModel = .init(emailError: invalidEmail ? "Informe um e-mail válido." : nil,
                              passwordError: emptyPassword ? "Informe sua senha." : nil,
                              generalError: nil, didSucceed: false)
        case .failure(let error):
            viewModel = .init(emailError: nil, passwordError: nil,
                              generalError: ErrorPresentation.message(for: error), didSucceed: false)
        }
        viewController?.displaySubmit(viewModel: viewModel)
    }

    func presentPasswordReset(response: Login.PasswordReset.Response) {
        let viewModel: Login.PasswordReset.ViewModel
        switch response {
        case .sent(let email):
            viewModel = .init(message: "Se \(email) estiver cadastrado, você receberá as instruções para criar uma nova senha.",
                              isError: false)
        case .invalidEmail:
            viewModel = .init(message: "Informe um e-mail válido.", isError: true)
        case .failure(let error):
            viewModel = .init(message: ErrorPresentation.message(for: error), isError: true)
        }
        viewController?.displayPasswordReset(viewModel: viewModel)
    }
}
