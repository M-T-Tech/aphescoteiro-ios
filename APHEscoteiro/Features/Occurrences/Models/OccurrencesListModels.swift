import Foundation

enum OccurrencesList {
    enum Load {
        struct Request {}

        enum Response {
            case success([Occurrence], pendingDraft: OccurrenceForm?)
            case failure(Error, pendingDraft: OccurrenceForm?)
        }

        struct ViewModel {
            let state: LoadState<Content>
            let draftBanner: DraftBanner?
        }
    }

    struct Content {
        let sections: [Section]
        let summary: String
    }

    struct Section: Identifiable {
        let id: String
        let title: String
        let rows: [OccurrenceRowViewModel]
    }

    struct DraftBanner {
        let title: String
        let message: String
    }
}

enum OccurrenceDetail {
    enum Load {
        struct Request {
            let occurrenceID: UUID
        }

        enum Response {
            case success(Occurrence)
            case failure(Error)
        }

        struct ViewModel {
            let state: LoadState<Content>
        }
    }

    struct Content {
        let participantName: String
        let registrationNumber: String
        let typeText: String
        let typeIcon: String
        let typeTone: BadgeTone
        let info: [Info]
        let chiefComplaint: String
        let initialDescription: String
        let procedures: [String]
        let interventions: String?
        let vitalSigns: [VitalSignsBlock]
        let referralTitle: String
        let referralIcon: String
        let referralDetails: [String]
        let finalNotes: String?
    }

    struct Info: Identifiable {
        var id: String { label }
        let icon: String
        let label: String
        let value: String
    }

    struct VitalSignsBlock: Identifiable {
        let id = UUID()
        let time: String
        let values: [(label: String, value: String)]
    }
}
