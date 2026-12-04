import Foundation

/// Registers the app's third-party-facing services. Every one is a stub behind a protocol, so a real
/// implementation (StoreKit, an analytics SDK) replaces a single line here and nothing else changes.
struct ServicesAssembly: Assembly {
    let configuration: LaunchConfiguration

    func assemble(into container: DependencyContainer) {
        container.register(LaunchConfiguration.self, scope: .container) { _ in configuration }

        container.register((any TaskSleeping).self, scope: .container) { _ in TaskSleeper() }

        container.register(PurchaseScenarioStore.self, scope: .container) { resolver in
            PurchaseScenarioStore(configuration: try resolver.resolve())
        }

        container.register((any PurchaseService).self, scope: .container) { resolver in
            StubPurchaseService(
                catalog: ProductCatalog.products,
                scenarios: try resolver.resolve(),
                sleeper: try resolver.resolve()
            )
        }

        container.register((any AnalyticsService).self, scope: .container) { _ in
            ConsoleAnalyticsService()
        }

        container.register((any HapticsService).self, scope: .container) { _ in
            SystemHapticsService()
        }

        container.register((any LegalLinksProviding).self, scope: .container) { _ in
            StaticLegalLinks(
                // Apple's standard licence agreement: the usual Terms of Use for auto-renewable subscriptions.
                termsOfUse: URL(staticString: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/"),
                // Placeholder. A privacy policy is product-specific, so the real one goes here.
                privacyPolicy: URL(staticString: "https://example.com/")
            )
        }
    }
}
