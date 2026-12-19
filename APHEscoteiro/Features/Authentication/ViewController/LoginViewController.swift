import Foundation
import Observation

@MainActor
protocol LoginDisplayLogic: AnyObject {
    func displaySubmit(viewModel: Login.Submit.ViewModel)
    func displayPasswordReset(viewModel: Login.PasswordReset.ViewModel)
}

/// Adaptador SwiftUI ↔ VIP: guarda o estado da tela e encaminha interações ao Interactor.
@MainActor
@Observable
final class LoginViewController: LoginDisplayLogic {
    var email = ""
    var password = ""
    var emailError: String?
    var passwordError: String?
    var generalError: String?
    var isLoading = false

    var isPasswordResetPresented = false
    var resetEmail = ""
    var isSendingReset = false
    var resetMessage: String?
    var resetIsError = false

    @ObservationIgnored var interactor: LoginBusinessLogic?

    func didTapLogin() {
        guard !isLoading else { return }
        isLoading = true
        generalError = nil
        let request = Login.Submit.Request(email: email, password: password)
        Task { await interactor?.submit(request: request) }
    }

    func didTapForgotPassword() {
        resetEmail = email
        resetMessage = nil
        isPasswordResetPresented = true
    }

    func didTapSendReset() {
        guard !isSendingReset else { return }
        isSendingReset = true
        let request = Login.PasswordReset.Request(email: resetEmail)
        Task { await interactor?.requestPasswordReset(request: request) }
    }

    // MARK: - LoginDisplayLogic

    func displaySubmit(viewModel: Login.Submit.ViewModel) {
        isLoading = false
        emailError = viewModel.emailError
        passwordError = viewModel.passwordError
        generalError = viewModel.generalError
        if viewModel.didSucceed { password = "" }
    }

    func displayPasswordReset(viewModel: Login.PasswordReset.ViewModel) {
        isSendingReset = false
        resetMessage = viewModel.message
        resetIsError = viewModel.isError
    }
}
