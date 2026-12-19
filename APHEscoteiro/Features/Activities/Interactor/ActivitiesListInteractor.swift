import Foundation

@MainActor
protocol ActivitiesListBusinessLogic: AnyObject {
    func load(request: ActivitiesList.Load.Request) async
    func respondInvitation(request: ActivitiesList.RespondInvitation.Request) async
}

@MainActor
final class ActivitiesListInteractor: ActivitiesListBusinessLogic {
    private let presenter: ActivitiesListPresentationLogic
    private let worker: ActivitiesWorkerProtocol

    init(presenter: ActivitiesListPresentationLogic, worker: ActivitiesWorkerProtocol) {
        self.presenter = presenter
        self.worker = worker
    }

    func load(request: ActivitiesList.Load.Request) async {
        do {
            async let activities = worker.fetchActivities(scope: request.scope)
            // Convites aparecem apenas em "Minhas atividades".
            async let invitations = request.scope == .mine ? worker.fetchInvitations() : []
            presenter.presentLoad(response: .success(scope: request.scope,
                                                     activities: try await activities,
                                                     invitations: try await invitations))
        } catch {
            presenter.presentLoad(response: .failure(scope: request.scope, error))
        }
    }

    func respondInvitation(request: ActivitiesList.RespondInvitation.Request) async {
        do {
            if request.accept {
                try await worker.acceptInvitation(id: request.invitationID)
            } else {
                try await worker.declineInvitation(id: request.invitationID)
            }
            presenter.presentRespondInvitation(response: .success(accepted: request.accept, activityName: request.activityName))
        } catch {
            presenter.presentRespondInvitation(response: .failure(error))
        }
    }
}
