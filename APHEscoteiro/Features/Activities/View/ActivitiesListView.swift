import SwiftUI

struct ActivitiesListView: View {
    @State var viewController: ActivitiesListViewController

    var body: some View {
        VStack(spacing: 0) {
            Picker("Lista", selection: $viewController.scope) {
                Text("Minhas atividades").tag(ActivityScope.mine)
                Text("Disponíveis").tag(ActivityScope.available)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, Spacing.lg)
            .padding(.vertical, Spacing.md)
            .background(AppColor.surface)

            content
        }
        .screenBackground()
        .aphNavigationBar("Atividades")
        .onAppear { viewController.onAppear() }
        .onChange(of: viewController.scope) { viewController.loadIfNeeded() }
        .toast($viewController.toast)
    }

    @ViewBuilder
    private var content: some View {
        switch viewController.currentState {
        case .idle, .loading:
            LoadingStateView(message: "Carregando atividades…")
        case .failed(let error):
            MessageStateView(error: error) { viewController.retry() }
        case .loaded(let content):
            if content.isEmpty {
                ScrollView {
                    MessageStateView(icon: "tent", title: content.emptyTitle, message: content.emptyMessage,
                                     actionTitle: viewController.scope == .mine ? "Ver disponíveis" : nil) {
                        viewController.scope = .available
                    }
                    .padding(.top, Spacing.xxl)
                }
                .refreshable { await viewController.refresh() }
            } else {
                list(content)
            }
        }
    }

    private func list(_ content: ActivitiesList.Content) -> some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: Spacing.md) {
                if !content.invitations.isEmpty {
                    SectionHeader(title: "Convites recebidos")
                    ForEach(content.invitations) { invitation in
                        InvitationCard(invitation: invitation,
                                       isResponding: viewController.respondingInvitationID == invitation.id,
                                       onAccept: { viewController.respond(to: invitation, accept: true) },
                                       onDecline: { viewController.respond(to: invitation, accept: false) })
                    }
                }
                ForEach(content.sections) { section in
                    SectionHeader(title: section.title).padding(.top, Spacing.sm)
                    ForEach(section.rows) { row in
                        NavigationLink(value: AppRoute.activityDetail(id: row.id)) {
                            ActivityRow(viewModel: row)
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

private struct InvitationCard: View {
    let invitation: ActivitiesList.InvitationViewModel
    let isResponding: Bool
    let onAccept: () -> Void
    let onDecline: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            HStack(alignment: .top, spacing: Spacing.md) {
                Image(systemName: "envelope.badge.fill")
                    .font(.title3)
                    .foregroundStyle(AppColor.warning)
                    .frame(width: 40, height: 40)
                    .background(AppColor.warningBackground, in: Circle())
                VStack(alignment: .leading, spacing: 3) {
                    Text(invitation.activityName).font(.headline).foregroundStyle(AppColor.textPrimary)
                    Text(invitation.detail).font(.caption).foregroundStyle(AppColor.textSecondary)
                    if let role = invitation.role {
                        Text(role).font(.caption.weight(.semibold)).foregroundStyle(AppColor.blue)
                    }
                }
            }
            HStack(spacing: Spacing.md) {
                AppButton(title: "Recusar", kind: .secondary, isEnabled: !isResponding, action: onDecline)
                AppButton(title: "Aceitar", icon: "checkmark", isLoading: isResponding, action: onAccept)
            }
            NavigationLink(value: AppRoute.activityDetail(id: invitation.activityID)) {
                Text("Ver detalhes da atividade")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppColor.blue)
                    .frame(maxWidth: .infinity)
            }
        }
        .cardStyle()
        .overlay(
            RoundedRectangle(cornerRadius: Radius.lg, style: .continuous)
                .stroke(AppColor.warning.opacity(0.35), lineWidth: 1)
        )
    }
}

#Preview {
    NavigationStack { ActivitiesRouter.makeList(container: .preview).withAppRoutes() }
        .environment(DependencyContainer.preview)
        .environment(AppCoordinator())
}
