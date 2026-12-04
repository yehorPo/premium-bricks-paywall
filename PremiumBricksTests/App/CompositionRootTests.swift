import Foundation
import Testing
@testable import PremiumBricks

struct CompositionRootTests {
    private let root = CompositionRoot(configuration: LaunchConfiguration(latency: .instant))

    /// Guards `Resolver.require`: if this passes, the app can't hit a wiring bug at launch.
    @Test func everyServiceResolves() throws {
        let container = root.container

        _ = try container.resolve(LaunchConfiguration.self)
        _ = try container.resolve((any TaskSleeping).self)
        _ = try container.resolve(PurchaseScenarioStore.self)
        _ = try container.resolve((any PurchaseService).self)
        _ = try container.resolve((any AnalyticsService).self)
        _ = try container.resolve((any HapticsService).self)
        _ = try container.resolve((any LegalLinksProviding).self)
        _ = try container.resolve((any PaywallModuleBuilding).self)
        _ = try container.resolve((any PaywallCoordinatorMaking).self)
        _ = try container.resolve(AppCoordinator.self)
    }

    @Test func servicesAreSharedSingletons() throws {
        let container = root.container

        #expect(try container.resolve((any PurchaseService).self) === container.resolve((any PurchaseService).self))
        #expect(try container.resolve(PurchaseScenarioStore.self) === container.resolve(PurchaseScenarioStore.self))
    }

    @Test func launchConfigurationSeedsTheScenarioStore() throws {
        let root = CompositionRoot(configuration: LaunchConfiguration(purchase: .cancelled, latency: .slow))
        let scenarios = try root.container.resolve(PurchaseScenarioStore.self)

        #expect(scenarios.purchase == .cancelled)
        #expect(scenarios.latency == .slow)
    }

    @Test func appLaunchesOnThePaywall() {
        let coordinator = root.makeAppCoordinator()

        guard case .paywall = coordinator.route else {
            Issue.record("Expected the paywall as the first screen, got \(coordinator.route.id)")
            return
        }
    }
}

struct LaunchConfigurationTests {
    @Test func readsScenariosFromDefaults() throws {
        let (defaults, suite) = try makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("failure", forKey: LaunchConfiguration.Key.products)
        defaults.set("pending", forKey: LaunchConfiguration.Key.purchase)
        defaults.set("nothingToRestore", forKey: LaunchConfiguration.Key.restore)
        defaults.set("instant", forKey: LaunchConfiguration.Key.latency)

        let configuration = LaunchConfiguration(defaults: defaults)

        #expect(configuration == LaunchConfiguration(products: .failure, purchase: .pending, restore: .nothingToRestore, latency: .instant))
    }

    @Test func fallsBackToDefaultsForMissingOrUnknownValues() throws {
        let (defaults, suite) = try makeDefaults()
        defer { defaults.removePersistentDomain(forName: suite) }
        defaults.set("definitely-not-a-scenario", forKey: LaunchConfiguration.Key.purchase)

        #expect(LaunchConfiguration(defaults: defaults) == LaunchConfiguration())
    }

    private func makeDefaults() throws -> (UserDefaults, String) {
        let suite = "LaunchConfigurationTests.\(UUID().uuidString)"
        return (try #require(UserDefaults(suiteName: suite)), suite)
    }
}
