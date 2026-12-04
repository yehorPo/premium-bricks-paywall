import Foundation

/// Builds the paywall's view model with its dependencies. The coordinator gets this from DI, so it never
/// touches the container itself (no service locator).
protocol PaywallModuleBuilding {
    func makeViewModel() -> PaywallViewModel
}

struct PaywallModuleBuilder: PaywallModuleBuilding {
    let content: PaywallContent
    let purchaseService: any PurchaseService
    let analytics: any AnalyticsService
    let haptics: any HapticsService

    func makeViewModel() -> PaywallViewModel {
        PaywallViewModel(
            content: content,
            purchaseService: purchaseService,
            analytics: analytics,
            haptics: haptics
        )
    }
}

/// Makes a fresh paywall flow each time the app shows the paywall.
protocol PaywallCoordinatorMaking {
    func makeCoordinator() -> PaywallCoordinator
}

struct PaywallCoordinatorFactory: PaywallCoordinatorMaking {
    let moduleBuilder: any PaywallModuleBuilding
    let legalLinks: any LegalLinksProviding

    func makeCoordinator() -> PaywallCoordinator {
        PaywallCoordinator(moduleBuilder: moduleBuilder, legalLinks: legalLinks)
    }
}

struct PaywallAssembly: Assembly {
    func assemble(into container: DependencyContainer) {
        container.register((any PaywallModuleBuilding).self) { resolver in
            PaywallModuleBuilder(
                content: .premiumBricks,
                purchaseService: try resolver.resolve(),
                analytics: try resolver.resolve(),
                haptics: try resolver.resolve()
            )
        }

        container.register((any PaywallCoordinatorMaking).self) { resolver in
            PaywallCoordinatorFactory(
                moduleBuilder: try resolver.resolve(),
                legalLinks: try resolver.resolve()
            )
        }
    }
}
