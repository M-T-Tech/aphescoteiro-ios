import SwiftUI

struct DashboardView: View {
    @State var viewController: DashboardViewController
    @Environment(AppCoordinator.self) private var coordinator

    var body: some View {
        Group {
            switch viewController.state {
            case .idle, .loading:
                LoadingStateView(message: "Carregando seu painel…")
            case .failed(let error):
                MessageStateView(error: error) { viewController.retry() }
            case .loaded(let content):
                loaded(content)
            }
        }
        .screenBackground()
        // Barra azul-marinho sem título: pinta a área da status bar e deixa o texto do relógio branco.
        .aphNavigationBar("")
        .onAppear { viewController.onAppear() }
        .onChange(of: coordinator.occurrencesVersion) {
            Task { await viewController.refresh() }
        }
    }

    private func loaded(_ content: Dashboard.Content) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.xl) {
                header(content)
                VStack(alignment: .leading, spacing: Spacing.xl) {
                    stats(content.stats)
                    if let activity = content.currentActivity { currentActivityCard(activity) }
                    quickActions(currentActivityID: content.currentActivity?.id)
                    recentOccurrences(content.recentOccurrences)
                }
                .padding(.horizontal, Spacing.lg)
            }
            .padding(.bottom, Spacing.xl)
        }
        .refreshable { await viewController.refresh() }
    }

    private func header(_ content: Dashboard.Content) -> some View {
        HStack(alignment: .center, spacing: Spacing.md) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                Text(content.greeting)
                    .font(AppFont.screenTitle)
                    .foregroundStyle(.white)
                Text(content.subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.8))
            }
            Spacer()
            AppLogo(size: 48)
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.top, Spacing.xs)
        .padding(.bottom, Spacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            LinearGradient(colors: [AppColor.navy, AppColor.navyLight], startPoint: .top, endPoint: .bottom)
        )
        // Continua o azul para cima: no "puxar para atualizar" não aparece faixa clara.
        .background(alignment: .top) {
            AppColor.navy.frame(height: 600).offset(y: -600)
        }
    }

    private func stats(_ stats: [Dashboard.Stat]) -> some View {
        HStack(spacing: Spacing.md) {
            ForEach(stats) { StatTile(value: $0.value, label: $0.label, icon: $0.icon) }
        }
    }

    private func currentActivityCard(_ activity: Dashboard.CurrentActivity) -> some View {
        NavigationLink(value: AppRoute.activityDetail(id: activity.id)) {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                HStack {
                    StatusBadge(text: "Em andamento", tone: .success, icon: "dot.radiowaves.left.and.right")
                    Spacer()
                    Image(systemName: "chevron.right").foregroundStyle(.white.opacity(0.7))
                }
                Text(activity.name)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.white)
                    .multilineTextAlignment(.leading)
                Label(activity.location, systemImage: "mappin.and.ellipse")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
                Label(activity.period, systemImage: "calendar")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.85))
            }
            .padding(Spacing.lg)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColor.blue, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityHint("Abre os detalhes da atividade em andamento")
    }

    private func quickActions(currentActivityID: UUID?) -> some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            SectionHeader(title: "Ações rápidas")
            HStack(spacing: Spacing.md) {
                QuickActionButton(title: "Buscar\nparticipante", icon: "magnifyingglass") {
                    coordinator.selectedTab = .search
                }
                QuickActionButton(title: "Novo\natendimento", icon: "plus.circle.fill", highlighted: true) {
                    coordinator.startNewOccurrence(activityID: currentActivityID)
                }
                if let currentActivityID {
                    NavigationLink(value: AppRoute.activityDetail(id: currentActivityID)) {
                        QuickActionLabel(title: "Atividade\natual", icon: "tent.fill")
                    }
                    .buttonStyle(PressableButtonStyle())
                } else {
                    QuickActionButton(title: "Minhas\natividades", icon: "tent.fill") {
                        coordinator.selectedTab = .activities
                    }
                }
            }
        }
    }

    private func recentOccurrences(_ rows: [OccurrenceRowViewModel]) -> some View {
        VStack(alignment: .leading, spacing: Spacing.md) {
            SectionHeader(title: "Últimos atendimentos", actionTitle: rows.isEmpty ? nil : "Ver todos") {
                coordinator.selectedTab = .occurrences
            }
            if rows.isEmpty {
                Text("Nenhum atendimento registrado ainda.")
                    .font(.subheadline)
                    .foregroundStyle(AppColor.textSecondary)
                    .cardStyle()
            } else {
                ForEach(rows) { row in
                    NavigationLink(value: AppRoute.occurrenceDetail(id: row.id)) {
                        OccurrenceRow(viewModel: row)
                    }
                    .buttonStyle(PressableButtonStyle())
                }
            }
        }
    }
}

private struct QuickActionButton: View {
    let title: String
    let icon: String
    var highlighted = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            QuickActionLabel(title: title, icon: icon, highlighted: highlighted)
        }
        .buttonStyle(PressableButtonStyle())
    }
}

private struct QuickActionLabel: View {
    let title: String
    let icon: String
    var highlighted = false

    var body: some View {
        VStack(spacing: Spacing.sm) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundStyle(highlighted ? .white : AppColor.blue)
            Text(title)
                .font(.caption.weight(.semibold))
                .multilineTextAlignment(.center)
                .foregroundStyle(highlighted ? .white : AppColor.navy)
        }
        .frame(maxWidth: .infinity, minHeight: 92)
        .background(highlighted ? AppColor.navy : AppColor.surface,
                    in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        .shadow(color: AppColor.navy.opacity(0.06), radius: 10, y: 3)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    NavigationStack {
        DashboardRouter.makeDashboard(container: .preview).withAppRoutes()
    }
    .environment(DependencyContainer.preview)
    .environment(AppCoordinator())
}
