import Foundation
import Observation

/// Configuração de ambiente. Em DEBUG o app usa Workers de mock (dados fictícios);
/// passe o argumento de inicialização `-useRealAPI` no scheme para usar o backend.
struct AppEnvironment {
    let baseURL: URL
    let useMocks: Bool

    static var current: AppEnvironment {
        let urlString = Bundle.main.object(forInfoDictionaryKey: "APIBaseURL") as? String
            ?? "https://api.aphescoteiro.example"
        #if DEBUG
        let useMocks = !ProcessInfo.processInfo.arguments.contains("-useRealAPI")
        #else
        let useMocks = false
        #endif
        return AppEnvironment(baseURL: URL(string: urlString)!, useMocks: useMocks)
    }

    static let mock = AppEnvironment(baseURL: URL(string: "https://api.aphescoteiro.example")!, useMocks: true)
}

/// Monta e guarda as dependências compartilhadas. Cada Router usa o container
/// para configurar suas cenas VIP.
@MainActor
@Observable
final class DependencyContainer {
    let environment: AppEnvironment
    let tokenStore: TokenStoreProtocol
    let draftStore: SecureDraftStore
    let session: SessionManager

    let authWorker: AuthWorkerProtocol
    let dashboardWorker: DashboardWorkerProtocol
    let activitiesWorker: ActivitiesWorkerProtocol
    let participantsWorker: ParticipantsWorkerProtocol
    let medicalRecordWorker: MedicalRecordWorkerProtocol
    let occurrencesWorker: OccurrencesWorkerProtocol

    init(environment: AppEnvironment, tokenStore: TokenStoreProtocol = KeychainTokenStore()) {
        self.environment = environment
        self.tokenStore = tokenStore
        self.draftStore = SecureDraftStore()
        self.session = SessionManager(tokenStore: tokenStore)

        if environment.useMocks {
            let store = MockStore()
            authWorker = MockAuthWorker(tokenStore: tokenStore)
            dashboardWorker = MockDashboardWorker(store: store)
            activitiesWorker = MockActivitiesWorker(store: store)
            participantsWorker = MockParticipantsWorker(store: store)
            medicalRecordWorker = MockMedicalRecordWorker(store: store)
            occurrencesWorker = MockOccurrencesWorker(store: store)
        } else {
            let api = APIClient(baseURL: environment.baseURL, tokenStore: tokenStore)
            authWorker = AuthWorker(api: api, tokenStore: tokenStore)
            dashboardWorker = DashboardWorker(api: api)
            activitiesWorker = ActivitiesWorker(api: api)
            participantsWorker = ParticipantsWorker(api: api)
            medicalRecordWorker = MedicalRecordWorker(api: api)
            occurrencesWorker = OccurrencesWorker(api: api)
        }
    }

    static let preview = DependencyContainer(environment: .mock, tokenStore: InMemoryTokenStore())
}
