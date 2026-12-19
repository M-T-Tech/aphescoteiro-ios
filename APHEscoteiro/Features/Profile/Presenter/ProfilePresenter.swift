import Foundation

@MainActor
protocol ProfilePresentationLogic: AnyObject {
    func presentLoad(response: Profile.Load.Response)
    func presentChangePassword(response: Profile.ChangePassword.Response)
}

@MainActor
final class ProfilePresenter: ProfilePresentationLogic {
    weak var viewController: ProfileDisplayLogic?

    func presentLoad(response: Profile.Load.Response) {
        switch response {
        case let .success(user, hasDraft):
            viewController?.displayLoad(viewModel: .init(state: .loaded(content(for: user, hasDraft: hasDraft))))
        case let .failure(error, cachedUser, hasDraft):
            if let cachedUser {
                viewController?.displayLoad(viewModel: .init(state: .loaded(content(for: cachedUser, hasDraft: hasDraft))))
            } else {
                viewController?.displayLoad(viewModel: .init(state: .failed(ErrorPresentation.display(for: error))))
            }
        }
    }

    func presentChangePassword(response: Profile.ChangePassword.Response) {
        switch response {
        case .success:
            viewController?.displayChangePassword(viewModel: .init(fieldErrors: [:], generalError: nil, didSucceed: true))
        case .invalid(let issues):
            let errors = issues.mapValues { issue -> String in
                switch issue {
                case .empty: "Campo obrigatório."
                case .tooShort: "Use pelo menos \(ProfileInteractor.minimumPasswordLength) caracteres."
                case .sameAsCurrent: "A nova senha deve ser diferente da atual."
                case .mismatch: "As senhas não conferem."
                }
            }
            viewController?.displayChangePassword(viewModel: .init(fieldErrors: errors, generalError: nil, didSucceed: false))
        case .failure(let error):
            viewController?.displayChangePassword(viewModel: .init(fieldErrors: [:],
                                                                   generalError: ErrorPresentation.message(for: error),
                                                                   didSucceed: false))
        }
    }

    private func content(for user: User, hasDraft: Bool) -> Profile.Content {
        var details = [Profile.Detail(icon: "envelope.fill", label: "E-mail", value: user.email)]
        if let phone = user.phone { details.append(.init(icon: "phone.fill", label: "Telefone", value: phone)) }
        if let registry = user.professionalRegistry {
            details.append(.init(icon: "checkmark.seal.fill", label: "Registro profissional", value: registry))
        }
        if let group = user.scoutGroup { details.append(.init(icon: "flag.fill", label: "Grupo escoteiro", value: group)) }

        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "—"

        return Profile.Content(
            name: user.name,
            initials: user.name.initials,
            profession: user.profession,
            registry: user.professionalRegistry,
            details: details,
            appVersion: "Versão \(version) (\(build))",
            logoutWarning: hasDraft
                ? "Há um atendimento não enviado neste aparelho. Ao sair, o rascunho será apagado."
                : nil
        )
    }
}
