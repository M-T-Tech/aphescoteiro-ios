import Foundation

enum ActivityDetail {
    enum Load {
        struct Request {
            let activityID: UUID
        }

        enum Response {
            case success(Activity, members: [ActivityMember])
            case failure(Error)
        }

        struct ViewModel {
            let state: LoadState<Content>
        }
    }

    struct Content {
        let id: UUID
        let name: String
        let description: String
        let statusText: String
        let statusTone: BadgeTone
        let info: [Info]
        let team: [Member]
        let teamTitle: String
        let participantsText: String
        let membership: MembershipSection
        let canSeeParticipants: Bool
        let canRegisterOccurrence: Bool
    }

    struct Info: Identifiable {
        var id: String { label }
        let icon: String
        let label: String
        let value: String
    }

    struct Member: Identifiable {
        let id: UUID
        let name: String
        let initials: String
        let detail: String
    }

    enum MembershipSection {
        case invited(invitationID: UUID, role: String?)
        case canRequest
        case pending
        case approved(role: String)
        case closed(message: String)
    }

    enum Act {
        enum Kind {
            case accept(invitationID: UUID)
            case decline(invitationID: UUID)
            case requestParticipation
        }

        struct Request {
            let activityID: UUID
            let kind: Kind
        }

        enum Response {
            case success(Kind)
            case failure(Error)
        }

        struct ViewModel {
            let toast: ToastMessage
            let shouldReload: Bool
        }
    }
}
