import SwiftUI

// MARK: - Etapa 1: identificação e ocorrência

struct IdentificationStepView: View {
    @Bindable var viewController: NewOccurrenceViewController

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            if let notice = viewController.notice {
                VStack(alignment: .leading, spacing: Spacing.sm) {
                    AlertBanner(title: notice, icon: "tray.and.arrow.up.fill", tone: .warning)
                    Button("Descartar e começar um novo") { viewController.startOver() }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColor.alert)
                }
            }

            FormCard(title: "Participante", icon: "person.fill", error: viewController.errors[.participant]) {
                participant
            }

            FormCard(title: "Atividade", icon: "tent.fill", error: viewController.errors[.activity]) {
                activities
            }

            FormCard(title: "Data e horário", icon: "clock.fill") {
                HStack {
                    DatePicker("Data e horário", selection: $viewController.form.occurredAt, in: ...Date.now)
                        .labelsHidden()
                        .environment(\.locale, DateText.locale)
                    Spacer()
                    Button("Agora") { viewController.setOccurredAtNow() }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(AppColor.blue)
                }
            }

            FormCard(title: "Tipo de ocorrência", icon: "list.bullet.clipboard.fill", error: viewController.errors[.type]) {
                FlowLayout(spacing: Spacing.sm) {
                    ForEach(OccurrenceType.allCases, id: \.self) { type in
                        SelectableChip(title: type.label, icon: type.icon, isSelected: viewController.form.type == type) {
                            viewController.selectType(type)
                        }
                    }
                }
            }

            FormCard(title: "Ocorrência", icon: "text.bubble.fill") {
                VStack(spacing: Spacing.md) {
                    AppTextField(title: "Queixa principal", text: $viewController.form.chiefComplaint,
                                 placeholder: "Ex.: dor no tornozelo direito", capitalization: .sentences,
                                 errorMessage: viewController.errors[.chiefComplaint])
                    AppTextArea(title: "Descrição inicial", text: $viewController.form.initialDescription,
                                placeholder: "O que aconteceu, como foi encontrado, mecanismo do trauma…")
                }
            }
        }
    }

    @ViewBuilder
    private var participant: some View {
        if let participant = viewController.form.participant {
            HStack(spacing: Spacing.md) {
                AvatarView(initials: participant.name.initials)
                VStack(alignment: .leading, spacing: 2) {
                    Text(participant.name).font(.subheadline.weight(.semibold)).foregroundStyle(AppColor.textPrimary)
                    Text("Registro \(participant.registrationNumber) • \(participant.branch)")
                        .font(.caption).foregroundStyle(AppColor.textSecondary)
                    if participant.hasMedicalAlerts {
                        StatusBadge(text: participant.alertsSummary ?? "Possui alertas médicos", tone: .alert,
                                    icon: "exclamationmark.triangle.fill")
                            .padding(.top, 2)
                    }
                }
                Spacer()
                Button("Trocar") { viewController.clearParticipant() }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppColor.blue)
            }
        } else {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                AppTextField(title: "Buscar por nome ou registro", text: $viewController.participantQuery,
                             icon: "magnifyingglass", capitalization: .words)
                    .onChange(of: viewController.participantQuery) { viewController.participantQueryDidChange() }
                if viewController.isSearchingParticipant {
                    ProgressView().frame(maxWidth: .infinity)
                }
                if let message = viewController.participantSearchMessage {
                    Text(message).font(.caption).foregroundStyle(AppColor.textSecondary)
                }
                ForEach(viewController.participantRows) { row in
                    Button { viewController.selectParticipant(registrationNumber: row.id) } label: {
                        HStack(spacing: Spacing.md) {
                            AvatarView(initials: row.initials, size: 36)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(row.name).font(.subheadline.weight(.semibold)).foregroundStyle(AppColor.textPrimary)
                                Text(row.subtitle).font(.caption).foregroundStyle(AppColor.textSecondary)
                            }
                            Spacer()
                            if row.hasAlert {
                                Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(AppColor.alert)
                            }
                        }
                        .padding(.vertical, Spacing.xs)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    Divider()
                }
            }
        }
    }

    @ViewBuilder
    private var activities: some View {
        if let error = viewController.activitiesError {
            Text(error).font(.subheadline).foregroundStyle(AppColor.alert)
        } else if viewController.activityOptions.isEmpty {
            Text("Nenhuma atividade em andamento na qual você esteja aprovado. Atendimentos só podem ser registrados durante a atividade.")
                .font(.subheadline)
                .foregroundStyle(AppColor.textSecondary)
        } else {
            VStack(spacing: Spacing.sm) {
                ForEach(viewController.activityOptions) { option in
                    let isSelected = viewController.form.activityID == option.id
                    Button { viewController.selectActivity(option) } label: {
                        HStack(spacing: Spacing.md) {
                            Image(systemName: isSelected ? "largecircle.fill.circle" : "circle")
                                .font(.title3)
                                .foregroundStyle(isSelected ? AppColor.blue : AppColor.separator)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(option.name).font(.subheadline.weight(.semibold)).foregroundStyle(AppColor.textPrimary)
                                Text(option.detail).font(.caption).foregroundStyle(AppColor.textSecondary)
                            }
                            Spacer()
                        }
                        .padding(Spacing.md)
                        .background(isSelected ? AppColor.lightBlue : AppColor.background,
                                    in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
    }
}

// MARK: - Etapa 2: atendimento

struct CareStepView: View {
    @Bindable var viewController: NewOccurrenceViewController

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            FormCard(title: "Procedimentos", icon: "cross.case.fill", error: viewController.errors[.care]) {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    FlowLayout(spacing: Spacing.sm) {
                        ForEach(NewOccurrence.procedureSuggestions + viewController.customProcedures, id: \.self) { procedure in
                            SelectableChip(title: procedure,
                                           isSelected: viewController.form.procedures.contains(procedure)) {
                                viewController.toggleProcedure(procedure)
                            }
                        }
                    }
                    HStack(alignment: .bottom, spacing: Spacing.sm) {
                        AppTextField(title: "Outro procedimento", text: $viewController.customProcedure,
                                     capitalization: .sentences)
                            .onSubmit { viewController.addCustomProcedure() }
                        Button { viewController.addCustomProcedure() } label: {
                            Image(systemName: "plus")
                                .font(.headline)
                                .foregroundStyle(.white)
                                .frame(width: 50, height: 50)
                                .background(AppColor.blue, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
                        }
                        .accessibilityLabel("Adicionar procedimento")
                    }
                }
            }

            FormCard(title: "Sinais vitais", icon: "waveform.path.ecg") {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    if viewController.form.vitalSigns.isEmpty {
                        Text("Opcional. Registre quando aplicável — você pode adicionar mais de uma aferição.")
                            .font(.subheadline)
                            .foregroundStyle(AppColor.textSecondary)
                    }
                    ForEach($viewController.form.vitalSigns) { $reading in
                        VitalSignsEditor(reading: $reading,
                                         error: viewController.errors[.vitalSigns(reading.id)]) {
                            viewController.removeVitalSigns(id: reading.id)
                        }
                    }
                    AppButton(title: "Adicionar aferição", icon: "plus", kind: .secondary) { viewController.addVitalSigns() }
                }
            }

            FormCard(title: "Intervenções", icon: "hand.raised.fill") {
                AppTextArea(title: "O que foi feito", text: $viewController.form.interventions,
                            placeholder: "Condutas, medicações da ficha administradas, materiais usados…")
            }

            FormCard(title: "Encaminhamento", icon: "arrow.triangle.turn.up.right.diamond.fill") {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    FlowLayout(spacing: Spacing.sm) {
                        ForEach(ReferralType.allCases, id: \.self) { type in
                            SelectableChip(title: type.label, icon: type.icon,
                                           isSelected: viewController.form.referralType == type) {
                                viewController.selectReferral(type)
                            }
                        }
                    }
                    if viewController.form.referralType.requiresDestination {
                        AppTextField(title: "Destino", text: $viewController.form.referralDestination,
                                     icon: "building.2", placeholder: "Ex.: UPA Atibaia", capitalization: .words,
                                     errorMessage: viewController.errors[.referralDestination])
                    }
                    AppTextField(title: "Observação do encaminhamento", text: $viewController.form.referralNotes,
                                 capitalization: .sentences)
                }
            }

            FormCard(title: "Observações finais", icon: "note.text") {
                AppTextArea(title: "Observações", text: $viewController.form.finalNotes,
                            placeholder: "Orientações, contato com responsáveis, reavaliações…")
            }
        }
    }
}

private struct VitalSignsEditor: View {
    @Binding var reading: VitalSignsInput
    let error: String?
    let onRemove: () -> Void

    private let columns = [GridItem(.flexible(), spacing: Spacing.sm), GridItem(.flexible(), spacing: Spacing.sm)]

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack {
                DatePicker("Horário", selection: $reading.measuredAt, displayedComponents: .hourAndMinute)
                    .font(.subheadline.weight(.semibold))
                    .environment(\.locale, DateText.locale)
                Button(role: .destructive, action: onRemove) {
                    Image(systemName: "trash").foregroundStyle(AppColor.alert)
                }
                .accessibilityLabel("Remover aferição")
            }
            LazyVGrid(columns: columns, spacing: Spacing.sm) {
                VitalField(label: "FC", unit: "bpm", text: $reading.heartRate)
                VitalField(label: "FR", unit: "irpm", text: $reading.respiratoryRate)
                VitalField(label: "PA sistólica", unit: "mmHg", text: $reading.systolic)
                VitalField(label: "PA diastólica", unit: "mmHg", text: $reading.diastolic)
                VitalField(label: "Temperatura", unit: "°C", text: $reading.temperature, decimal: true)
                VitalField(label: "SpO₂", unit: "%", text: $reading.oxygenSaturation)
                VitalField(label: "Glicemia", unit: "mg/dL", text: $reading.glucose)
            }
            if let error {
                Text(error).font(.caption).foregroundStyle(AppColor.alert)
            }
        }
        .padding(Spacing.md)
        .background(AppColor.background, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
    }
}

private struct VitalField: View {
    let label: String
    let unit: String
    @Binding var text: String
    var decimal = false

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.caption2.weight(.medium)).foregroundStyle(AppColor.textSecondary)
            HStack(spacing: 4) {
                TextField("—", text: $text)
                    .keyboardType(decimal ? .decimalPad : .numberPad)
                    .font(.body.monospacedDigit().weight(.semibold))
                    .foregroundStyle(AppColor.navy)
                Text(unit).font(.caption2).foregroundStyle(AppColor.textSecondary)
            }
            .padding(.horizontal, Spacing.sm)
            .frame(height: 40)
            .background(AppColor.surface, in: RoundedRectangle(cornerRadius: Radius.sm, style: .continuous))
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label) em \(unit)")
    }
}

// MARK: - Revisão

struct ReviewStepView: View {
    @Bindable var viewController: NewOccurrenceViewController

    private var form: OccurrenceForm { viewController.form }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.lg) {
            if case let .failed(title, message) = viewController.phase {
                AlertBanner(title: title, message: message, icon: "wifi.exclamationmark", tone: .warning)
            } else {
                Text("Confira os dados antes de enviar. Depois de enviado, o atendimento fica no histórico do jovem.")
                    .font(.subheadline)
                    .foregroundStyle(AppColor.textSecondary)
            }

            ReviewCard(title: "Identificação e ocorrência", onEdit: { viewController.edit(step: .identification) }) {
                ReviewLine(label: "Participante", value: form.participant.map { "\($0.name) (\($0.registrationNumber))" })
                ReviewLine(label: "Atividade", value: form.activityName)
                ReviewLine(label: "Data e horário", value: DateText.dateTime(form.occurredAt))
                ReviewLine(label: "Tipo", value: form.type?.label)
                ReviewLine(label: "Queixa principal", value: form.chiefComplaint.nilIfBlank)
                ReviewLine(label: "Descrição inicial", value: form.initialDescription.nilIfBlank)
            }

            ReviewCard(title: "Atendimento", onEdit: { viewController.edit(step: .care) }) {
                ReviewLine(label: "Procedimentos", value: form.procedures.isEmpty ? nil : form.procedures.joined(separator: ", "))
                ReviewLine(label: "Sinais vitais", value: vitalSignsSummary)
                ReviewLine(label: "Intervenções", value: form.interventions.nilIfBlank)
                ReviewLine(label: "Encaminhamento", value: referralSummary)
                ReviewLine(label: "Observações finais", value: form.finalNotes.nilIfBlank)
            }
        }
    }

    private var vitalSignsSummary: String? {
        let readings = form.vitalSigns.filter { !$0.isEmpty }
        guard !readings.isEmpty else { return nil }
        return readings.map { reading in
            var parts: [String] = []
            if !reading.heartRate.trimmed.isEmpty { parts.append("FC \(reading.heartRate.trimmed)") }
            if !reading.respiratoryRate.trimmed.isEmpty { parts.append("FR \(reading.respiratoryRate.trimmed)") }
            if !reading.systolic.trimmed.isEmpty {
                parts.append("PA \(reading.systolic.trimmed)x\(reading.diastolic.trimmed.isEmpty ? "?" : reading.diastolic.trimmed)")
            }
            if !reading.temperature.trimmed.isEmpty { parts.append("T \(reading.temperature.trimmed)°C") }
            if !reading.oxygenSaturation.trimmed.isEmpty { parts.append("SpO₂ \(reading.oxygenSaturation.trimmed)%") }
            if !reading.glucose.trimmed.isEmpty { parts.append("Glic. \(reading.glucose.trimmed)") }
            return "\(DateText.time(reading.measuredAt)) — " + parts.joined(separator: " · ")
        }
        .joined(separator: "\n")
    }

    private var referralSummary: String {
        var text = form.referralType.label
        if form.referralType.requiresDestination, let destination = form.referralDestination.nilIfBlank {
            text += " — \(destination)"
        }
        if let notes = form.referralNotes.nilIfBlank { text += "\n\(notes)" }
        return text
    }
}

private struct ReviewCard<Content: View>: View {
    let title: String
    let onEdit: () -> Void
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack {
                Text(title).font(AppFont.sectionTitle).foregroundStyle(AppColor.textPrimary)
                Spacer()
                Button("Editar", action: onEdit)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppColor.blue)
            }
            content
        }
        .cardStyle()
    }
}

private struct ReviewLine: View {
    let label: String
    let value: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.caption).foregroundStyle(AppColor.textSecondary)
            Text(value ?? "Não informado")
                .font(.subheadline)
                .foregroundStyle(value == nil ? AppColor.textSecondary : AppColor.textPrimary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Cartão de formulário

private struct FormCard<Content: View>: View {
    let title: String
    let icon: String
    var error: String?
    let content: Content

    init(title: String, icon: String, error: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.icon = icon
        self.error = error
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            Label(title, systemImage: icon)
                .font(AppFont.sectionTitle)
                .foregroundStyle(AppColor.textPrimary)
            content
            if let error {
                Label(error, systemImage: "exclamationmark.circle.fill")
                    .font(.caption)
                    .foregroundStyle(AppColor.alert)
            }
        }
        .cardStyle()
        .overlay(
            RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                .stroke(error == nil ? .clear : AppColor.alert.opacity(0.6), lineWidth: 1)
        )
    }
}
