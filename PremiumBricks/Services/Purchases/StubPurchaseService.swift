import Foundation
import OSLog

/// In-memory stand-in for the App Store. No StoreKit, as the task asks: each answer comes from
/// `PurchaseScenarioStore` after a simulated delay, and every call is logged to the console.
final class StubPurchaseService: PurchaseService {
    private let catalog: [SubscriptionProduct]
    private let scenarios: PurchaseScenarioStore
    private let sleeper: any TaskSleeping

    private(set) var activeEntitlement: Entitlement?

    init(catalog: [SubscriptionProduct], scenarios: PurchaseScenarioStore, sleeper: any TaskSleeping) {
        self.catalog = catalog
        self.scenarios = scenarios
        self.sleeper = sleeper
    }

    func loadProducts() async throws -> [SubscriptionProduct] {
        Log.purchases.info("loadProducts() → scenario \(self.scenarios.products.rawValue, privacy: .public)")
        try await sleeper.sleep(for: scenarios.latency.products)

        switch scenarios.products {
        case .success:
            return catalog
        case .failure:
            throw PurchaseError.network
        }
    }

    func purchase(_ product: SubscriptionProduct) async throws -> PurchaseOutcome {
        Log.purchases.info("purchase(\(product.id, privacy: .public)) → scenario \(self.scenarios.purchase.rawValue, privacy: .public)")
        try await sleeper.sleep(for: scenarios.latency.purchase)

        switch scenarios.purchase {
        case .success:
            let entitlement = Entitlement(productID: product.id, source: .purchase)
            activeEntitlement = entitlement
            return .success(entitlement)
        case .pending:
            return .pending
        case .cancelled:
            return .userCancelled
        case .failure:
            throw PurchaseError.network
        case .notAllowed:
            throw PurchaseError.paymentNotAllowed
        }
    }

    func restorePurchases() async throws -> RestoreOutcome {
        Log.purchases.info("restorePurchases() → scenario \(self.scenarios.restore.rawValue, privacy: .public)")
        try await sleeper.sleep(for: scenarios.latency.restore)

        switch scenarios.restore {
        case .success:
            // Simulates a subscription bought earlier, e.g. on another device.
            let productID = activeEntitlement?.productID ?? ProductCatalog.yearlyID
            let entitlement = Entitlement(productID: productID, source: .restore)
            activeEntitlement = entitlement
            return .restored(entitlement)
        case .nothingToRestore:
            return .nothingToRestore
        case .failure:
            throw PurchaseError.network
        }
    }
}
