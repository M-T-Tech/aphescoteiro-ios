import Foundation
import Observation

@MainActor
protocol ProfileDisplayLogic: AnyObject {
    func displayLoad(viewModel: Profile.Load.ViewModel)
    func displayChangePassword(viewModel: Profile.ChangePassword.ViewModel)
}

@MainActor
@Observable
final class ProfileViewController: ProfileDisplayLogic {
    private(set) var state: LoadState<Profile.Content> = .idle

    var isLogoutConfirmationPresented = false
    private(set) var isLoggingOut = false

    var isChangePasswordPresented = false
    var currentPassword = ""
    var newPassword = ""
    var confirmation = ""
    private(set) var passwordErrors: [Profile.PasswordField: String] = [:]
    private(set) var passwordGeneralError: String?
    private(set) var isSavingPassword = false
    var toast: ToastMessage?

    @ObservationIgnored var interactor: ProfileBusinessLogic?

    func onAppear() {
        if case .loaded = state {
            Task { await interactor?.load(request: .init()) }   // atualiza aviso de rascunho
            return
        }
        state = .loading
        Task { await interactor?.load(request: .init()) }
    }

    func didTapChangePassword() {
        currentPassword = ""
        newPassword = ""
        confirmation = ""
        passwordErrors = [:]
        passwordGeneralError = nil
        isChangePasswordPresented = true
    }

    func didTapSavePassword() {
        guard !isSavingPassword else { return }
        isSavingPassword = true
        let request = Profile.ChangePassword.Request(current: currentPassword, new: newPassword, confirmation: confirmation)
        Task { await interactor?.changePassword(request: request) }
    }

    func didConfirmLogout() {
        isLoggingOut = true
        Task { await interactor?.logout(request: .init()) }
    }

    // MARK: - ProfileDisplayLogic

    func displayLoad(viewModel: Profile.Load.ViewModel) {
        state = viewModel.state
    }

    func displayChangePassword(viewModel: Profile.ChangePassword.ViewModel) {
        isSavingPassword = false
        passwordErrors = viewModel.fieldErrors
        passwordGeneralError = viewModel.generalError
        if viewModel.didSucceed {
            isChangePasswordPresented = false
            toast = ToastMessage(text: "Senha alterada com sucesso")
        }
    }
}
