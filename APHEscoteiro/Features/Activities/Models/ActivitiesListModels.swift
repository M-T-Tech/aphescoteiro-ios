import Foundation

enum ActivitiesList {
    enum Load {
        struct Request {
            let scope: ActivityScope
        }

        enum Response {
            case success(scope: ActivityScope, activities: [Activity], invitations: [Invitation])
            case failure(scope: ActivityScope, Error)
        }

        struct ViewModel {
            let scope: ActivityScope
            let state: LoadState<Content>
        }
    }

    struct Content {
        let invitations: [InvitationViewModel]
        let sections: [Section]
        let emptyTitle: String
        let emptyMessage: String

        var isEmpty: Bool { invitations.isEmpty && sections.isEmpty }
    }

    struct Section: Identifiable {
        let id: String
        let title: String
        let rows: [ActivityRowViewModel]
    }

    struct InvitationViewModel: Identifiable {
        let id: UUID
        let activityID: UUID
        let activityName: String
        let detail: String
        let role: String?
    }

    enum RespondInvitation {
        struct Request {
            let invitationID: UUID
            let activityName: String
            let accept: Bool
        }

        enum Response {
            case success(accepted: Bool, activityName: String)
            case failure(Error)
        }

        struct ViewModel {
            let toast: ToastMessage
        }
    }
}
