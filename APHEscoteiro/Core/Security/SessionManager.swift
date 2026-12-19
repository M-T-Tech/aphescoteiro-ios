import Foundation
import Observation

@MainActor
@Observable
final class SessionManager {
    enum State: Equatable {
        case restoring
        case signedOut
        case signedIn(User)
    }

    private(set) var state: State = .restoring
    /// Mensagem exibida no login quando a sessão expira.
    var expiredMessage: String?

    @ObservationIgnored private let tokenStore: TokenStoreProtocol
    @ObservationIgnored private var observer: NSObjectProtocol?

    var currentUser: User? {
        if case .signedIn(let user) = state { return user }
        return nil
    }

    init(tokenStore: TokenStoreProtocol) {
        self.tokenStore = tokenStore
        observer = NotificationCenter.default.addObserver(forName: .sessionExpired, object: nil, queue: .main) { [weak self] _ in
            Task { @MainActor in self?.expire() }
        }
    }

    /// Abre direto com o usuário em cache (funciona sem rede) e atualiza em segundo plano.
    func restore(using worker: AuthWorkerProtocol) async {
        guard state == .restoring else { return }
        guard tokenStore.load() != nil, let cached = tokenStore.loadUser() else {
            state = .signedOut
            return
        }
        state = .signedIn(cached)
        if let fresh = try? await worker.fetchMe() { update(fresh) }
    }

    func signIn(_ user: User) {
        tokenStore.saveUser(user)
        expiredMessage = nil
        state = .signedIn(user)
    }

    func update(_ user: User) {
        guard case .signedIn = state else { return }
        tokenStore.saveUser(user)
        state = .signedIn(user)
    }

    func signOut() {
        tokenStore.clear()
        state = .signedOut
    }

    private func expire() {
        guard case .signedIn = state else { return }
        signOut()
        expiredMessage = "Sua sessão expirou. Entre novamente para continuar."
    }
}
