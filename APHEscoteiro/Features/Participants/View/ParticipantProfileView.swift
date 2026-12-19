import SwiftUI

struct ParticipantProfileView: View {
    @State var viewController: ParticipantProfileViewController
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
        .aphNavigationBar("Perfil do jovem")
        .onAppear { viewController.onAppear() }
        .onChange(of: coordinator.occurrencesVersion) { viewController.load() }
    }

    private func loaded(_ content: ParticipantProfile.Content) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                header(content)

                if let alert = content.alert {
                    AlertBanner(title: "Atenção", message: alert)
                }

                VStack(spacing: Spacing.md) {
                    NavigationLink(value: AppRoute.medicalRecord(registrationNumber: content.participant.registrationNumber,
                                                                 name: content.name)) {
                        ActionRow(icon: "heart.text.square.fill", title: "Ficha médica",
                                  subtitle: "Alergias, medicamentos, condições e contatos")
                    }
                    .buttonStyle(PressableButtonStyle())

                    AppButton(title: "Registrar atendimento", icon: "plus.circle.fill") {
                        coordinator.startNewOccurrence(participant: content.participant)
                    }
                }

                VStack(alignment: .leading, spacing: Spacing.md) {
                    SectionHeader(title: "Histórico de ocorrências")
                    if let message = content.historyMessage {
                        Text(message)
                            .font(.subheadline)
                            .foregroundStyle(AppColor.textSecondary)
                            .cardStyle()
                    }
                    ForEach(content.history) { row in
                        NavigationLink(value: AppRoute.occurrenceDetail(id: row.id)) {
                            OccurrenceRow(viewModel: row)
                        }
                        .buttonStyle(PressableButtonStyle())
                    }
                }
            }
            .padding(Spacing.lg)
        }
        .refreshable { viewController.load() }
    }

    private func header(_ content: ParticipantProfile.Content) -> some View {
        HStack(spacing: Spacing.lg) {
            AvatarView(initials: content.initials, size: 68, light: true)
            VStack(alignment: .leading, spacing: 4) {
                Text(content.name)
                    .font(.title3.weight(.bold))
                    .foregroundStyle(.white)
                Text(content.headline)
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(.white.opacity(0.9))
                Text(content.registrationText)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
                Text(content.scoutGroup)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.8))
            }
            Spacer(minLength: 0)
        }
        .padding(Spacing.lg)
        .background(AppColor.headerGradient, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

private struct ActionRow: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundStyle(AppColor.alert)
                .frame(width: 44, height: 44)
                .background(AppColor.alertBackground, in: RoundedRectangle(cornerRadius: Radius.sm, style: .continuous))
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.headline).foregroundStyle(AppColor.textPrimary)
                Text(subtitle).font(.caption).foregroundStyle(AppColor.textSecondary)
            }
            Spacer()
            Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(AppColor.separator)
        }
        .cardStyle()
    }
}

struct ActivityParticipantsView: View {
    @State var viewController: ActivityParticipantsViewController

    var body: some View {
        Group {
            switch viewController.state {
            case .idle, .loading:
                LoadingStateView(message: "Carregando participantes…")
            case .failed(let error):
                MessageStateView(error: error) { viewController.load() }
            case .loaded(let content):
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: Spacing.sm) {
                        Text(content.countText)
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(AppColor.textSecondary)
                        ForEach(viewController.filteredRows) { row in
                            NavigationLink(value: AppRoute.participant(registrationNumber: row.id)) {
                                ParticipantRow(viewModel: row)
                            }
                            .buttonStyle(PressableButtonStyle())
                        }
                    }
                    .padding(Spacing.lg)
                }
                .searchable(text: $viewController.filter, prompt: "Filtrar por nome ou registro")
            }
        }
        .screenBackground()
        .aphNavigationBar(viewController.activityName)
        .onAppear { viewController.onAppear() }
    }
}
