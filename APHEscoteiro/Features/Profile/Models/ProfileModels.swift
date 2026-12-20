import Foundation

enum Profile {
    enum Load {
        struct Request {}

        enum Response {
            case success(User, hasPendingDraft: Bool)
            case failure(Error, cachedUser: User?, hasPendingDraft: Bool)
        }

        struct ViewModel {
            let state: LoadState<Content>
        }
    }

    struct Content {
        let name: String
        let initials: String
        let aphStatusText: String
        let aphStatusIcon: String
        let aphStatusTone: BadgeTone
        let details: [Detail]
        let appVersion: String
        let logoutWarning: String?
    }

    struct Detail: Identifiable {
        var id: String { label }
        let icon: String
        let label: String
        let value: String
    }

    enum PasswordField: Hashable {
        case current, new, confirmation
    }

    enum ChangePassword {
        struct Request {
            let current: String
            let new: String
            let confirmation: String
        }

        enum Response {
            case success
            case invalid([PasswordField: PasswordIssue])
            case failure(Error)
        }

        enum PasswordIssue {
            case empty, tooShort, sameAsCurrent, mismatch
        }

        struct ViewModel {
            let fieldErrors: [PasswordField: String]
            let generalError: String?
            let didSucceed: Bool
        }
    }

    enum Logout {
        struct Request {}
    }
}
