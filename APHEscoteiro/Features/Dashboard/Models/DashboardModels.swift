import Foundation

enum Dashboard {
    enum Load {
        struct Request {}

        enum Response {
            case success(DashboardSummary, user: User?)
            case failure(Error)
        }

        struct ViewModel {
            let state: LoadState<Content>
        }
    }

    struct Content {
        let greeting: String
        let subtitle: String
        let stats: [Stat]
        let currentActivity: CurrentActivity?
        let recentOccurrences: [OccurrenceRowViewModel]
    }

    struct Stat: Identifiable {
        let id: String
        let value: String
        let label: String
        let icon: String
    }

    struct CurrentActivity {
        let id: UUID
        let name: String
        let location: String
        let period: String
    }
}
