import SwiftUI

struct ProfileView: View {
    @State var viewController: ProfileViewController

    var body: some View {
        Group {
            switch viewController.state {
            case .idle, .loading:
                LoadingStateView()
            case .failed(let error):
                MessageStateView(error: error) { viewController.onAppear() }
            case .loaded(let content):
                loaded(content)
            }
        }
        .screenBackground()
        .aphNavigationBar("Perfil")
        .onAppear { viewController.onAppear() }
        .sheet(isPresented: $viewController.isChangePasswordPresented) {
            ChangePasswordSheet(viewController: viewController)
        }
        .toast($viewController.toast)
    }

    private func loaded(_ content: Profile.Content) -> some View {
        ScrollView {
            VStack(spacing: Spacing.lg) {
                identification(content)

                VStack(alignment: .leading, spacing: Spacing.md) {
                    SectionHeader(title: "Dados cadastrais")
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        ForEach(content.details) { InfoRow(icon: $0.icon, label: $0.label, value: $0.value) }
                    }
                    .cardStyle()
                }

                VStack(alignment: .leading, spacing: Spacing.md) {
                    SectionHeader(title: "Conta e segurança")
                    VStack(spacing: 0) {
                        SettingsRow(icon: "key.fill", title: "Alterar senha") { viewController.didTapChangePassword() }
                        Divider().padding(.leading, 52)
                        SettingsRow(icon: "gearshape.fill", title: "Configurações", badge: "Em breve", action: nil)
                        Divider().padding(.leading, 52)
                        SettingsRow(icon: "lock.shield.fill", title: "Privacidade e dados",
                                    badge: "Em breve", action: nil)
                    }
                    .cardStyle(padding: 0)
                }

                VStack(spacing: Spacing.sm) {
                    AppButton(title: "Sair da conta", icon: "rectangle.portrait.and.arrow.right",
                              kind: .destructive, isLoading: viewController.isLoggingOut) {
                        viewController.isLogoutConfirmationPresented = true
                    }
                    Text(content.appVersion)
                        .font(.caption)
                        .foregroundStyle(AppColor.textSecondary)
                }
                .padding(.top, Spacing.sm)
            }
            .padding(Spacing.lg)
        }
        .confirmationDialog("Sair da conta?", isPresented: $viewController.isLogoutConfirmationPresented,
                            titleVisibility: .visible) {
            Button("Sair", role: .destructive) { viewController.didConfirmLogout() }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text(content.logoutWarning ?? "Você precisará entrar novamente para acessar o app.")
        }
    }

    private func identification(_ content: Profile.Content) -> some View {
        VStack(spacing: Spacing.sm) {
            AvatarView(initials: content.initials, size: 84, light: true)
            Text(content.name)
                .font(.title3.weight(.bold))
                .foregroundStyle(.white)
            Text(content.profession)
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.85))
            if let registry = content.registry {
                StatusBadge(text: registry, tone: .info, icon: "checkmark.seal.fill")
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Spacing.xl)
        .background(AppColor.headerGradient, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

private struct SettingsRow: View {
    let icon: String
    let title: String
    var badge: String?
    let action: (() -> Void)?

    var body: some View {
        Button { action?() } label: {
            HStack(spacing: Spacing.md) {
                Image(systemName: icon)
                    .foregroundStyle(AppColor.blue)
                    .frame(width: 28, height: 28)
                    .background(AppColor.lightBlue, in: RoundedRectangle(cornerRadius: 7))
                Text(title).foregroundStyle(AppColor.textPrimary)
                Spacer()
                if let badge { StatusBadge(text: badge, tone: .neutral) }
                if action != nil {
                    Image(systemName: "chevron.right").font(.caption.weight(.semibold)).foregroundStyle(AppColor.separator)
                }
            }
            .padding(.horizontal, Spacing.lg)
            .frame(minHeight: 54)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(action == nil)
    }
}

private struct ChangePasswordSheet: View {
    @Bindable var viewController: ProfileViewController
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.lg) {
                    if let error = viewController.passwordGeneralError {
                        AlertBanner(title: error, icon: "exclamationmark.circle.fill")
                    }
                    AppTextField(title: "Senha atual", text: $viewController.currentPassword, icon: "lock",
                                 isSecure: true, contentType: .password,
                                 errorMessage: viewController.passwordErrors[.current])
                    AppTextField(title: "Nova senha", text: $viewController.newPassword, icon: "lock.rotation",
                                 isSecure: true, contentType: .newPassword,
                                 errorMessage: viewController.passwordErrors[.new])
                    AppTextField(title: "Confirme a nova senha", text: $viewController.confirmation, icon: "lock.rotation",
                                 isSecure: true, contentType: .newPassword,
                                 errorMessage: viewController.passwordErrors[.confirmation])
                    Text("Use pelo menos \(ProfileInteractor.minimumPasswordLength) caracteres.")
                        .font(.caption)
                        .foregroundStyle(AppColor.textSecondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    AppButton(title: "Salvar nova senha", icon: "checkmark", isLoading: viewController.isSavingPassword) {
                        viewController.didTapSavePassword()
                    }
                }
                .padding(Spacing.xl)
            }
            .screenBackground()
            .aphNavigationBar("Alterar senha")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancelar") { dismiss() } }
            }
        }
    }
}

#Preview {
    NavigationStack { ProfileRouter.makeProfile(container: .preview) }
}
