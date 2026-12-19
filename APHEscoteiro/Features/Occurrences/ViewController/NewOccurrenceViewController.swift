import Foundation
import Observation

@MainActor
protocol NewOccurrenceDisplayLogic: AnyObject {
    func displayLoad(viewModel: NewOccurrence.Load.ViewModel)
    func displaySearchParticipant(viewModel: NewOccurrence.SearchParticipant.ViewModel)
    func displayValidate(viewModel: NewOccurrence.Validate.ViewModel)
    func displayDraftSaved(text: String)
    func displaySubmit(viewModel: NewOccurrence.Submit.ViewModel)
}

@MainActor
@Observable
final class NewOccurrenceViewController: NewOccurrenceDisplayLogic {
    var form = OccurrenceForm()
    private(set) var isLoading = true
    private(set) var activityOptions: [NewOccurrence.ActivityOption] = []
    private(set) var notice: String?
    private(set) var activitiesError: String?
    private(set) var errors: [NewOccurrence.Field: String] = [:]
    private(set) var phase: NewOccurrence.Phase = .editing
    private(set) var draftStatus: String?

    var participantQuery = ""
    private(set) var participantRows: [ParticipantRowViewModel] = []
    private(set) var participantSearchMessage: String?
    private(set) var isSearchingParticipant = false

    var customProcedure = ""
    var isExitConfirmationPresented = false

    @ObservationIgnored let prefill: NewOccurrencePrefill
    @ObservationIgnored var interactor: NewOccurrenceBusinessLogic?
    @ObservationIgnored private var participantCandidates: [Participant] = []
    @ObservationIgnored private var draftTask: Task<Void, Never>?
    @ObservationIgnored private var searchTask: Task<Void, Never>?
    @ObservationIgnored private var hasStarted = false

    init(prefill: NewOccurrencePrefill) {
        self.prefill = prefill
    }

    var isSubmitting: Bool { phase == .submitting }

    var didRegister: Bool {
        if case .success = phase { return true }
        return false
    }

    /// Pede confirmação ao fechar se houver dados que ainda não foram enviados.
    var shouldConfirmExit: Bool { !didRegister && form.hasContent }

    var customProcedures: [String] {
        form.procedures.filter { !NewOccurrence.procedureSuggestions.contains($0) }
    }

    // MARK: - Ciclo de vida

    func onAppear() {
        guard !hasStarted else { return }
        hasStarted = true
        load()
    }

    func startOver() {
        interactor?.discard(request: .init())
        isLoading = true
        notice = nil
        errors = [:]
        draftStatus = nil
        load()
    }

    private func load() {
        let request = NewOccurrence.Load.Request(participant: prefill.participant, activityID: prefill.activityID)
        Task { await interactor?.load(request: request) }
    }

    /// Autosave com debounce: o rascunho cifrado é atualizado ~1 s após a última alteração.
    func formDidChange() {
        guard !isLoading, !didRegister, !isSubmitting else { return }
        draftTask?.cancel()
        let request = NewOccurrence.SaveDraft.Request(form: form)
        draftTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(900))
            guard !Task.isCancelled else { return }
            self?.interactor?.saveDraft(request: request)
        }
    }

    // MARK: - Etapa 1

    func participantQueryDidChange() {
        searchTask?.cancel()
        let request = NewOccurrence.SearchParticipant.Request(query: participantQuery)
        isSearchingParticipant = request.query.trimmed.count >= ParticipantSearch.minimumQueryLength
        searchTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(350))
            guard !Task.isCancelled else { return }
            await self?.interactor?.searchParticipant(request: request)
        }
    }

    func selectParticipant(registrationNumber: String) {
        guard let participant = participantCandidates.first(where: { $0.registrationNumber == registrationNumber }) else { return }
        form.participant = participant
        participantQuery = ""
        participantRows = []
        participantSearchMessage = nil
        errors[.participant] = nil
    }

    func clearParticipant() {
        form.participant = nil
    }

    func selectActivity(_ option: NewOccurrence.ActivityOption) {
        form.activityID = option.id
        form.activityName = option.name
        errors[.activity] = nil
    }

    func selectType(_ type: OccurrenceType) {
        form.type = type
        errors[.type] = nil
    }

    func setOccurredAtNow() {
        form.occurredAt = .now
    }

    // MARK: - Etapa 2

    func toggleProcedure(_ procedure: String) {
        if let index = form.procedures.firstIndex(of: procedure) {
            form.procedures.remove(at: index)
        } else {
            form.procedures.append(procedure)
            errors[.care] = nil
        }
    }

    func addCustomProcedure() {
        let procedure = customProcedure.trimmed
        guard !procedure.isEmpty, !form.procedures.contains(procedure) else { return }
        form.procedures.append(procedure)
        customProcedure = ""
        errors[.care] = nil
    }

    func addVitalSigns() {
        form.vitalSigns.append(VitalSignsInput())
    }

    func removeVitalSigns(id: UUID) {
        form.vitalSigns.removeAll { $0.id == id }
        errors[.vitalSigns(id)] = nil
    }

    func selectReferral(_ type: ReferralType) {
        form.referralType = type
        if !type.requiresDestination { errors[.referralDestination] = nil }
    }

    // MARK: - Navegação entre etapas

    func next() {
        hideKeyboard()
        interactor?.validate(request: .init(form: form, step: form.step))
    }

    func back() {
        hideKeyboard()
        if let previous = NewOccurrence.Step(rawValue: form.step.rawValue - 1) { form.step = previous }
    }

    func edit(step: NewOccurrence.Step) {
        form.step = step
    }

    func submit() {
        guard !isSubmitting else { return }
        draftTask?.cancel()
        phase = .submitting
        let request = NewOccurrence.Submit.Request(form: form)
        Task { await interactor?.submit(request: request) }
    }

    func keepDraftAndExit() {
        draftTask?.cancel()
        interactor?.saveDraft(request: .init(form: form))
    }

    func discardDraft() {
        draftTask?.cancel()
        interactor?.discard(request: .init())
    }

    // MARK: - NewOccurrenceDisplayLogic

    func displayLoad(viewModel: NewOccurrence.Load.ViewModel) {
        form = viewModel.form
        activityOptions = viewModel.activityOptions
        notice = viewModel.notice
        activitiesError = viewModel.activitiesError
        isLoading = false
    }

    func displaySearchParticipant(viewModel: NewOccurrence.SearchParticipant.ViewModel) {
        if let query = viewModel.query, query != participantQuery { return }   // resposta antiga
        isSearchingParticipant = false
        participantCandidates = viewModel.participants
        participantRows = viewModel.rows
        participantSearchMessage = viewModel.message
    }

    func displayValidate(viewModel: NewOccurrence.Validate.ViewModel) {
        errors = viewModel.errors
        if let next = viewModel.nextStep { form.step = next }
    }

    func displayDraftSaved(text: String) {
        draftStatus = text
    }

    func displaySubmit(viewModel: NewOccurrence.Submit.ViewModel) {
        phase = viewModel.phase
        errors = viewModel.errors
        if let step = viewModel.returnToStep { form.step = step }
        if case .failed = viewModel.phase { draftStatus = "Salvo neste aparelho" }
    }
}
