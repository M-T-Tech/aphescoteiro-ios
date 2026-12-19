import XCTest
@testable import APHEscoteiro

@MainActor
final class LoginInteractorTests: XCTestCase {
    private var presenter: LoginPresenterSpy!
    private var worker: AuthWorkerStub!
    private var session: SessionManager!
    private var sut: LoginInteractor!

    override func setUp() async throws {
        presenter = LoginPresenterSpy()
        worker = AuthWorkerStub()
        session = SessionManager(tokenStore: InMemoryTokenStore())
        sut = LoginInteractor(presenter: presenter, worker: worker, session: session)
    }

    func testInvalidEmailDoesNotCallWorker() async {
        await sut.submit(request: .init(email: "sem-arroba", password: "123"))
        guard case let .validationFailed(invalidEmail, emptyPassword)? = presenter.submitResponse else {
            return XCTFail("Esperava falha de validação")
        }
        XCTAssertTrue(invalidEmail)
        XCTAssertFalse(emptyPassword)
        XCTAssertEqual(worker.loginCalls, 0)
    }

    func testSuccessfulLoginSignsIn() async {
        await sut.submit(request: .init(email: "  ana@aph.org.br ", password: "segredo"))
        XCTAssertEqual(worker.lastEmail, "ana@aph.org.br")
        XCTAssertEqual(session.currentUser, MockData.user())
        guard case .success? = presenter.submitResponse else { return XCTFail("Esperava sucesso") }
    }

    func testFailurePropagatesError() async {
        worker.error = APIError.invalidCredentials
        await sut.submit(request: .init(email: "ana@aph.org.br", password: "x"))
        guard case .failure? = presenter.submitResponse else { return XCTFail("Esperava falha") }
        XCTAssertNil(session.currentUser)
    }
}

@MainActor
final class LoginPresenterTests: XCTestCase {
    func testValidationMessages() {
        let display = LoginDisplaySpy()
        let sut = LoginPresenter()
        sut.viewController = display
        sut.presentSubmit(response: .validationFailed(invalidEmail: true, emptyPassword: true))
        XCTAssertEqual(display.submitViewModel?.emailError, "Informe um e-mail válido.")
        XCTAssertEqual(display.submitViewModel?.passwordError, "Informe sua senha.")
        XCTAssertEqual(display.submitViewModel?.didSucceed, false)
    }

    func testInvalidCredentialsMessage() {
        let display = LoginDisplaySpy()
        let sut = LoginPresenter()
        sut.viewController = display
        sut.presentSubmit(response: .failure(APIError.invalidCredentials))
        XCTAssertEqual(display.submitViewModel?.generalError, "E-mail ou senha incorretos.")
    }
}

// MARK: - Dublês

@MainActor
private final class LoginPresenterSpy: LoginPresentationLogic {
    var submitResponse: Login.Submit.Response?
    func presentSubmit(response: Login.Submit.Response) { submitResponse = response }
    func presentPasswordReset(response: Login.PasswordReset.Response) {}
}

@MainActor
private final class LoginDisplaySpy: LoginDisplayLogic {
    var submitViewModel: Login.Submit.ViewModel?
    func displaySubmit(viewModel: Login.Submit.ViewModel) { submitViewModel = viewModel }
    func displayPasswordReset(viewModel: Login.PasswordReset.ViewModel) {}
}

final class AuthWorkerStub: AuthWorkerProtocol {
    var loginCalls = 0
    var lastEmail: String?
    var error: Error?

    func login(email: String, password: String) async throws -> User {
        loginCalls += 1
        lastEmail = email
        if let error { throw error }
        return MockData.user()
    }

    func requestPasswordReset(email: String) async throws {}
    func fetchMe() async throws -> User { MockData.user() }
    func changePassword(current: String, new: String) async throws {}
    func logout() async {}
}
