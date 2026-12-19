import Foundation

@MainActor
protocol ParticipantSearchPresentationLogic: AnyObject {
    func presentSearch(response: ParticipantSearch.Search.Response)
}

@MainActor
final class ParticipantSearchPresenter: ParticipantSearchPresentationLogic {
    weak var viewController: ParticipantSearchDisplayLogic?

    func presentSearch(response: ParticipantSearch.Search.Response) {
        let viewModel: ParticipantSearch.Search.ViewModel
        switch response {
        case .tooShort(let query):
            viewModel = .init(query: query, state: .hint)
        case .searching(let query):
            viewModel = .init(query: query, state: .loading)
        case let .results(query, participants) where participants.isEmpty:
            viewModel = .init(query: query, state: .empty(
                title: "Nenhum jovem encontrado",
                message: "Confira o nome ou o número de registro. Só aparecem jovens das atividades em que você está aprovado."))
        case let .results(query, participants):
            let header = participants.count == 1 ? "1 jovem encontrado" : "\(participants.count) jovens encontrados"
            viewModel = .init(query: query, state: .results(header: header, rows: participants.map(RowMapper.participant)))
        case let .failure(query, error):
            viewModel = .init(query: query, state: .failed(ErrorPresentation.display(for: error)))
        }
        viewController?.displaySearch(viewModel: viewModel)
    }
}
