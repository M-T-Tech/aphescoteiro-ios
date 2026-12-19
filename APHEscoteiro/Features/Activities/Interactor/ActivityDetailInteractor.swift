import Foundation

@MainActor
protocol ActivityDetailBusinessLogic: AnyObject {
    func load(request: ActivityDetail.Load.Request) async
    func act(request: ActivityDetail.Act.Request) async
}

@MainActor
final class ActivityDetailInteractor: ActivityDetailBusinessLogic {
    private let presenter: ActivityDetailPresentationLogic
    private let worker: ActivitiesWorkerProtocol

    init(presenter: ActivityDetailPresentationLogic, worker: ActivitiesWorkerProtocol) {
        self.presenter = presenter
        self.worker = worker
    }

    func load(request: ActivityDetail.Load.Request) async {
        do {
            async let activity = worker.fetchActivity(id: request.activityID)
            // A equipe é complementar: se falhar, a tela abre mesmo assim.
            async let members = try? worker.fetchMembers(activityID: request.activityID)
            let loaded = try await activity
            presenter.presentLoad(response: .success(loaded, members: await members ?? []))
        } catch {
            presenter.presentLoad(response: .failure(error))
        }
    }

    func act(request: ActivityDetail.Act.Request) async {
        do {
            switch request.kind {
            case .accept(let invitationID):
                try await worker.acceptInvitation(id: invitationID)
            case .decline(let invitationID):
                try await worker.declineInvitation(id: invitationID)
            case .requestParticipation:
                try await worker.requestParticipation(activityID: request.activityID)
            }
            presenter.presentAct(response: .success(request.kind))
        } catch {
            presenter.presentAct(response: .failure(error))
        }
    }
}
