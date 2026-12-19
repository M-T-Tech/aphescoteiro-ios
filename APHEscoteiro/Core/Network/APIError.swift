import Foundation

/// Corpo de erro padrão do backend (RFC 7807) com `code` fixo.
struct ProblemDetails: Decodable, Equatable {
    let type: String?
    let title: String?
    let status: Int?
    let detail: String?
    let code: String?
}

enum APIError: Error, Equatable {
    case offline
    case timeout
    case invalidCredentials
    case unauthorized
    case sessionExpired
    case forbidden(String?)
    case notFound
    case medicalRecordUnavailable
    case paxtuUnavailable
    case validation(String)
    case server
    case decoding
    case unknown

    /// Erros em que vale a pena manter o rascunho e tentar reenviar.
    var isConnectivityIssue: Bool {
        switch self {
        case .offline, .timeout, .server: true
        default: false
        }
    }

    static func from(urlError: URLError) -> APIError {
        switch urlError.code {
        case .notConnectedToInternet, .networkConnectionLost, .dataNotAllowed,
             .cannotConnectToHost, .cannotFindHost, .internationalRoamingOff:
            .offline
        case .timedOut:
            .timeout
        default:
            .unknown
        }
    }

    static func from(status: Int, problem: ProblemDetails?) -> APIError {
        switch problem?.code {
        case "medical_record_unavailable": return .medicalRecordUnavailable
        case "paxtu_unavailable": return .paxtuUnavailable
        case "forbidden": return .forbidden(problem?.detail)
        case "invalid_credentials": return .invalidCredentials
        default: break
        }
        switch status {
        case 400, 409, 422: return .validation(problem?.detail ?? problem?.title ?? "Dados inválidos.")
        case 401: return .unauthorized
        case 403: return .forbidden(problem?.detail)
        case 404: return .notFound
        case 500...599: return .server
        default: return .unknown
        }
    }
}
