import Foundation

// Camada de rede compartilhada: URLSession + async/await, tokens Bearer,
// renovação de sessão (um único refresh por vez) e erros ProblemDetails.

enum HTTPMethod: String {
    case get = "GET", post = "POST", put = "PUT", delete = "DELETE"
}

struct Endpoint {
    var path: String
    var method: HTTPMethod = .get
    var queryItems: [URLQueryItem] = []
    var body: Data?
    var headers: [String: String] = [:]
    var requiresAuth = true

    static func get(_ path: String, query: [URLQueryItem] = []) -> Endpoint {
        Endpoint(path: path, queryItems: query)
    }

    static func post(_ path: String, headers: [String: String] = [:]) -> Endpoint {
        Endpoint(path: path, method: .post, headers: headers)
    }

    static func post<Body: Encodable>(_ path: String, body: Body, headers: [String: String] = [:],
                                      requiresAuth: Bool = true) throws -> Endpoint {
        Endpoint(path: path, method: .post, body: try JSONCoding.encoder.encode(body),
                 headers: headers, requiresAuth: requiresAuth)
    }

    static func put<Body: Encodable>(_ path: String, body: Body) throws -> Endpoint {
        Endpoint(path: path, method: .put, body: try JSONCoding.encoder.encode(body))
    }
}

protocol APIClientProtocol {
    func request<T: Decodable>(_ endpoint: Endpoint, as type: T.Type) async throws -> T
    func requestVoid(_ endpoint: Endpoint) async throws
}

extension Notification.Name {
    /// Publicada quando o refresh falha: o SessionManager volta para o login.
    static let sessionExpired = Notification.Name("APHEscoteiro.sessionExpired")
}

actor APIClient: APIClientProtocol {
    private let baseURL: URL
    private let session: URLSession
    private let tokenStore: TokenStoreProtocol
    private var refreshTask: Task<Bool, Never>?

    init(baseURL: URL, session: URLSession = .shared, tokenStore: TokenStoreProtocol) {
        precondition(baseURL.scheme == "https", "A API do APH Escoteiro deve ser acessada somente via HTTPS.")
        self.baseURL = baseURL
        self.session = session
        self.tokenStore = tokenStore
    }

    func request<T: Decodable>(_ endpoint: Endpoint, as type: T.Type) async throws -> T {
        let data = try await perform(endpoint, allowRefresh: true)
        do {
            return try JSONCoding.decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decoding
        }
    }

    func requestVoid(_ endpoint: Endpoint) async throws {
        _ = try await perform(endpoint, allowRefresh: true)
    }

    // MARK: - Privado

    private func perform(_ endpoint: Endpoint, allowRefresh: Bool) async throws -> Data {
        let request = try makeRequest(endpoint)
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch let error as URLError {
            throw APIError.from(urlError: error)
        }
        guard let http = response as? HTTPURLResponse else { throw APIError.unknown }

        if (200..<300).contains(http.statusCode) { return data }

        if http.statusCode == 401, endpoint.requiresAuth {
            if allowRefresh, await refreshTokens() {
                return try await perform(endpoint, allowRefresh: false)
            }
            tokenStore.clear()
            await MainActor.run { NotificationCenter.default.post(name: .sessionExpired, object: nil) }
            throw APIError.sessionExpired
        }

        let problem = try? JSONCoding.decoder.decode(ProblemDetails.self, from: data)
        throw APIError.from(status: http.statusCode, problem: problem)
    }

    private func makeRequest(_ endpoint: Endpoint) throws -> URLRequest {
        let url = baseURL.appendingPathComponent(endpoint.path)
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else { throw APIError.unknown }
        if !endpoint.queryItems.isEmpty { components.queryItems = endpoint.queryItems }
        guard let finalURL = components.url else { throw APIError.unknown }

        var request = URLRequest(url: finalURL, timeoutInterval: 30)
        request.httpMethod = endpoint.method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let body = endpoint.body {
            request.httpBody = body
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        for (field, value) in endpoint.headers { request.setValue(value, forHTTPHeaderField: field) }
        if endpoint.requiresAuth, let token = tokenStore.load()?.accessToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        return request
    }

    /// Coalesce chamadas concorrentes: só um refresh por vez.
    private func refreshTokens() async -> Bool {
        if let refreshTask { return await refreshTask.value }
        let task = Task { await self.performRefresh() }
        refreshTask = task
        let result = await task.value
        refreshTask = nil
        return result
    }

    private func performRefresh() async -> Bool {
        guard let tokens = tokenStore.load(),
              let endpoint = try? Endpoint.post("/api/auth/refresh",
                                                body: RefreshTokenBody(refreshToken: tokens.refreshToken),
                                                requiresAuth: false),
              let data = try? await perform(endpoint, allowRefresh: false),
              let newTokens = try? JSONCoding.decoder.decode(AuthTokens.self, from: data)
        else { return false }
        return (try? tokenStore.save(newTokens)) != nil
    }
}
