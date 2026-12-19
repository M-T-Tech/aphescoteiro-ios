import Foundation

/// Guarda tokens e o perfil básico do profissional (para abrir o app sem rede).
/// Fichas médicas nunca são persistidas.
protocol TokenStoreProtocol: AnyObject {
    func save(_ tokens: AuthTokens) throws
    func load() -> AuthTokens?
    func saveUser(_ user: User)
    func loadUser() -> User?
    func clear()
}

final class KeychainTokenStore: TokenStoreProtocol {
    private let keychain = Keychain(service: "br.org.aphescoteiro.auth")

    func save(_ tokens: AuthTokens) throws {
        try keychain.set(JSONCoding.encoder.encode(tokens), for: "tokens")
    }

    func load() -> AuthTokens? {
        keychain.data(for: "tokens").flatMap { try? JSONCoding.decoder.decode(AuthTokens.self, from: $0) }
    }

    func saveUser(_ user: User) {
        if let data = try? JSONCoding.encoder.encode(user) { try? keychain.set(data, for: "user") }
    }

    func loadUser() -> User? {
        keychain.data(for: "user").flatMap { try? JSONCoding.decoder.decode(User.self, from: $0) }
    }

    func clear() {
        keychain.remove("tokens")
        keychain.remove("user")
    }
}

/// Usado em previews e testes.
final class InMemoryTokenStore: TokenStoreProtocol {
    private var tokens: AuthTokens?
    private var user: User?

    func save(_ tokens: AuthTokens) throws { self.tokens = tokens }
    func load() -> AuthTokens? { tokens }
    func saveUser(_ user: User) { self.user = user }
    func loadUser() -> User? { user }
    func clear() { tokens = nil; user = nil }
}
