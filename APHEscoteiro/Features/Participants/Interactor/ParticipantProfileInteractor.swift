import Foundation

@MainActor
protocol ParticipantProfileBusinessLogic: AnyObject {
    func load(request: ParticipantProfile.Load.Request) async
}

@MainActor
final class ParticipantProfileInteractor: ParticipantProfileBusinessLogic {
    private let presenter: ParticipantProfilePresentationLogic
    private let worker: ParticipantsWorkerProtocol

    init(presenter: ParticipantProfilePresentationLogic, worker: ParticipantsWorkerProtocol) {
        self.presenter = presenter
        self.worker = worker
    }

    func load(request: ParticipantProfile.Load.Request) async {
        do {
            async let participant = worker.fetchParticipant(registrationNumber: request.registrationNumber)
            async let history = try? worker.fetchOccurrences(registrationNumber: request.registrationNumber)
            let loaded = try await participant
            let occurrences = await history
            presenter.presentLoad(response: .success(loaded, occurrences: occurrences ?? [], historyFailed: occurrences == nil))
        } catch {
            presenter.presentLoad(response: .failure(error))
        }
    }
}

@MainActor
protocol ActivityParticipantsBusinessLogic: AnyObject {
    func load(request: ActivityParticipants.Load.Request) async
}

@MainActor
final class ActivityParticipantsInteractor: ActivityParticipantsBusinessLogic {
    private let presenter: ActivityParticipantsPresentationLogic
    private let worker: ParticipantsWorkerProtocol

    init(presenter: ActivityParticipantsPresentationLogic, worker: ParticipantsWorkerProtocol) {
        self.presenter = presenter
        self.worker = worker
    }

    func load(request: ActivityParticipants.Load.Request) async {
        do {
            let participants = try await worker.fetchActivityParticipants(activityID: request.activityID)
            presenter.presentLoad(response: .success(participants))
        } catch {
            presenter.presentLoad(response: .failure(error))
        }
    }
}
