import SwiftUI

struct OccurrencesListView: View {
    @State var viewController: OccurrencesListViewController
    @Environment(AppCoordinator.self) private var coordinator

    var body: some View {
        VStack(spacing: 0) {
            topActions
            content
        }
        .screenBackground()
        .aphNavigationBar("Ocorrências")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button { coordinator.startNewOccurrence() } label: { Image(systemName: "plus") }
                    .accessibilityLabel("Novo atendimento")
            }
        }
        .onAppear { viewController.onAppear() }
        .onChange(of: coordinator.occurrencesVersion) { Task { await viewController.refresh() } }
        .onChange(of: coordinator.newOccurrence == nil) { _, closed in
            // Atualiza o aviso de rascunho quando o formulário é fechado.
            if closed { Task { await viewController.refresh() } }
        }
    }

    private var topActions: some View {
        VStack(spacing: Spacing.md) {
            if let banner = viewController.draftBanner {
                Button { coordinator.startNewOccurrence() } label: {
                    HStack(spacing: Spacing.md) {
                        Image(systemName: "tray.and.arrow.up.fill")
                            .font(.title3)
                            .foregroundStyle(AppColor.warning)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(banner.title).font(.subheadline.weight(.bold)).foregroundStyle(AppColor.warning)
                            Text(banner.message).font(.caption).foregroundStyle(AppColor.textPrimary)
                        }
                        Spacer()
                        Text("Continuar").font(.subheadline.weight(.semibold)).foregroundStyle(AppColor.blue)
                    }
                    .padding(Spacing.md)
                    .background(AppColor.warningBackground, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
                }
                .buttonStyle(PressableButtonStyle())
                .accessibilityHint("Abre o atendimento salvo neste aparelho para revisar e reenviar")
            } else {
                AppButton(title: "Novo atendimento", icon: "plus.circle.fill") { coordinator.startNewOccurrence() }
            }
        }
        .padding(Spacing.lg)
        .background(AppColor.surface)
    }

    @ViewBuilder
    private var content: some View {
        switch viewController.state {
        case .idle, .loading:
            LoadingStateView(message: "Carregando histórico…")
        case .failed(let error):
            MessageStateView(error: error) { viewController.onAppear() }
        case .loaded(let content) where content.sections.isEmpty:
            MessageStateView(icon: "cross.case", title: "Nenhum atendimento ainda",
                             message: "Os atendimentos que você registrar aparecerão aqui.")
        case .loaded(let content):
            ScrollView {
                LazyVStack(alignment: .leading, spacing: Spacing.sm) {
                    Text(content.summary)
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(AppColor.textSecondary)
                    ForEach(content.sections) { section in
                        SectionHeader(title: section.title).padding(.top, Spacing.md)
                        ForEach(section.rows) { row in
                            NavigationLink(value: AppRoute.occurrenceDetail(id: row.id)) {
                                OccurrenceRow(viewModel: row)
                            }
                            .buttonStyle(PressableButtonStyle())
                        }
                    }
                }
                .padding(Spacing.lg)
            }
            .refreshable { await viewController.refresh() }
        }
    }
}

struct OccurrenceDetailView: View {
    @State var viewController: OccurrenceDetailViewController

    var body: some View {
        Group {
            switch viewController.state {
            case .idle, .loading:
                LoadingStateView()
            case .failed(let error):
                MessageStateView(error: error) { viewController.load() }
            case .loaded(let content):
                loaded(content)
            }
        }
        .screenBackground()
        .aphNavigationBar("Atendimento")
        .onAppear { viewController.onAppear() }
    }

    private func loaded(_ content: OccurrenceDetail.Content) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                NavigationLink(value: AppRoute.participant(registrationNumber: content.registrationNumber)) {
                    HStack(spacing: Spacing.md) {
                        Image(systemName: content.typeIcon)
                            .font(.title2)
                            .foregroundStyle(content.typeTone.foreground)
                            .frame(width: 52, height: 52)
                            .background(content.typeTone.background, in: RoundedRectangle(cornerRadius: Radius.md))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(content.participantName).font(.title3.weight(.bold)).foregroundStyle(AppColor.textPrimary)
                            StatusBadge(text: content.typeText, tone: content.typeTone)
                        }
                        Spacer()
                        Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(AppColor.separator)
                    }
                    .cardStyle()
                }
                .buttonStyle(PressableButtonStyle())

                VStack(alignment: .leading, spacing: Spacing.md) {
                    ForEach(content.info) { InfoRow(icon: $0.icon, label: $0.label, value: $0.value) }
                }
                .cardStyle()

                DetailSection(title: "Queixa principal") { Text(content.chiefComplaint).font(.subheadline.weight(.semibold)) }
                if !content.initialDescription.isEmpty {
                    DetailSection(title: "Descrição inicial") { Text(content.initialDescription).font(.subheadline) }
                }
                DetailSection(title: "Procedimentos") { TagList(items: content.procedures, emptyText: "Nenhum registrado") }
                if let interventions = content.interventions {
                    DetailSection(title: "Intervenções") { Text(interventions).font(.subheadline) }
                }
                if !content.vitalSigns.isEmpty {
                    DetailSection(title: "Sinais vitais") {
                        VStack(alignment: .leading, spacing: Spacing.md) {
                            ForEach(content.vitalSigns) { VitalSignsSummary(block: $0) }
                        }
                    }
                }
                DetailSection(title: "Encaminhamento") {
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Label(content.referralTitle, systemImage: content.referralIcon)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(AppColor.navy)
                        ForEach(content.referralDetails, id: \.self) {
                            Text($0).font(.subheadline).foregroundStyle(AppColor.textSecondary)
                        }
                    }
                }
                if let notes = content.finalNotes {
                    DetailSection(title: "Observações finais") { Text(notes).font(.subheadline) }
                }
            }
            .padding(Spacing.lg)
        }
    }
}

struct DetailSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Text(title).font(.caption.weight(.semibold)).foregroundStyle(AppColor.textSecondary).textCase(.uppercase)
            content.foregroundStyle(AppColor.textPrimary)
        }
        .cardStyle()
    }
}

struct VitalSignsSummary: View {
    let block: OccurrenceDetail.VitalSignsBlock

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            Label(block.time, systemImage: "clock").font(.caption.weight(.semibold)).foregroundStyle(AppColor.blue)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), alignment: .leading)], alignment: .leading, spacing: Spacing.sm) {
                ForEach(block.values, id: \.label) { item in
                    VStack(alignment: .leading, spacing: 0) {
                        Text(item.label).font(.caption2).foregroundStyle(AppColor.textSecondary)
                        Text(item.value).font(.subheadline.weight(.semibold)).foregroundStyle(AppColor.navy)
                    }
                }
            }
        }
    }
}
