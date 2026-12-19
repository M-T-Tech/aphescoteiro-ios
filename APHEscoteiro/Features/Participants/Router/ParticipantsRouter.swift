import SwiftUI

@MainActor
enum ParticipantsRouter {
    static func makeSearch(container: DependencyContainer) -> ParticipantSearchView {
        let viewController = ParticipantSearchViewController()
        let presenter = ParticipantSearchPresenter()
        let interactor = ParticipantSearchInteractor(presenter: presenter, worker: container.participantsWorker)
        presenter.viewController = viewController
        viewController.interactor = interactor
        return ParticipantSearchView(viewController: viewController)
    }

    static func makeProfile(container: DependencyContainer, registrationNumber: String) -> ParticipantProfileView {
        let viewController = ParticipantProfileViewController(registrationNumber: registrationNumber)
        let presenter = ParticipantProfilePresenter()
        let interactor = ParticipantProfileInteractor(presenter: presenter, worker: container.participantsWorker)
        presenter.viewController = viewController
        viewController.interactor = interactor
        return ParticipantProfileView(viewController: viewController)
    }

    static func makeActivityParticipants(container: DependencyContainer, activityID: UUID,
                                         activityName: String) -> ActivityParticipantsView {
        let viewController = ActivityParticipantsViewController(activityID: activityID, activityName: activityName)
        let presenter = ActivityParticipantsPresenter()
        let interactor = ActivityParticipantsInteractor(presenter: presenter, worker: container.participantsWorker)
        presenter.viewController = viewController
        viewController.interactor = interactor
        return ActivityParticipantsView(viewController: viewController)
    }
}
