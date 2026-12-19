import SwiftUI

struct ActivityDetailView: View {
    @State var viewController: ActivityDetailViewController
    @Environment(AppCoordinator.self) private var coordinator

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
        .aphNavigationBar("Atividade")
        .onAppear { viewController.onAppear() }
        .toast($viewController.toast)
    }

    private func loaded(_ content: ActivityDetail.Content) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                header(content)
                membershipCard(content)

                if content.canRegisterOccurrence {
                    AppButton(title: "Novo atendimento nesta atividade", icon: "plus.circle.fill") {
                        coordinator.startNewOccurrence(activityID: content.id)
                    }
                }

                VStack(alignment: .leading, spacing: Spacing.md) {
                    ForEach(content.info) { InfoRow(icon: $0.icon, label: $0.label, value: $0.value) }
                }
                .cardStyle()

                participantsCard(content)
                teamCard(content)
            }
            .padding(Spacing.lg)
        }
    }

    private func header(_ content: ActivityDetail.Content) -> some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            StatusBadge(text: content.statusText, tone: content.statusTone)
            Text(content.name)
                .font(AppFont.screenTitle)
                .foregroundStyle(AppColor.textPrimary)
            Text(content.description)
                .font(.subheadline)
                .foregroundStyle(AppColor.textSecondary)
        }
        .cardStyle()
    }

    @ViewBuilder
    private func membershipCard(_ content: ActivityDetail.Content) -> some View {
        switch content.membership {
        case let .invited(invitationID, role):
            VStack(alignment: .leading, spacing: Spacing.md) {
                AlertBanner(title: "Você foi convidado para esta atividade",
                            message: role.map { "Função: \($0)" },
                            icon: "envelope.badge.fill", tone: .warning)
                HStack(spacing: Spacing.md) {
                    AppButton(title: "Recusar", kind: .secondary, isEnabled: !viewController.isActing) {
                        viewController.isDeclineConfirmationPresented = true
                    }
                    AppButton(title: "Aceitar convite", icon: "checkmark", isLoading: viewController.isActing) {
                        viewController.accept(invitationID: invitationID)
                    }
                }
            }
            .cardStyle()
            .confirmationDialog("Recusar o convite?", isPresented: $viewController.isDeclineConfirmationPresented,
                                titleVisibility: .visible) {
                Button("Recusar convite", role: .destructive) { viewController.decline(invitationID: invitationID) }
                Button("Cancelar", role: .cancel) {}
            }
        case .canRequest:
            VStack(alignment: .leading, spacing: Spacing.md) {
                Text("Quer atuar nesta atividade?")
                    .font(.headline)
                    .foregroundStyle(AppColor.textPrimary)
                Text("A coordenação analisa a solicitação. Após a aprovação você poderá consultar os participantes e registrar atendimentos.")
                    .font(.subheadline)
                    .foregroundStyle(AppColor.textSecondary)
                AppButton(title: "Solicitar participação", icon: "hand.raised.fill", isLoading: viewController.isActing) {
                    viewController.requestParticipation()
                }
            }
            .cardStyle()
        case .pending:
            AlertBanner(title: "Solicitação enviada",
                        message: "Aguardando aprovação da coordenação da atividade.",
                        icon: "hourglass", tone: .warning)
        case .approved(let role):
            AlertBanner(title: "Você faz parte da equipe", message: role, icon: "checkmark.seal.fill", tone: .success)
        case .closed(let message):
            AlertBanner(title: message, icon: "info.circle.fill", tone: .neutral)
        }
    }

    private func participantsCard(_ content: ActivityDetail.Content) -> some View {
        Group {
            if content.canSeeParticipants {
                NavigationLink(value: AppRoute.activityParticipants(id: content.id, name: content.name)) {
                    participantsLabel(content, locked: false)
                }
                .buttonStyle(PressableButtonStyle())
            } else {
                participantsLabel(content, locked: true)
            }
        }
    }

    private func participantsLabel(_ content: ActivityDetail.Content, locked: Bool) -> some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: locked ? "lock.fill" : "person.3.fill")
                .foregroundStyle(AppColor.blue)
                .frame(width: 40, height: 40)
                .background(AppColor.lightBlue, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text("Participantes").font(.headline).foregroundStyle(AppColor.textPrimary)
                Text(locked ? "Disponível após a aprovação na equipe" : content.participantsText)
                    .font(.caption)
                    .foregroundStyle(AppColor.textSecondary)
            }
            Spacer()
            if !locked {
                Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(AppColor.separator)
            }
        }
        .cardStyle()
    }

    private func teamCard(_ content: ActivityDetail.Content) -> some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            SectionHeader(title: content.teamTitle)
            if content.team.isEmpty {
                Text("Nenhum profissional confirmado ainda.")
                    .font(.subheadline)
                    .foregroundStyle(AppColor.textSecondary)
            } else {
                ForEach(content.team) { member in
                    HStack(spacing: Spacing.md) {
                        AvatarView(initials: member.initials, size: 36)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(member.name).font(.subheadline.weight(.semibold)).foregroundStyle(AppColor.textPrimary)
                            Text(member.detail).font(.caption).foregroundStyle(AppColor.textSecondary)
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
            }
        }
        .cardStyle()
    }
}
