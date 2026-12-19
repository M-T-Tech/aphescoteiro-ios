import Foundation

@MainActor
protocol OccurrencesListBusinessLogic: AnyObject {
    func load(request: OccurrencesList.Load.Request) async
}

@MainActor
final class OccurrencesListInteractor: OccurrencesListBusinessLogic {
    private let presenter: OccurrencesListPresentationLogic
    private let worker: OccurrencesWorkerProtocol
    private let draftStore: SecureDraftStore

    init(presenter: OccurrencesListPresentationLogic, worker: OccurrencesWorkerProtocol, draftStore: SecureDraftStore) {
        self.presenter = presenter
        self.worker = worker
        self.draftStore = draftStore
    }

    func load(request: OccurrencesList.Load.Request) async {
        let draft = draftStore.load(OccurrenceForm.self)
        do {
            let occurrences = try await worker.fetchMyOccurrences()
            presenter.presentLoad(response: .success(occurrences, pendingDraft: draft))
        } catch {
            presenter.presentLoad(response: .failure(error, pendingDraft: draft))
        }
    }
}

@MainActor
protocol OccurrenceDetailBusinessLogic: AnyObject {
    func load(request: OccurrenceDetail.Load.Request) async
}

@MainActor
final class OccurrenceDetailInteractor: OccurrenceDetailBusinessLogic {
    private let presenter: OccurrenceDetailPresentationLogic
    private let worker: OccurrencesWorkerProtocol

    init(presenter: OccurrenceDetailPresentationLogic, worker: OccurrencesWorkerProtocol) {
        self.presenter = presenter
        self.worker = worker
    }

    func load(request: OccurrenceDetail.Load.Request) async {
        do {
            let occurrence = try await worker.fetchOccurrence(id: request.occurrenceID)
            presenter.presentLoad(response: .success(occurrence))
        } catch {
            presenter.presentLoad(response: .failure(error))
        }
    }
}
