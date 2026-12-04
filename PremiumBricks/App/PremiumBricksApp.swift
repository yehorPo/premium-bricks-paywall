import SwiftUI

@main
struct PremiumBricksApp: App {
    @StateObject private var coordinator: AppCoordinator

    init() {
        let compositionRoot = CompositionRoot(configuration: LaunchConfiguration(defaults: .standard))
        _coordinator = StateObject(wrappedValue: compositionRoot.makeAppCoordinator())
    }

    var body: some Scene {
        WindowGroup {
            AppCoordinatorView(coordinator: coordinator)
        }
    }
}

/// The only place that knows concrete types. It builds the dependency graph once at launch.
struct CompositionRoot {
    let container: DependencyContainer

    init(configuration: LaunchConfiguration) {
        container = DependencyContainer(assemblies: [
            ServicesAssembly(configuration: configuration),
            PaywallAssembly(),
            AppAssembly()
        ])
    }

    func makeAppCoordinator() -> AppCoordinator {
        container.require()
    }
}
