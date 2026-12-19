import SwiftUI

/// Novo atendimento em duas etapas + revisão:
/// 1. Identificação e ocorrência · 2. Atendimento · Revisão e envio.
struct NewOccurrenceView: View {
    @State var viewController: NewOccurrenceViewController
    let onFinish: (Bool) -> Void

    var body: some View {
        NavigationStack {
            Group {
                if viewController.isLoading {
                    LoadingStateView(message: "Preparando o formulário…")
                } else if case let .success(title, message) = viewController.phase {
                    OccurrenceSuccessView(title: title, message: message) { onFinish(true) }
                } else {
                    formContent
                }
            }
            .screenBackground()
            .aphNavigationBar(viewController.didRegister ? "Concluído" : "Novo atendimento")
            .toolbar {
                if !viewController.didRegister {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Fechar") { close() }.disabled(viewController.isSubmitting)
                    }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("OK") { hideKeyboard() }
                }
            }
        }
        .interactiveDismissDisabled()
        .onAppear { viewController.onAppear() }
        .onChange(of: viewController.form) { viewController.formDidChange() }
        .confirmationDialog("Sair do atendimento?", isPresented: $viewController.isExitConfirmationPresented,
                            titleVisibility: .visible) {
            Button("Manter rascunho e sair") {
                viewController.keepDraftAndExit()
                onFinish(false)
            }
            Button("Descartar atendimento", role: .destructive) {
                viewController.discardDraft()
                onFinish(false)
            }
            Button("Continuar preenchendo", role: .cancel) {}
        } message: {
            Text("O rascunho fica salvo e cifrado neste aparelho até ser enviado.")
        }
    }

    private var formContent: some View {
        VStack(spacing: 0) {
            StepIndicator(current: viewController.form.step)
            ScrollViewReader { proxy in
                ScrollView {
                    Group {
                        switch viewController.form.step {
                        case .identification: IdentificationStepView(viewController: viewController)
                        case .care: CareStepView(viewController: viewController)
                        case .review: ReviewStepView(viewController: viewController)
                        }
                    }
                    .padding(Spacing.lg)
                    .id("top")
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: viewController.form.step) { proxy.scrollTo("top", anchor: .top) }
            }
        }
        .safeAreaInset(edge: .bottom) { bottomBar }
    }

    private var bottomBar: some View {
        VStack(spacing: Spacing.xs) {
            HStack(spacing: Spacing.md) {
                if viewController.form.step != .identification {
                    AppButton(title: "Voltar", icon: "chevron.left", kind: .secondary,
                              isEnabled: !viewController.isSubmitting) { viewController.back() }
                        .frame(maxWidth: 140)
                }
                switch viewController.form.step {
                case .identification, .care:
                    AppButton(title: "Continuar", icon: "chevron.right") { viewController.next() }
                case .review:
                    AppButton(title: isRetry ? "Tentar novamente" : "Enviar atendimento",
                              icon: isRetry ? "arrow.clockwise" : "paperplane.fill",
                              isLoading: viewController.isSubmitting) { viewController.submit() }
                }
            }
            if let status = viewController.draftStatus {
                Label(status, systemImage: "lock.fill")
                    .font(.caption2)
                    .foregroundStyle(AppColor.textSecondary)
            }
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.top, Spacing.md)
        .padding(.bottom, Spacing.sm)
        .background(.bar)
    }

    private var isRetry: Bool {
        if case .failed = viewController.phase { return true }
        return false
    }

    private func close() {
        if viewController.shouldConfirmExit {
            viewController.isExitConfirmationPresented = true
        } else {
            viewController.discardDraft()
            onFinish(viewController.didRegister)
        }
    }
}

private struct StepIndicator: View {
    let current: NewOccurrence.Step

    var body: some View {
        HStack(spacing: Spacing.sm) {
            ForEach(NewOccurrence.Step.allCases, id: \.self) { step in
                VStack(spacing: 6) {
                    Capsule()
                        .fill(step.rawValue <= current.rawValue ? AppColor.blue : AppColor.separator)
                        .frame(height: 4)
                    Text(title(step))
                        .font(.caption2.weight(step == current ? .bold : .regular))
                        .foregroundStyle(step == current ? AppColor.navy : AppColor.textSecondary)
                }
            }
        }
        .padding(.horizontal, Spacing.lg)
        .padding(.vertical, Spacing.md)
        .background(AppColor.surface)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityText)
    }

    private func title(_ step: NewOccurrence.Step) -> String {
        switch step {
        case .identification: "1. Identificação"
        case .care: "2. Atendimento"
        case .review: "Revisão"
        }
    }

    private var accessibilityText: String {
        current == .review ? "Revisão antes do envio" : "Etapa \(current.rawValue) de 2: \(title(current))"
    }
}

private struct OccurrenceSuccessView: View {
    let title: String
    let message: String
    let onDone: () -> Void

    var body: some View {
        VStack(spacing: Spacing.lg) {
            Spacer()
            Image(systemName: "checkmark")
                .font(.system(size: 44, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 104, height: 104)
                .background(AppColor.success, in: Circle())
                .accessibilityHidden(true)
            Text(title).font(AppFont.screenTitle).foregroundStyle(AppColor.textPrimary)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(AppColor.textSecondary)
                .multilineTextAlignment(.center)
            Spacer()
            AppButton(title: "Concluir", icon: "checkmark.circle.fill", action: onDone)
        }
        .padding(Spacing.xl)
    }
}
