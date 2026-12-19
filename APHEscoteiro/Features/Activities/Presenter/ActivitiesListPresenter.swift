import Foundation

@MainActor
protocol ActivitiesListPresentationLogic: AnyObject {
    func presentLoad(response: ActivitiesList.Load.Response)
    func presentRespondInvitation(response: ActivitiesList.RespondInvitation.Response)
}

@MainActor
final class ActivitiesListPresenter: ActivitiesListPresentationLogic {
    weak var viewController: ActivitiesListDisplayLogic?

    func presentLoad(response: ActivitiesList.Load.Response) {
        switch response {
        case let .success(scope, activities, invitations):
            let content = scope == .mine
                ? mineContent(activities, invitations: invitations)
                : availableContent(activities)
            viewController?.displayLoad(viewModel: .init(scope: scope, state: .loaded(content)))
        case let .failure(scope, error):
            viewController?.displayLoad(viewModel: .init(scope: scope, state: .failed(ErrorPresentation.display(for: error))))
        }
    }

    func presentRespondInvitation(response: ActivitiesList.RespondInvitation.Response) {
        let toast: ToastMessage
        switch response {
        case let .success(accepted, name):
            toast = ToastMessage(text: accepted ? "Convite aceito: \(name)" : "Convite recusado")
        case .failure(let error):
            toast = ToastMessage(text: ErrorPresentation.message(for: error), isError: true)
        }
        viewController?.displayRespondInvitation(viewModel: .init(toast: toast))
    }

    // MARK: - Privado

    private func mineContent(_ activities: [Activity], invitations: [Invitation]) -> ActivitiesList.Content {
        let approved = activities.filter(\.isApproved)
        let groups: [(id: String, title: String, items: [Activity])] = [
            ("inProgress", "Em andamento", approved.filter { $0.status == .inProgress }),
            ("upcoming", "Próximas", approved.filter { $0.status == .upcoming }.sorted { $0.startsAt < $1.startsAt }),
            ("requested", "Aguardando aprovação", activities.filter { $0.myMembership?.status == .requested }),
            ("finished", "Concluídas", approved.filter { $0.status == .finished }.sorted { $0.startsAt > $1.startsAt }),
        ]
        return ActivitiesList.Content(
            invitations: invitations.map {
                ActivitiesList.InvitationViewModel(
                    id: $0.id, activityID: $0.activityId, activityName: $0.activityName,
                    detail: "Convite de \($0.invitedBy) • começa em \(DateText.date($0.startsAt))",
                    role: $0.role.map { "Função: \($0)" })
            },
            sections: groups.filter { !$0.items.isEmpty }.map {
                ActivitiesList.Section(id: $0.id, title: $0.title, rows: $0.items.map(RowMapper.activity))
            },
            emptyTitle: "Nenhuma atividade vinculada",
            emptyMessage: "Veja as atividades disponíveis e solicite participação na equipe de APH."
        )
    }

    private func availableContent(_ activities: [Activity]) -> ActivitiesList.Content {
        let rows = activities.sorted { $0.startsAt < $1.startsAt }.map(RowMapper.activity)
        return ActivitiesList.Content(
            invitations: [],
            sections: rows.isEmpty ? [] : [ActivitiesList.Section(id: "open", title: "Abertas para participação", rows: rows)],
            emptyTitle: "Nenhuma atividade disponível",
            emptyMessage: "Quando houver atividades abertas para a equipe de APH, elas aparecerão aqui."
        )
    }
}
