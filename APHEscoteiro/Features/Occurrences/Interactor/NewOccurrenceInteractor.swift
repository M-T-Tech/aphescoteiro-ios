import Foundation

@MainActor
protocol NewOccurrenceBusinessLogic: AnyObject {
    func load(request: NewOccurrence.Load.Request) async
    func searchParticipant(request: NewOccurrence.SearchParticipant.Request) async
    func validate(request: NewOccurrence.Validate.Request)
    func saveDraft(request: NewOccurrence.SaveDraft.Request)
    func submit(request: NewOccurrence.Submit.Request) async
    func discard(request: NewOccurrence.Discard.Request)
}

/// Regras de plausibilidade dos sinais vitais (valores fora da faixa provavelmente são erro de digitação).
enum VitalSignsRules {
    struct Rule {
        let keyPath: KeyPath<VitalSignsInput, String>
        let name: String
        let range: ClosedRange<Double>
        let allowsDecimal: Bool
    }

    static let rules: [Rule] = [
        Rule(keyPath: \.heartRate, name: "FC", range: 20...250, allowsDecimal: false),
        Rule(keyPath: \.respiratoryRate, name: "FR", range: 4...60, allowsDecimal: false),
        Rule(keyPath: \.systolic, name: "PA sistólica", range: 50...260, allowsDecimal: false),
        Rule(keyPath: \.diastolic, name: "PA diastólica", range: 30...160, allowsDecimal: false),
        Rule(keyPath: \.temperature, name: "Temperatura", range: 30...43, allowsDecimal: true),
        Rule(keyPath: \.oxygenSaturation, name: "SpO₂", range: 50...100, allowsDecimal: false),
        Rule(keyPath: \.glucose, name: "Glicemia", range: 20...600, allowsDecimal: false),
    ]

    static func number(_ text: String) -> Double? {
        Double(text.trimmed.replacingOccurrences(of: ",", with: "."))
    }

    static func integer(_ text: String) -> Int? {
        number(text).map { Int($0.rounded()) }
    }

    static func issue(for input: VitalSignsInput) -> NewOccurrence.Issue? {
        for rule in rules {
            let text = input[keyPath: rule.keyPath].trimmed
            guard !text.isEmpty else { continue }
            guard let value = number(text), rule.allowsDecimal || value == value.rounded() else {
                return .vitalSignNotNumeric(name: rule.name)
            }
            guard rule.range.contains(value) else {
                return .vitalSignOutOfRange(name: rule.name, range: rule.range)
            }
        }
        return nil
    }
}

@MainActor
final class NewOccurrenceInteractor: NewOccurrenceBusinessLogic {
    private let presenter: NewOccurrencePresentationLogic
    private let occurrencesWorker: OccurrencesWorkerProtocol
    private let activitiesWorker: ActivitiesWorkerProtocol
    private let participantsWorker: ParticipantsWorkerProtocol
    private let draftStore: SecureDraftStore

    init(presenter: NewOccurrencePresentationLogic,
         occurrencesWorker: OccurrencesWorkerProtocol,
         activitiesWorker: ActivitiesWorkerProtocol,
         participantsWorker: ParticipantsWorkerProtocol,
         draftStore: SecureDraftStore) {
        self.presenter = presenter
        self.occurrencesWorker = occurrencesWorker
        self.activitiesWorker = activitiesWorker
        self.participantsWorker = participantsWorker
        self.draftStore = draftStore
    }

    // MARK: - Carregamento

    /// Recupera o rascunho, se houver; senão parte do pré-preenchimento (jovem/atividade).
    func load(request: NewOccurrence.Load.Request) async {
        var form: OccurrenceForm
        var restored = false
        if let draft = draftStore.load(OccurrenceForm.self), draft.hasContent {
            form = draft
            restored = true
        } else {
            form = OccurrenceForm()
            form.participant = request.participant
            form.activityID = request.activityID
        }

        var activities: [Activity] = []
        var activitiesError: Error?
        do {
            // Atendimentos só podem ser registrados em atividades em andamento.
            activities = try await activitiesWorker.fetchActivities(scope: .mine)
                .filter { $0.isApproved && $0.status == .inProgress }
                .sorted { $0.startsAt < $1.startsAt }
        } catch {
            activitiesError = error
        }

        if activitiesError == nil {
            if let id = form.activityID, !activities.contains(where: { $0.id == id }) {
                form.activityID = nil
            }
            if form.activityID == nil {
                // Com uma única atividade em andamento, ela já vem selecionada.
                form.activityID = activities.count == 1 ? activities.first?.id : nil
            }
            form.activityName = activities.first(where: { $0.id == form.activityID })?.name
        }

        presenter.presentLoad(response: .init(form: form, activities: activities,
                                              restoredDraft: restored, activitiesError: activitiesError))
    }

    func searchParticipant(request: NewOccurrence.SearchParticipant.Request) async {
        let query = request.query.trimmed
        guard query.count >= ParticipantSearch.minimumQueryLength else {
            presenter.presentSearchParticipant(response: .tooShort)
            return
        }
        do {
            let results = try await participantsWorker.search(query: query)
            presenter.presentSearchParticipant(response: .results(query: request.query, results))
        } catch {
            presenter.presentSearchParticipant(response: .failure(query: request.query, error))
        }
    }

    // MARK: - Validação

    func validate(request: NewOccurrence.Validate.Request) {
        presenter.presentValidate(response: .init(step: request.step, issues: Self.issues(for: request.form, step: request.step)))
    }

    static func issues(for form: OccurrenceForm, step: NewOccurrence.Step) -> [NewOccurrence.Field: NewOccurrence.Issue] {
        var issues: [NewOccurrence.Field: NewOccurrence.Issue] = [:]
        if step == .identification || step == .review {
            if form.participant == nil { issues[.participant] = .missing }
            if form.activityID == nil { issues[.activity] = .missing }
            if form.type == nil { issues[.type] = .missing }
            if form.chiefComplaint.trimmed.isEmpty { issues[.chiefComplaint] = .missing }
        }
        if step == .care || step == .review {
            if form.procedures.isEmpty && form.interventions.trimmed.isEmpty { issues[.care] = .missing }
            if form.referralType.requiresDestination && form.referralDestination.trimmed.isEmpty {
                issues[.referralDestination] = .missing
            }
            for reading in form.vitalSigns {
                if let issue = VitalSignsRules.issue(for: reading) { issues[.vitalSigns(reading.id)] = issue }
            }
        }
        return issues
    }

    // MARK: - Rascunho e envio

    func saveDraft(request: NewOccurrence.SaveDraft.Request) {
        guard request.form.hasContent else { return }
        var form = request.form
        form.lastSavedAt = .now
        do {
            try draftStore.save(form)
            presenter.presentDraftSaved(at: form.lastSavedAt ?? .now)
        } catch {
            // Falha ao salvar o rascunho não bloqueia o preenchimento.
        }
    }

    func submit(request: NewOccurrence.Submit.Request) async {
        let issues = Self.issues(for: request.form, step: .review)
        guard issues.isEmpty, let body = Self.makeBody(from: request.form) else {
            presenter.presentSubmit(response: .invalid(.init(step: .review, issues: issues)))
            return
        }

        // Salva antes de enviar: se a conexão cair, nada se perde.
        var form = request.form
        form.lastSavedAt = .now
        let draftSaved = (try? draftStore.save(form)) != nil

        do {
            let occurrence = try await occurrencesWorker.createOccurrence(body, idempotencyKey: form.idempotencyKey)
            draftStore.clear()
            presenter.presentSubmit(response: .success(occurrence))
        } catch {
            presenter.presentSubmit(response: .failure(error, draftSaved: draftSaved))
        }
    }

    func discard(request: NewOccurrence.Discard.Request) {
        draftStore.clear()
    }

    static func makeBody(from form: OccurrenceForm) -> CreateOccurrenceBody? {
        guard let participant = form.participant, let activityID = form.activityID, let type = form.type else { return nil }
        let readings = form.vitalSigns.filter { !$0.isEmpty }.map { input in
            VitalSignReading(measuredAt: input.measuredAt,
                             heartRate: VitalSignsRules.integer(input.heartRate),
                             respiratoryRate: VitalSignsRules.integer(input.respiratoryRate),
                             systolicPressure: VitalSignsRules.integer(input.systolic),
                             diastolicPressure: VitalSignsRules.integer(input.diastolic),
                             temperature: VitalSignsRules.number(input.temperature),
                             oxygenSaturation: VitalSignsRules.integer(input.oxygenSaturation),
                             bloodGlucose: VitalSignsRules.integer(input.glucose))
        }
        return CreateOccurrenceBody(
            participantRegistrationNumber: participant.registrationNumber,
            activityId: activityID,
            occurredAt: form.occurredAt,
            type: type,
            chiefComplaint: form.chiefComplaint.trimmed,
            initialDescription: form.initialDescription.trimmed,
            procedures: form.procedures,
            interventions: form.interventions.nilIfBlank,
            vitalSigns: readings,
            referral: Referral(type: form.referralType,
                               destination: form.referralType.requiresDestination ? form.referralDestination.nilIfBlank : nil,
                               notes: form.referralNotes.nilIfBlank),
            finalNotes: form.finalNotes.nilIfBlank
        )
    }
}
