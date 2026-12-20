import SwiftUI

// Identidade visual APH – Chefe Escoteiro: azul-marinho (principal), azul (ações),
// azul-claro (fundos e indicadores), branco, cinza-claro (separadores), vermelho (alertas).

enum AppColor {
    static let navy = Color(hex: 0x0B2350)
    static let navyLight = Color(hex: 0x173A73)
    static let blue = Color(hex: 0x1E66D0)
    static let lightBlue = Color(hex: 0xE3EEFC)
    static let background = Color(hex: 0xF3F6FA)
    static let surface = Color.white
    static let separator = Color(hex: 0xE1E6EE)
    static let textPrimary = Color(hex: 0x0F1B2D)
    static let textSecondary = Color(hex: 0x5A6A80)
    static let alert = Color(hex: 0xD32F2F)
    static let alertBackground = Color(hex: 0xFDECEC)
    static let success = Color(hex: 0x1C8A57)
    static let successBackground = Color(hex: 0xE5F5EC)
    static let warning = Color(hex: 0xA86400)
    static let warningBackground = Color(hex: 0xFFF3DE)

    static let loginGradient = LinearGradient(
        colors: [Color(hex: 0x081A3D), Color(hex: 0x0B2350), Color(hex: 0x1E66D0)],
        startPoint: .top, endPoint: .bottom
    )

    static let headerGradient = LinearGradient(
        colors: [Color(hex: 0x0B2350), Color(hex: 0x173A73)],
        startPoint: .topLeading, endPoint: .bottomTrailing
    )
}

extension Color {
    init(hex: UInt32, opacity: Double = 1) {
        self.init(.sRGB,
                  red: Double((hex >> 16) & 0xFF) / 255,
                  green: Double((hex >> 8) & 0xFF) / 255,
                  blue: Double(hex & 0xFF) / 255,
                  opacity: opacity)
    }
}

enum Spacing {
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
}

enum Radius {
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 18
}

enum AppFont {
    static let screenTitle = Font.system(.title2, design: .rounded).weight(.bold)
    static let sectionTitle = Font.system(.headline, design: .rounded)
    static let statNumber = Font.system(size: 28, weight: .bold, design: .rounded)
}

enum BadgeTone: Hashable {
    case info, success, warning, alert, neutral

    var foreground: Color {
        switch self {
        case .info: AppColor.blue
        case .success: AppColor.success
        case .warning: AppColor.warning
        case .alert: AppColor.alert
        case .neutral: AppColor.textSecondary
        }
    }

    var background: Color {
        switch self {
        case .info: AppColor.lightBlue
        case .success: AppColor.successBackground
        case .warning: AppColor.warningBackground
        case .alert: AppColor.alertBackground
        case .neutral: AppColor.separator.opacity(0.6)
        }
    }
}

extension View {
    /// Cabeçalho azul-marinho padrão das telas internas.
    func aphNavigationBar(_ title: String, displayMode: NavigationBarItem.TitleDisplayMode = .inline) -> some View {
        navigationTitle(title)
            .navigationBarTitleDisplayMode(displayMode)
            .toolbarBackground(AppColor.navy, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
    }

    /// Acabamento das abas: o conteúdo some suavemente antes da tab bar flutuante
    /// (em vez de passar por trás dela) e ganha um respiro no fim da rolagem.
    func tabBarEdgeFade() -> some View {
        self
            .contentMargins(.bottom, Spacing.xl, for: .scrollContent)
            .overlay(alignment: .bottom) {
                LinearGradient(
                    stops: [
                        .init(color: AppColor.background.opacity(0), location: 0),
                        .init(color: AppColor.background, location: 0.3),
                    ],
                    startPoint: .top, endPoint: .bottom
                )
                .frame(height: Spacing.xl)
                .ignoresSafeArea(edges: .bottom)
                .allowsHitTesting(false)
            }
    }

    func screenBackground() -> some View {
        background(AppColor.background.ignoresSafeArea())
    }

    func cardStyle(padding: CGFloat = Spacing.lg) -> some View {
        modifier(CardModifier(padding: padding))
    }
}

struct CardModifier: ViewModifier {
    var padding: CGFloat

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(AppColor.surface, in: RoundedRectangle(cornerRadius: Radius.lg, style: .continuous))
            .shadow(color: AppColor.navy.opacity(0.06), radius: 10, y: 3)
    }
}
