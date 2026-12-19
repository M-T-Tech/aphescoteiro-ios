import Foundation

@MainActor
protocol NewOccurrencePresentationLogic: AnyObject {
    func presentLoad(response: NewOccurrence.Load.Response)
    func presentSearchParticipant(response: NewOccurrence.SearchParticipant.Response)
    func presentValidate(response: NewOccurrence.Validate.Response)
    func presentDraftSaved(at date: Date)
    func presentSubmit(response: NewOccurrence.Submit.Response)
}

@MainActor
final class NewOccurrencePresenter: NewOccurrencePresentationLogic {
    weak var viewController: NewOccurrenceDisplayLogic?

    func presentLoad(response: NewOccurrence.Load.Response) {
        let options = response.activities.map {
            NewOccurrence.ActivityOption(id: $0.id, name: $0.name,
                                         detail: "\($0.status.label) • \(DateText.range($0.startsAt, $0.endsAt))")
        }
        let notice = response.restoredDraft
            ? "Recuperamos um atendimento não enviado. Revise os dados antes de enviar."
            : nil
        viewController?.displayLoad(viewModel: .init(
            form: response.form,
            activityOptions: options,
            notice: notice,
            activitiesError: response.activitiesError.map { "Não foi possível carregar suas atividades. \(ErrorPresentation.message(for: $0))" }
        ))
    }

    func presentSearchParticipant(response: NewOccurrence.SearchParticipant.Response) {
        let viewModel: NewOccurrence.SearchParticipant.ViewModel
        switch response {
        case .tooShort:
            viewModel = .init(query: nil, participants: [], rows: [], message: nil)
        case let .results(query, participants):
            viewModel = .init(query: query, participants: participants, rows: participants.map(RowMapper.participant),
                              message: participants.isEmpty ? "Nenhum jovem encontrado nas suas atividades." : nil)
        case let .failure(query, error):
            viewModel = .init(query: query, participants: [], rows: [], message: ErrorPresentation.message(for: error))
        }
        viewController?.displaySearchParticipant(viewModel: viewModel)
    }

    func presentValidate(response: NewOccurrence.Validate.Response) {
        let next: NewOccurrence.Step? = response.issues.isEmpty
            ? NewOccurrence.Step(rawValue: response.step.rawValue + 1)
            : nil
        viewController?.displayValidate(viewModel: .init(errors: Self.messages(for: response.issues), nextStep: next))
    }

    func presentDraftSaved(at date: Date) {
        viewController?.displayDraftSaved(text: "Rascunho salvo às \(DateText.time(date))")
    }

    func presentSubmit(response: NewOccurrence.Submit.Response) {
        let viewModel: NewOccurrence.Submit.ViewModel
        switch response {
        case .invalid(let validation):
            let identificationFields: Set<NewOccurrence.Field> = [.participant, .activity, .type, .chiefComplaint]
            let step: NewOccurrence.Step = validation.issues.keys.contains(where: identificationFields.contains)
                ? .identification
                : .care
            viewModel = .init(phase: .editing, errors: Self.messages(for: validation.issues), returnToStep: step)
        case .success(let occurrence):
            viewModel = .init(
                phase: .success(title: "Atendimento registrado",
                                message: "\(occurrence.participant.name) • \(occurrence.type.label) às \(DateText.time(occurrence.occurredAt))"),
                errors: [:], returnToStep: nil)
        case let .failure(error, draftSaved):
            let isConnectivity = (error as? APIError)?.isConnectivityIssue ?? false
            let title = isConnectivity ? "Não foi possível enviar" : ErrorPresentation.display(for: error).title
            var message = isConnectivity
                ? "Sem conexão com o servidor."
                : ErrorPresentation.message(for: error)
            if draftSaved {
                message += " O atendimento ficou salvo neste aparelho de forma segura. Tente reenviar quando a conexão voltar."
            }
            viewModel = .init(phase: .failed(title: title, message: message), errors: [:], returnToStep: nil)
        }
        viewController?.displaySubmit(viewModel: viewModel)
    }

    static func messages(for issues: [NewOccurrence.Field: NewOccurrence.Issue]) -> [NewOccurrence.Field: String] {
        var messages: [NewOccurrence.Field: String] = [:]
        for (field, issue) in issues {
            switch issue {
            case .missing:
                messages[field] = switch field {
                case .participant: "Selecione o participante."
                case .activity: "Selecione a atividade."
                case .type: "Escolha o tipo de ocorrência."
                case .chiefComplaint: "Descreva a queixa principal."
                case .care: "Registre ao menos um procedimento ou a intervenção realizada."
                case .referralDestination: "Informe para onde o jovem foi encaminhado."
                case .vitalSigns: "Verifique os sinais vitais."
                }
            case let .vitalSignOutOfRange(name, range):
                messages[field] = "\(name) fora da faixa esperada (\(Int(range.lowerBound))–\(Int(range.upperBound))). Confira o valor."
            case .vitalSignNotNumeric(let name):
                messages[field] = "\(name): use apenas números."
            }
        }
        return messages
    }
}
