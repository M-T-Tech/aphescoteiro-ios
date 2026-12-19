import Foundation

@MainActor
protocol ParticipantSearchBusinessLogic: AnyObject {
    func search(request: ParticipantSearch.Search.Request) async
}

@MainActor
final class ParticipantSearchInteractor: ParticipantSearchBusinessLogic {
    private let presenter: ParticipantSearchPresentationLogic
    private let worker: ParticipantsWorkerProtocol

    init(presenter: ParticipantSearchPresentationLogic, worker: ParticipantsWorkerProtocol) {
        self.presenter = presenter
        self.worker = worker
    }

    /// Mínimo de 3 caracteres (regra do contrato); aceita nome ou número de registro.
    func search(request: ParticipantSearch.Search.Request) async {
        let query = request.query.trimmed
        guard query.count >= ParticipantSearch.minimumQueryLength else {
            presenter.presentSearch(response: .tooShort(query: request.query))
            return
        }
        presenter.presentSearch(response: .searching(query: request.query))
        do {
            let results = try await worker.search(query: query)
            presenter.presentSearch(response: .results(query: request.query, results))
        } catch {
            presenter.presentSearch(response: .failure(query: request.query, error))
        }
    }
}
