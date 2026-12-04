import Combine
import Foundation
import OSLog

/// What the user can access after the paywall.
nonisolated enum Membership: Equatable {
    case free
    case premium(Entitlement)
}

/// Root of the navigation tree. Launches straight into the paywall, as the task requires, and decides
/// where the user lands once the paywall flow finishes.
final class AppCoordinator: ObservableObject {
    enum Route {
        case paywall(PaywallCoordinator)
        case home(Membership)

        /// Stable identity for transitions: a new paywall flow counts as a new screen.
        var id: String {
            switch self {
            case let .paywall(coordinator): "paywall-\(ObjectIdentifier(coordinator).hashValue)"
            case .home: "home"
            }
        }
    }

    @Published private(set) var route: Route
    @Published var isDebugMenuPresented = false

    /// Exposed for the debug menu.
    let scenarios: PurchaseScenarioStore

    private let paywallFactory: any PaywallCoordinatorMaking
    private let purchaseService: any PurchaseService

    init(
        paywallFactory: any PaywallCoordinatorMaking,
        purchaseService: any PurchaseService,
        scenarios: PurchaseScenarioStore
    ) {
        self.paywallFactory = paywallFactory
        self.purchaseService = purchaseService
        self.scenarios = scenarios

        // Build the paywall before the first frame, so launch lands directly on it.
        let paywall = paywallFactory.makeCoordinator()
        route = .paywall(paywall)
        observe(paywall)
    }

    func showPaywall() {
        Log.navigation.info("Showing paywall")
        let paywall = paywallFactory.makeCoordinator()
        observe(paywall)
        route = .paywall(paywall)
    }

    // MARK: - Private

    private func observe(_ paywall: PaywallCoordinator) {
        paywall.onFinish = { [weak self] result in
            self?.paywallDidFinish(with: result)
        }
    }

    private func paywallDidFinish(with result: PaywallResult) {
        switch result {
        case let .purchased(entitlement), let .restored(entitlement):
            route = .home(.premium(entitlement))
        case .dismissed:
            route = .home(purchaseService.activeEntitlement.map(Membership.premium) ?? .free)
        }
    }
}

/// Registers the navigation layer.
struct AppAssembly: Assembly {
    func assemble(into container: DependencyContainer) {
        container.register(AppCoordinator.self, scope: .container) { resolver in
            AppCoordinator(
                paywallFactory: try resolver.resolve(),
                purchaseService: try resolver.resolve(),
                scenarios: try resolver.resolve()
            )
        }
    }
}
