import Foundation

enum ParticipantProfile {
    enum Load {
        struct Request {
            let registrationNumber: String
        }

        enum Response {
            case success(Participant, occurrences: [Occurrence], historyFailed: Bool)
            case failure(Error)
        }

        struct ViewModel {
            let state: LoadState<Content>
        }
    }

    struct Content {
        /// Mantido para pré-preencher um novo atendimento.
        let participant: Participant
        let name: String
        let initials: String
        let registrationText: String
        let headline: String
        let scoutGroup: String
        let alert: String?
        let history: [OccurrenceRowViewModel]
        let historyMessage: String?
    }
}

enum ActivityParticipants {
    enum Load {
        struct Request {
            let activityID: UUID
        }

        enum Response {
            case success([Participant])
            case failure(Error)
        }

        struct ViewModel {
            let state: LoadState<Content>
        }
    }

    struct Content {
        let countText: String
        let rows: [ParticipantRowViewModel]
    }
}
