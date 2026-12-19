import Foundation

@MainActor
protocol DashboardPresentationLogic: AnyObject {
    func presentLoad(response: Dashboard.Load.Response)
}

@MainActor
final class DashboardPresenter: DashboardPresentationLogic {
    weak var viewController: DashboardDisplayLogic?
    var now: () -> Date = { .now }

    func presentLoad(response: Dashboard.Load.Response) {
        switch response {
        case let .success(summary, user):
            let content = Dashboard.Content(
                greeting: greeting(for: user),
                subtitle: summary.currentActivity == nil
                    ? "Nenhuma atividade em andamento agora."
                    : "Você está em atividade. Bom trabalho!",
                stats: [
                    .init(id: "occurrences", value: "\(summary.totalOccurrences)", label: "Atendimentos", icon: "cross.case.fill"),
                    .init(id: "activities", value: "\(summary.linkedActivities)", label: "Atividades", icon: "tent.fill"),
                    .init(id: "pending", value: "\(summary.pendingItems)", label: "Pendências", icon: "bell.badge.fill"),
                ],
                currentActivity: summary.currentActivity.map {
                    Dashboard.CurrentActivity(id: $0.id, name: $0.name, location: $0.location,
                                              period: DateText.range($0.startsAt, $0.endsAt))
                },
                recentOccurrences: summary.recentOccurrences.map { RowMapper.occurrence($0) }
            )
            viewController?.displayLoad(viewModel: .init(state: .loaded(content)))
        case .failure(let error):
            viewController?.displayLoad(viewModel: .init(state: .failed(ErrorPresentation.display(for: error))))
        }
    }

    private func greeting(for user: User?) -> String {
        let hour = Calendar.current.component(.hour, from: now())
        let salutation = switch hour {
        case 5..<12: "Bom dia"
        case 12..<18: "Boa tarde"
        default: "Boa noite"
        }
        guard let user else { return salutation }
        return "\(salutation), \(user.firstName)"
    }
}
