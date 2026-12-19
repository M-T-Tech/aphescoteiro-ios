import Foundation

@MainActor
protocol OccurrencesListPresentationLogic: AnyObject {
    func presentLoad(response: OccurrencesList.Load.Response)
}

@MainActor
final class OccurrencesListPresenter: OccurrencesListPresentationLogic {
    weak var viewController: OccurrencesListDisplayLogic?

    func presentLoad(response: OccurrencesList.Load.Response) {
        switch response {
        case let .success(occurrences, draft):
            let grouped = Dictionary(grouping: occurrences) { Calendar.current.startOfDay(for: $0.occurredAt) }
            let sections = grouped.keys.sorted(by: >).map { day in
                OccurrencesList.Section(
                    id: day.ISO8601Format(),
                    title: DateText.relativeDay(day),
                    rows: (grouped[day] ?? []).sorted { $0.occurredAt > $1.occurredAt }.map { RowMapper.occurrence($0) })
            }
            let summary = occurrences.count == 1 ? "1 atendimento registrado" : "\(occurrences.count) atendimentos registrados"
            viewController?.displayLoad(viewModel: .init(state: .loaded(.init(sections: sections, summary: summary)),
                                                         draftBanner: banner(for: draft)))
        case let .failure(error, draft):
            viewController?.displayLoad(viewModel: .init(state: .failed(ErrorPresentation.display(for: error)),
                                                         draftBanner: banner(for: draft)))
        }
    }

    private func banner(for draft: OccurrenceForm?) -> OccurrencesList.DraftBanner? {
        guard let draft, draft.hasContent else { return nil }
        let who = draft.participant?.name ?? "participante não selecionado"
        let when = draft.lastSavedAt.map { " • salvo às \(DateText.time($0))" } ?? ""
        return .init(title: "Atendimento não enviado", message: "\(who)\(when)")
    }
}

@MainActor
protocol OccurrenceDetailPresentationLogic: AnyObject {
    func presentLoad(response: OccurrenceDetail.Load.Response)
}

@MainActor
final class OccurrenceDetailPresenter: OccurrenceDetailPresentationLogic {
    weak var viewController: OccurrenceDetailDisplayLogic?

    func presentLoad(response: OccurrenceDetail.Load.Response) {
        switch response {
        case .success(let occurrence):
            viewController?.displayLoad(viewModel: .init(state: .loaded(content(occurrence))))
        case .failure(let error):
            viewController?.displayLoad(viewModel: .init(state: .failed(ErrorPresentation.display(for: error))))
        }
    }

    private func content(_ occurrence: Occurrence) -> OccurrenceDetail.Content {
        var referralDetails: [String] = []
        if let destination = occurrence.referral.destination?.nilIfBlank { referralDetails.append("Destino: \(destination)") }
        if let notes = occurrence.referral.notes?.nilIfBlank { referralDetails.append(notes) }

        return OccurrenceDetail.Content(
            participantName: occurrence.participant.name,
            registrationNumber: occurrence.participant.registrationNumber,
            typeText: occurrence.type.label,
            typeIcon: occurrence.type.icon,
            typeTone: occurrence.type.tone,
            info: [
                .init(icon: "clock.fill", label: "Data e horário", value: DateText.dateTime(occurrence.occurredAt)),
                .init(icon: "tent.fill", label: "Atividade", value: occurrence.activity.name),
                .init(icon: "person.fill.checkmark", label: "Registrado por",
                      value: "\(occurrence.registeredBy) em \(DateText.dateTime(occurrence.createdAt))"),
            ],
            chiefComplaint: occurrence.chiefComplaint,
            initialDescription: occurrence.initialDescription,
            procedures: occurrence.procedures,
            interventions: occurrence.interventions?.nilIfBlank,
            vitalSigns: occurrence.vitalSigns.map(Self.block),
            referralTitle: occurrence.referral.type.label,
            referralIcon: occurrence.referral.type.icon,
            referralDetails: referralDetails,
            finalNotes: occurrence.finalNotes?.nilIfBlank
        )
    }

    static func block(_ reading: VitalSignReading) -> OccurrenceDetail.VitalSignsBlock {
        var values: [(label: String, value: String)] = []
        if let value = reading.heartRate { values.append(("FC", "\(value) bpm")) }
        if let value = reading.respiratoryRate { values.append(("FR", "\(value) irpm")) }
        if let systolic = reading.systolicPressure, let diastolic = reading.diastolicPressure {
            values.append(("PA", "\(systolic)x\(diastolic) mmHg"))
        } else if let systolic = reading.systolicPressure {
            values.append(("PA sist.", "\(systolic) mmHg"))
        }
        if let value = reading.temperature {
            values.append(("Temp.", value.formatted(.number.precision(.fractionLength(1)).locale(DateText.locale)) + " °C"))
        }
        if let value = reading.oxygenSaturation { values.append(("SpO₂", "\(value)%")) }
        if let value = reading.bloodGlucose { values.append(("Glicemia", "\(value) mg/dL")) }
        return .init(time: DateText.time(reading.measuredAt), values: values)
    }
}
