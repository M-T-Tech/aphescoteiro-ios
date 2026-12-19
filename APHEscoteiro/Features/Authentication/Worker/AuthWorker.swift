import Foundation

protocol AuthWorkerProtocol {
    /// Autentica, guarda os tokens no Keychain e devolve o profissional.
    func login(email: String, password: String) async throws -> User
    func requestPasswordReset(email: String) async throws
    func fetchMe() async throws -> User
    func changePassword(current: String, new: String) async throws
    func logout() async
}

private struct LoginBody: Encodable { let email: String; let password: String }
private struct ForgotPasswordBody: Encodable { let email: String }
private struct ChangePasswordBody: Encodable { let currentPassword: String; let newPassword: String }

private struct LoginResponse: Decodable {
    let accessToken: String
    let refreshToken: String
    let expiresAt: Date
    let user: User
}

final class AuthWorker: AuthWorkerProtocol {
    private let api: APIClientProtocol
    private let tokenStore: TokenStoreProtocol

    init(api: APIClientProtocol, tokenStore: TokenStoreProtocol) {
        self.api = api
        self.tokenStore = tokenStore
    }

    func login(email: String, password: String) async throws -> User {
        do {
            let endpoint = try Endpoint.post("/api/auth/login", body: LoginBody(email: email, password: password), requiresAuth: false)
            let response = try await api.request(endpoint, as: LoginResponse.self)
            try tokenStore.save(AuthTokens(accessToken: response.accessToken,
                                           refreshToken: response.refreshToken,
                                           expiresAt: response.expiresAt))
            return response.user
        } catch APIError.unauthorized {
            throw APIError.invalidCredentials
        }
    }

    func requestPasswordReset(email: String) async throws {
        try await api.requestVoid(Endpoint.post("/api/auth/forgot-password", body: ForgotPasswordBody(email: email), requiresAuth: false))
    }

    func fetchMe() async throws -> User {
        try await api.request(.get("/api/me"), as: User.self)
    }

    func changePassword(current: String, new: String) async throws {
        try await api.requestVoid(Endpoint.put("/api/me/password", body: ChangePasswordBody(currentPassword: current, newPassword: new)))
    }

    func logout() async {
        if let tokens = tokenStore.load(),
           let endpoint = try? Endpoint.post("/api/auth/logout", body: RefreshTokenBody(refreshToken: tokens.refreshToken)) {
            try? await api.requestVoid(endpoint)
        }
        tokenStore.clear()
    }
}

final class MockAuthWorker: AuthWorkerProtocol {
    private let tokenStore: TokenStoreProtocol

    init(tokenStore: TokenStoreProtocol) {
        self.tokenStore = tokenStore
    }

    func login(email: String, password: String) async throws -> User {
        try await MockLatency.wait()
        switch email.lowercased() {
        case "erro@aph.com": throw APIError.invalidCredentials
        case "offline@aph.com": throw APIError.offline
        default: break
        }
        try tokenStore.save(AuthTokens(accessToken: "mock-access", refreshToken: "mock-refresh",
                                       expiresAt: .now.addingTimeInterval(3600)))
        return MockData.user(email: email.lowercased())
    }

    func requestPasswordReset(email: String) async throws {
        try await MockLatency.wait()
    }

    func fetchMe() async throws -> User {
        try await MockLatency.wait()
        return tokenStore.loadUser() ?? MockData.user()
    }

    func changePassword(current: String, new: String) async throws {
        try await MockLatency.wait()
        if current == "errada" { throw APIError.validation("A senha atual não confere.") }
    }

    func logout() async {
        tokenStore.clear()
    }
}
