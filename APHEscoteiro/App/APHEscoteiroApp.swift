// xcode: set sdk=iOS

import SwiftUI

@main
struct APHEscoteiroApp: App {
    @State private var container = DependencyContainer(environment: .current)

    init() {
        AppAppearance.configure()
    }

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environment(container)
                .preferredColorScheme(.light)
        }
    }
}

/// Aparência global dos componentes UIKit usados pelo SwiftUI (tab bar).
enum AppAppearance {
    static func configure() {
        let tabBar = UITabBarAppearance()
        tabBar.configureWithOpaqueBackground()
        tabBar.backgroundColor = .white
        let unselected = UIColor(red: 0.55, green: 0.60, blue: 0.68, alpha: 1)
        tabBar.stackedLayoutAppearance.normal.iconColor = unselected
        tabBar.stackedLayoutAppearance.normal.titleTextAttributes = [.foregroundColor: unselected]
        UITabBar.appearance().standardAppearance = tabBar
        UITabBar.appearance().scrollEdgeAppearance = tabBar
    }
}
