import SwiftUI

@MainActor
enum OccurrencesRouter {
    static func makeList(container: DependencyContainer) -> OccurrencesListView {
        let viewController = OccurrencesListViewController()
        let presenter = OccurrencesListPresenter()
        let interactor = OccurrencesListInteractor(presenter: presenter, worker: container.occurrencesWorker,
                                                   draftStore: container.draftStore)
        presenter.viewController = viewController
        viewController.interactor = interactor
        return OccurrencesListView(viewController: viewController)
    }

    static func makeDetail(container: DependencyContainer, occurrenceID: UUID) -> OccurrenceDetailView {
        let viewController = OccurrenceDetailViewController(occurrenceID: occurrenceID)
        let presenter = OccurrenceDetailPresenter()
        let interactor = OccurrenceDetailInteractor(presenter: presenter, worker: container.occurrencesWorker)
        presenter.viewController = viewController
        viewController.interactor = interactor
        return OccurrenceDetailView(viewController: viewController)
    }

    /// Apresentado em tela cheia pelo MainTabView. `onFinish(true)` quando um atendimento foi registrado.
    static func makeNewOccurrence(container: DependencyContainer, prefill: NewOccurrencePrefill,
                                  onFinish: @escaping (Bool) -> Void) -> NewOccurrenceView {
        let viewController = NewOccurrenceViewController(prefill: prefill)
        let presenter = NewOccurrencePresenter()
        let interactor = NewOccurrenceInteractor(presenter: presenter,
                                                 occurrencesWorker: container.occurrencesWorker,
                                                 activitiesWorker: container.activitiesWorker,
                                                 participantsWorker: container.participantsWorker,
                                                 draftStore: container.draftStore)
        presenter.viewController = viewController
        viewController.interactor = interactor
        return NewOccurrenceView(viewController: viewController, onFinish: onFinish)
    }
}
