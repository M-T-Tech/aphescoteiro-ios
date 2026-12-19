import Foundation

@MainActor
protocol ProfileBusinessLogic: AnyObject {
    func load(request: Profile.Load.Request) async
    func changePassword(request: Profile.ChangePassword.Request) async
    func logout(request: Profile.Logout.Request) async
}

@MainActor
final class ProfileInteractor: ProfileBusinessLogic {
    static let minimumPasswordLength = 8

    private let presenter: ProfilePresentationLogic
    private let worker: AuthWorkerProtocol
    private let session: SessionManager
    private let draftStore: SecureDraftStore

    init(presenter: ProfilePresentationLogic, worker: AuthWorkerProtocol, session: SessionManager, draftStore: SecureDraftStore) {
        self.presenter = presenter
        self.worker = worker
        self.session = session
        self.draftStore = draftStore
    }

    func load(request: Profile.Load.Request) async {
        do {
            let user = try await worker.fetchMe()
            session.update(user)
            presenter.presentLoad(response: .success(user, hasPendingDraft: draftStore.hasDraft))
        } catch {
            presenter.presentLoad(response: .failure(error, cachedUser: session.currentUser, hasPendingDraft: draftStore.hasDraft))
        }
    }

    func changePassword(request: Profile.ChangePassword.Request) async {
        var issues: [Profile.PasswordField: Profile.ChangePassword.PasswordIssue] = [:]
        if request.current.isEmpty { issues[.current] = .empty }
        if request.new.count < Self.minimumPasswordLength {
            issues[.new] = request.new.isEmpty ? .empty : .tooShort
        } else if request.new == request.current {
            issues[.new] = .sameAsCurrent
        }
        if request.confirmation != request.new { issues[.confirmation] = .mismatch }

        guard issues.isEmpty else {
            presenter.presentChangePassword(response: .invalid(issues))
            return
        }
        do {
            try await worker.changePassword(current: request.current, new: request.new)
            presenter.presentChangePassword(response: .success)
        } catch {
            presenter.presentChangePassword(response: .failure(error))
        }
    }

    /// Encerra a sessão no backend, apaga tokens e qualquer rascunho local de atendimento.
    func logout(request: Profile.Logout.Request) async {
        await worker.logout()
        draftStore.clear()
        session.signOut()
    }
}
