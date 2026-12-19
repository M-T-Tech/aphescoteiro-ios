import SwiftUI

struct LoginView: View {
    @State var viewController: LoginViewController
    @Environment(DependencyContainer.self) private var container
    @FocusState private var focusedField: Field?

    private enum Field { case email, password }

    var body: some View {
        ZStack {
            AppColor.loginGradient.ignoresSafeArea()
            ScrollView {
                VStack(spacing: Spacing.xl) {
                    header
                    form
                    Text("Acesso exclusivo para profissionais de APH cadastrados.")
                        .font(.footnote)
                        .foregroundStyle(.white.opacity(0.7))
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal, Spacing.xl)
                .padding(.top, 56)
                .padding(.bottom, Spacing.xl)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .sheet(isPresented: $viewController.isPasswordResetPresented) {
            PasswordResetSheet(viewController: viewController)
                .presentationDetents([.medium])
        }
    }

    private var header: some View {
        VStack(spacing: Spacing.sm) {
            AppLogo(size: 108)
                .padding(.bottom, Spacing.sm)
            Text("APH")
                .font(.system(size: 42, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
            Text("Chefe Escoteiro")
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white.opacity(0.9))
            Text("Atendimento Pré-Hospitalar em atividades escoteiras")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.75))
                .multilineTextAlignment(.center)
        }
        .accessibilityElement(children: .combine)
    }

    private var form: some View {
        VStack(spacing: Spacing.lg) {
            if let message = container.session.expiredMessage, viewController.generalError == nil {
                AlertBanner(title: message, icon: "clock.fill", tone: .warning)
            }
            if let generalError = viewController.generalError {
                AlertBanner(title: generalError, icon: "exclamationmark.circle.fill")
            }

            AppTextField(title: "E-mail", text: $viewController.email, icon: "envelope",
                         placeholder: "seu@email.com", keyboard: .emailAddress, contentType: .username,
                         errorMessage: viewController.emailError)
                .focused($focusedField, equals: .email)
                .submitLabel(.next)
                .onSubmit { focusedField = .password }

            AppTextField(title: "Senha", text: $viewController.password, icon: "lock",
                         isSecure: true, contentType: .password,
                         errorMessage: viewController.passwordError)
                .focused($focusedField, equals: .password)
                .submitLabel(.go)
                .onSubmit { viewController.didTapLogin() }

            AppButton(title: "Entrar", icon: "arrow.right.circle.fill", isLoading: viewController.isLoading) {
                focusedField = nil
                viewController.didTapLogin()
            }
            .padding(.top, Spacing.xs)

            Button("Esqueci minha senha") { viewController.didTapForgotPassword() }
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(AppColor.blue)

            #if DEBUG
            if container.environment.useMocks {
                Text("Modo demonstração: use qualquer e-mail válido e senha.")
                    .font(.caption)
                    .foregroundStyle(AppColor.textSecondary)
                    .multilineTextAlignment(.center)
            }
            #endif
        }
        .cardStyle(padding: Spacing.xl)
    }
}

private struct PasswordResetSheet: View {
    @Bindable var viewController: LoginViewController
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                Text("Informe o e-mail cadastrado para receber as instruções de redefinição de senha.")
                    .font(.subheadline)
                    .foregroundStyle(AppColor.textSecondary)
                AppTextField(title: "E-mail", text: $viewController.resetEmail, icon: "envelope",
                             keyboard: .emailAddress, contentType: .emailAddress)
                if let message = viewController.resetMessage {
                    AlertBanner(title: message,
                                icon: viewController.resetIsError ? "exclamationmark.circle.fill" : "checkmark.circle.fill",
                                tone: viewController.resetIsError ? .alert : .success)
                }
                AppButton(title: "Enviar instruções", icon: "paperplane.fill", isLoading: viewController.isSendingReset) {
                    viewController.didTapSendReset()
                }
                Spacer()
            }
            .padding(Spacing.xl)
            .screenBackground()
            .aphNavigationBar("Recuperar senha")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fechar") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    AuthenticationRouter.makeLogin(container: .preview)
        .environment(DependencyContainer.preview)
}
