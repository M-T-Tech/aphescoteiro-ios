import Foundation

enum ParticipantSearch {
    static let minimumQueryLength = 3

    enum Search {
        struct Request {
            let query: String
        }

        enum Response {
            case tooShort(query: String)
            case searching(query: String)
            case results(query: String, [Participant])
            case failure(query: String, Error)
        }

        struct ViewModel {
            let query: String
            let state: State
        }
    }

    enum State {
        case hint
        case loading
        case results(header: String, rows: [ParticipantRowViewModel])
        case empty(title: String, message: String)
        case failed(ErrorDisplay)
    }
}
