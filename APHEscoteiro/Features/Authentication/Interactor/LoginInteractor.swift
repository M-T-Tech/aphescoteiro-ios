import Foundation

@MainActor
protocol LoginBusinessLogic: AnyObject {
    func submit(request: Login.Submit.Request) async
    func requestPasswordReset(request: Login.PasswordReset.Request) async
}

@MainActor
final class LoginInteractor: LoginBusinessLogic {
    private let presenter: LoginPresentationLogic
    private let worker: AuthWorkerProtocol
    private let session: SessionManager

    init(presenter: LoginPresentationLogic, worker: AuthWorkerProtocol, session: SessionManager) {
        self.presenter = presenter
        self.worker = worker
        self.session = session
    }

    func submit(request: Login.Submit.Request) async {
        let email = request.email.trimmed
        let invalidEmail = !Validators.isValidEmail(email)
        let emptyPassword = request.password.isEmpty
        guard !invalidEmail, !emptyPassword else {
            presenter.presentSubmit(response: .validationFailed(invalidEmail: invalidEmail, emptyPassword: emptyPassword))
            return
        }
        do {
            let user = try await worker.login(email: email, password: request.password)
            presenter.presentSubmit(response: .success(user))
            session.signIn(user)
        } catch {
            presenter.presentSubmit(response: .failure(error))
        }
    }

    func requestPasswordReset(request: Login.PasswordReset.Request) async {
        let email = request.email.trimmed
        guard Validators.isValidEmail(email) else {
            presenter.presentPasswordReset(response: .invalidEmail)
            return
        }
        do {
            try await worker.requestPasswordReset(email: email)
            presenter.presentPasswordReset(response: .sent(email: email))
        } catch {
            presenter.presentPasswordReset(response: .failure(error))
        }
    }
}
