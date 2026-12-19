import Foundation

@MainActor
protocol ParticipantProfilePresentationLogic: AnyObject {
    func presentLoad(response: ParticipantProfile.Load.Response)
}

@MainActor
final class ParticipantProfilePresenter: ParticipantProfilePresentationLogic {
    weak var viewController: ParticipantProfileDisplayLogic?

    func presentLoad(response: ParticipantProfile.Load.Response) {
        switch response {
        case let .success(participant, occurrences, historyFailed):
            let age = DateText.age(from: participant.birthDate)
            let content = ParticipantProfile.Content(
                participant: participant,
                name: participant.name,
                initials: participant.name.initials,
                registrationText: "Registro \(participant.registrationNumber)",
                headline: "\(age) anos • \(participant.branch)",
                scoutGroup: participant.scoutGroup,
                alert: participant.hasMedicalAlerts ? (participant.alertsSummary ?? "Possui alertas na ficha médica") : nil,
                history: occurrences.map { RowMapper.occurrence($0, showParticipant: false) },
                historyMessage: historyFailed
                    ? "Não foi possível carregar o histórico agora."
                    : (occurrences.isEmpty ? "Nenhuma ocorrência registrada para este jovem." : nil)
            )
            viewController?.displayLoad(viewModel: .init(state: .loaded(content)))
        case .failure(let error):
            viewController?.displayLoad(viewModel: .init(state: .failed(ErrorPresentation.display(for: error))))
        }
    }
}

@MainActor
protocol ActivityParticipantsPresentationLogic: AnyObject {
    func presentLoad(response: ActivityParticipants.Load.Response)
}

@MainActor
final class ActivityParticipantsPresenter: ActivityParticipantsPresentationLogic {
    weak var viewController: ActivityParticipantsDisplayLogic?

    func presentLoad(response: ActivityParticipants.Load.Response) {
        switch response {
        case .success(let participants):
            let withAlerts = participants.filter(\.hasMedicalAlerts).count
            var countText = participants.count == 1 ? "1 jovem" : "\(participants.count) jovens"
            if withAlerts > 0 { countText += " • \(withAlerts) com alertas médicos" }
            viewController?.displayLoad(viewModel: .init(state: .loaded(.init(
                countText: countText,
                rows: participants.map(RowMapper.participant)))))
        case .failure(let error):
            viewController?.displayLoad(viewModel: .init(state: .failed(ErrorPresentation.display(for: error))))
        }
    }
}
