import SwiftUI

// MARK: - Botões

enum AppButtonKind {
    case primary, secondary, destructive, light
}

struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.85 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// Botão padrão: 52 pt de altura (boa área de toque com luvas ou à noite).
struct AppButton: View {
    let title: String
    var icon: String?
    var kind: AppButtonKind = .primary
    var isLoading = false
    var isEnabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.sm) {
                if isLoading {
                    ProgressView().tint(foreground)
                } else if let icon {
                    Image(systemName: icon)
                }
                Text(title).fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity, minHeight: 52)
            .foregroundStyle(foreground)
            .background(background, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
            .overlay {
                if kind == .secondary {
                    RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                        .stroke(AppColor.blue, lineWidth: 1.5)
                }
            }
            .opacity(isEnabled ? 1 : 0.45)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressableButtonStyle())
        .disabled(!isEnabled || isLoading)
    }

    private var foreground: Color {
        switch kind {
        case .primary, .destructive: .white
        case .secondary: AppColor.blue
        case .light: AppColor.navy
        }
    }

    private var background: Color {
        switch kind {
        case .primary: AppColor.blue
        case .destructive: AppColor.alert
        case .secondary: AppColor.surface
        case .light: .white
        }
    }
}

// MARK: - Campos

struct AppTextField: View {
    let title: String
    @Binding var text: String
    var icon: String?
    var placeholder = ""
    var isSecure = false
    var keyboard: UIKeyboardType = .default
    var contentType: UITextContentType?
    var capitalization: TextInputAutocapitalization = .never
    var errorMessage: String?

    @State private var isRevealed = false

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppColor.textSecondary)
            HStack(spacing: Spacing.sm) {
                if let icon {
                    Image(systemName: icon)
                        .foregroundStyle(AppColor.textSecondary)
                        .frame(width: 20)
                }
                Group {
                    if isSecure && !isRevealed {
                        SecureField(placeholder, text: $text)
                    } else {
                        TextField(placeholder, text: $text)
                    }
                }
                .textContentType(contentType)
                .keyboardType(keyboard)
                .textInputAutocapitalization(capitalization)
                .autocorrectionDisabled()
                .foregroundStyle(AppColor.textPrimary)
                .accessibilityLabel(title)

                if isSecure {
                    Button { isRevealed.toggle() } label: {
                        Image(systemName: isRevealed ? "eye.slash" : "eye")
                            .foregroundStyle(AppColor.textSecondary)
                    }
                    .accessibilityLabel(isRevealed ? "Ocultar senha" : "Mostrar senha")
                }
            }
            .padding(.horizontal, Spacing.md)
            .frame(minHeight: 50)
            .background(AppColor.surface, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                    .stroke(errorMessage == nil ? AppColor.separator : AppColor.alert, lineWidth: 1)
            )
            if let errorMessage {
                Text(errorMessage).font(.caption).foregroundStyle(AppColor.alert)
            }
        }
    }
}

/// Campo de texto de várias linhas.
struct AppTextArea: View {
    let title: String
    @Binding var text: String
    var placeholder = ""
    var errorMessage: String?

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(title)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(AppColor.textSecondary)
            TextField(placeholder, text: $text, axis: .vertical)
                .lineLimit(3...8)
                .padding(Spacing.md)
                .background(AppColor.surface, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: Radius.md, style: .continuous)
                        .stroke(errorMessage == nil ? AppColor.separator : AppColor.alert, lineWidth: 1)
                )
                .accessibilityLabel(title)
            if let errorMessage {
                Text(errorMessage).font(.caption).foregroundStyle(AppColor.alert)
            }
        }
    }
}

// MARK: - Indicadores

struct StatusBadge: View {
    let text: String
    var tone: BadgeTone = .info
    var icon: String?

    var body: some View {
        HStack(spacing: 4) {
            if let icon { Image(systemName: icon) }
            Text(text)
        }
        .font(.caption.weight(.semibold))
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
        .foregroundStyle(tone.foreground)
        .background(tone.background, in: Capsule())
    }
}

struct SelectableChip: View {
    let title: String
    var icon: String?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let icon { Image(systemName: icon) }
                Text(title)
            }
            .font(.subheadline.weight(.medium))
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .foregroundStyle(isSelected ? .white : AppColor.navy)
            .background(isSelected ? AppColor.blue : AppColor.lightBlue, in: Capsule())
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

struct StatTile: View {
    let value: String
    let label: String
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Image(systemName: icon)
                .font(.subheadline)
                .foregroundStyle(AppColor.blue)
                .frame(width: 30, height: 30)
                .background(AppColor.lightBlue, in: Circle())
            Text(value)
                .font(AppFont.statNumber)
                .foregroundStyle(AppColor.navy)
            Text(label)
                .font(.caption)
                .foregroundStyle(AppColor.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .cardStyle(padding: Spacing.md)
        .accessibilityElement(children: .combine)
    }
}

struct AvatarView: View {
    let initials: String
    var size: CGFloat = 44
    var light = false

    var body: some View {
        Text(initials)
            .font(.system(size: size * 0.38, weight: .bold, design: .rounded))
            .foregroundStyle(light ? AppColor.navy : AppColor.blue)
            .frame(width: size, height: size)
            .background(light ? Color.white : AppColor.lightBlue, in: Circle())
            .accessibilityHidden(true)
    }
}

/// Logo do app. Coloque a arte oficial em Assets como "Logo"; sem ela, mostra o emblema provisório.
struct AppLogo: View {
    var size: CGFloat = 96

    var body: some View {
        Group {
            if let image = UIImage(named: "Logo") {
                Image(uiImage: image).resizable().scaledToFit()
            } else {
                ZStack {
                    Circle().fill(.white)
                    Circle().stroke(AppColor.lightBlue, lineWidth: size * 0.06).padding(size * 0.06)
                    Image(systemName: "cross.case.fill")
                        .font(.system(size: size * 0.4, weight: .semibold))
                        .foregroundStyle(AppColor.navy)
                }
            }
        }
        .frame(width: size, height: size)
        .shadow(color: .black.opacity(0.2), radius: 12, y: 6)
        .accessibilityLabel("APH Chefe Escoteiro")
    }
}

// MARK: - Blocos de conteúdo

struct SectionHeader: View {
    let title: String
    var actionTitle: String?
    var action: (() -> Void)?

    var body: some View {
        HStack {
            Text(title)
                .font(AppFont.sectionTitle)
                .foregroundStyle(AppColor.textPrimary)
            Spacer()
            if let actionTitle, let action {
                Button(actionTitle, action: action)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(AppColor.blue)
            }
        }
        .accessibilityAddTraits(.isHeader)
    }
}

struct InfoRow: View {
    let icon: String
    let label: String
    let value: String

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            Image(systemName: icon)
                .foregroundStyle(AppColor.blue)
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 2) {
                Text(label).font(.caption).foregroundStyle(AppColor.textSecondary)
                Text(value).font(.subheadline).foregroundStyle(AppColor.textPrimary)
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }
}

struct AlertBanner: View {
    let title: String
    var message: String?
    var icon = "exclamationmark.triangle.fill"
    var tone: BadgeTone = .alert

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.md) {
            Image(systemName: icon).font(.title3)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.weight(.bold))
                if let message { Text(message).font(.subheadline) }
            }
            Spacer(minLength: 0)
        }
        .foregroundStyle(tone.foreground)
        .padding(Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tone.background, in: RoundedRectangle(cornerRadius: Radius.md, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// Lista de itens em "pílulas" que quebram linha.
struct TagList: View {
    let items: [String]
    var tone: BadgeTone = .info
    var emptyText = "Nenhuma informada"

    var body: some View {
        if items.isEmpty {
            Text(emptyText).font(.subheadline).foregroundStyle(AppColor.textSecondary)
        } else {
            FlowLayout(spacing: Spacing.sm) {
                ForEach(items, id: \.self) { StatusBadge(text: $0, tone: tone) }
            }
        }
    }
}

// MARK: - Estados de tela

struct LoadingStateView: View {
    var message = "Carregando…"

    var body: some View {
        VStack(spacing: Spacing.md) {
            ProgressView().controlSize(.large).tint(AppColor.blue)
            Text(message).font(.subheadline).foregroundStyle(AppColor.textSecondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, Spacing.xxl)
    }
}

struct MessageStateView: View {
    let icon: String
    let title: String
    let message: String
    var tone: BadgeTone = .neutral
    var actionTitle: String?
    var action: (() -> Void)?

    init(icon: String, title: String, message: String, tone: BadgeTone = .neutral,
         actionTitle: String? = nil, action: (() -> Void)? = nil) {
        self.icon = icon
        self.title = title
        self.message = message
        self.tone = tone
        self.actionTitle = actionTitle
        self.action = action
    }

    /// Estado de erro padrão, com "Tentar novamente" quando faz sentido.
    init(error: ErrorDisplay, retry: (() -> Void)? = nil) {
        self.init(icon: error.icon, title: error.title, message: error.message, tone: .alert,
                  actionTitle: error.canRetry && retry != nil ? "Tentar novamente" : nil,
                  action: error.canRetry ? retry : nil)
    }

    var body: some View {
        VStack(spacing: Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 40, weight: .semibold))
                .foregroundStyle(tone == .neutral ? AppColor.blue : tone.foreground)
                .frame(width: 84, height: 84)
                .background(tone == .neutral ? AppColor.lightBlue : tone.background, in: Circle())
            Text(title)
                .font(.headline)
                .foregroundStyle(AppColor.textPrimary)
                .multilineTextAlignment(.center)
            Text(message)
                .font(.subheadline)
                .foregroundStyle(AppColor.textSecondary)
                .multilineTextAlignment(.center)
            if let actionTitle, let action {
                AppButton(title: actionTitle, icon: "arrow.clockwise", kind: .secondary, action: action)
                    .frame(maxWidth: 260)
                    .padding(.top, Spacing.sm)
            }
        }
        .padding(Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Toast

struct ToastMessage: Equatable, Identifiable {
    let id = UUID()
    let text: String
    var isError = false
}

struct ToastModifier: ViewModifier {
    @Binding var toast: ToastMessage?

    func body(content: Content) -> some View {
        content
            .overlay(alignment: .top) {
                if let toast {
                    HStack(spacing: Spacing.sm) {
                        Image(systemName: toast.isError ? "exclamationmark.circle.fill" : "checkmark.circle.fill")
                        Text(toast.text)
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, Spacing.lg)
                    .padding(.vertical, Spacing.md)
                    .background(toast.isError ? AppColor.alert : AppColor.success, in: Capsule())
                    .shadow(radius: 8, y: 4)
                    .padding(.top, Spacing.sm)
                    .padding(.horizontal, Spacing.lg)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .task(id: toast.id) {
                        try? await Task.sleep(for: .seconds(2.5))
                        withAnimation { self.toast = nil }
                    }
                }
            }
            .animation(.spring(duration: 0.35), value: toast)
    }
}

extension View {
    func toast(_ toast: Binding<ToastMessage?>) -> some View {
        modifier(ToastModifier(toast: toast))
    }
}

// MARK: - Layout em fluxo

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var usedWidth: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            usedWidth = max(usedWidth, x - spacing)
        }
        return CGSize(width: proposal.width ?? usedWidth, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX, x > bounds.minX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}
