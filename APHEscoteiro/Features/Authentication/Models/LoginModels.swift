import Foundation

enum Login {
    enum Submit {
        struct Request {
            let email: String
            let password: String
        }

        enum Response {
            case success(User)
            case validationFailed(invalidEmail: Bool, emptyPassword: Bool)
            case failure(Error)
        }

        struct ViewModel {
            let emailError: String?
            let passwordError: String?
            let generalError: String?
            let didSucceed: Bool
        }
    }

    enum PasswordReset {
        struct Request {
            let email: String
        }

        enum Response {
            case sent(email: String)
            case invalidEmail
            case failure(Error)
        }

        struct ViewModel {
            let message: String
            let isError: Bool
        }
    }
}
