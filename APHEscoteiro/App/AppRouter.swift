import SwiftUI
import Observation

// MARK: - Rotas de navegação (push)

/// Destinos empilháveis em qualquer aba. As Views usam `NavigationLink(value:)`
/// e o `RouteDestinationView` pede a cena ao Router da funcionalidade.
enum AppRoute: Hashable {
    case activityDetail(id: UUID)
    case activityParticipants(id: UUID, name: String)
    case participant(registrationNumber: String)
    case medicalRecord(registrationNumber: String, name: String)
    case occurrenceDetail(id: UUID)
}

struct RouteDestinationView: View {
    @Environment(DependencyContainer.self) private var container
    let route: AppRoute

    var body: some View {
        switch route {
        case .activityDetail(let id):
            ActivitiesRouter.makeDetail(container: container, activityID: id)
        case let .activityParticipants(id, name):
            ParticipantsRouter.makeActivityParticipants(container: container, activityID: id, activityName: name)
        case .participant(let registrationNumber):
            ParticipantsRouter.makeProfile(container: container, registrationNumber: registrationNumber)
        case let .medicalRecord(registrationNumber, name):
            MedicalRecordRouter.makeMedicalRecord(container: container, registrationNumber: registrationNumber, participantName: name)
        case .occurrenceDetail(let id):
            OccurrencesRouter.makeDetail(container: container, occurrenceID: id)
        }
    }
}

extension View {
    func withAppRoutes() -> some View {
        navigationDestination(for: AppRoute.self) { RouteDestinationView(route: $0) }
    }
}

// MARK: - Coordenação entre abas

enum AppTab: Hashable {
    case home, activities, search, occurrences, profile
}

struct NewOccurrencePrefill: Identifiable {
    let id = UUID()
    var participant: Participant?
    var activityID: UUID?
}

/// Estado de navegação compartilhado: aba selecionada e o fluxo de novo atendimento,
/// que pode ser aberto do Início, do perfil do jovem, da atividade ou da aba Ocorrências.
@MainActor
@Observable
final class AppCoordinator {
    var selectedTab: AppTab = .home
    var newOccurrence: NewOccurrencePrefill?
    /// Incrementado a cada atendimento registrado, para as listas recarregarem.
    private(set) var occurrencesVersion = 0

    func startNewOccurrence(participant: Participant? = nil, activityID: UUID? = nil) {
        newOccurrence = NewOccurrencePrefill(participant: participant, activityID: activityID)
    }

    func finishNewOccurrence(registered: Bool) {
        newOccurrence = nil
        if registered { occurrencesVersion += 1 }
    }
}

// MARK: - Raiz

struct AppRootView: View {
    @Environment(DependencyContainer.self) private var container

    var body: some View {
        Group {
            switch container.session.state {
            case .restoring:
                SplashView()
            case .signedOut:
                AuthenticationRouter.makeLogin(container: container)
                    .transition(.opacity)
            case .signedIn:
                MainTabView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: container.session.state)
        .task { await container.session.restore(using: container.authWorker) }
    }
}

struct MainTabView: View {
    @Environment(DependencyContainer.self) private var container
    @State private var coordinator = AppCoordinator()

    var body: some View {
        TabView(selection: $coordinator.selectedTab) {
            NavigationStack {
                DashboardRouter.makeDashboard(container: container).withAppRoutes()
            }
            .tabItem { Label("Início", systemImage: "house.fill") }
            .tabBarEdgeFade()
            .tag(AppTab.home)

            NavigationStack {
                ActivitiesRouter.makeList(container: container).withAppRoutes()
            }
            .tabItem { Label("Atividades", systemImage: "tent.fill") }
            .tabBarEdgeFade()
            .tag(AppTab.activities)

            NavigationStack {
                ParticipantsRouter.makeSearch(container: container).withAppRoutes()
            }
            .tabItem { Label("Buscar", systemImage: "magnifyingglass") }
            .tabBarEdgeFade()
            .tag(AppTab.search)

            NavigationStack {
                OccurrencesRouter.makeList(container: container).withAppRoutes()
            }
            .tabItem { Label("Ocorrências", systemImage: "cross.case.fill") }
            .tabBarEdgeFade()
            .tag(AppTab.occurrences)

            NavigationStack {
                ProfileRouter.makeProfile(container: container).withAppRoutes()
            }
            .tabItem { Label("Perfil", systemImage: "person.crop.circle.fill") }
            .tabBarEdgeFade()
            .tag(AppTab.profile)
        }
        .tint(AppColor.navy)
        .fullScreenCover(item: $coordinator.newOccurrence) { prefill in
            OccurrencesRouter.makeNewOccurrence(container: container, prefill: prefill) { registered in
                coordinator.finishNewOccurrence(registered: registered)
            }
            .environment(container)
            .environment(coordinator)
        }
        .environment(coordinator)
    }
}

struct SplashView: View {
    var body: some View {
        ZStack {
            AppColor.loginGradient.ignoresSafeArea()
            VStack(spacing: Spacing.lg) {
                AppLogo(size: 96)
                ProgressView().tint(.white)
            }
        }
    }
}
