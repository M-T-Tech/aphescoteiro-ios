import Foundation

@MainActor
protocol ActivityDetailPresentationLogic: AnyObject {
    func presentLoad(response: ActivityDetail.Load.Response)
    func presentAct(response: ActivityDetail.Act.Response)
}

@MainActor
final class ActivityDetailPresenter: ActivityDetailPresentationLogic {
    weak var viewController: ActivityDetailDisplayLogic?

    func presentLoad(response: ActivityDetail.Load.Response) {
        switch response {
        case let .success(activity, members):
            viewController?.displayLoad(viewModel: .init(state: .loaded(content(activity, members: members))))
        case .failure(let error):
            viewController?.displayLoad(viewModel: .init(state: .failed(ErrorPresentation.display(for: error))))
        }
    }

    func presentAct(response: ActivityDetail.Act.Response) {
        let viewModel: ActivityDetail.Act.ViewModel
        switch response {
        case .success(.accept):
            viewModel = .init(toast: ToastMessage(text: "Convite aceito. Você faz parte da equipe!"), shouldReload: true)
        case .success(.decline):
            viewModel = .init(toast: ToastMessage(text: "Convite recusado"), shouldReload: true)
        case .success(.requestParticipation):
            viewModel = .init(toast: ToastMessage(text: "Solicitação enviada à coordenação"), shouldReload: true)
        case .failure(let error):
            viewModel = .init(toast: ToastMessage(text: ErrorPresentation.message(for: error), isError: true), shouldReload: false)
        }
        viewController?.displayAct(viewModel: viewModel)
    }

    private func content(_ activity: Activity, members: [ActivityMember]) -> ActivityDetail.Content {
        let approved = activity.isApproved
        return ActivityDetail.Content(
            id: activity.id,
            name: activity.name,
            description: activity.description,
            statusText: activity.status.label,
            statusTone: activity.status.tone,
            info: [
                .init(icon: "calendar", label: "Período", value: DateText.range(activity.startsAt, activity.endsAt)),
                .init(icon: "mappin.and.ellipse", label: "Local", value: activity.location),
                .init(icon: "person.2.badge.gearshape.fill", label: "Responsáveis",
                      value: activity.coordinators.isEmpty ? "Não informado" : activity.coordinators.joined(separator: "\n")),
            ],
            team: members.map {
                ActivityDetail.Member(id: $0.id, name: $0.name, initials: $0.name.initials,
                      detail: [$0.role, $0.profession].compactMap { $0 }.joined(separator: " • "))
            },
            teamTitle: "Equipe de APH (\(activity.aphTeamCount))",
            participantsText: "\(activity.participantsCount) jovens inscritos",
            membership: membershipSection(activity),
            canSeeParticipants: approved,
            canRegisterOccurrence: approved && activity.status == .inProgress
        )
    }

    private func membershipSection(_ activity: Activity) -> ActivityDetail.MembershipSection {
        guard let membership = activity.myMembership else {
            return activity.status == .finished
                ? .closed(message: "Esta atividade já foi concluída.")
                : .canRequest
        }
        switch membership.status {
        case .invited:
            guard let invitationID = membership.invitationId else { return .pending }
            return .invited(invitationID: invitationID, role: membership.role)
        case .requested:
            return .pending
        case .approved:
            return .approved(role: membership.role ?? "Equipe de APH")
        case .rejected:
            return .closed(message: "Sua solicitação não foi aprovada pela coordenação.")
        case .declined:
            return .closed(message: "Você recusou o convite para esta atividade.")
        }
    }
}
