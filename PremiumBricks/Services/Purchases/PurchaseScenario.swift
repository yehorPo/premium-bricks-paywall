import Combine
import Foundation

/// How the stub store answers `loadProducts()`.
nonisolated enum ProductsScenario: String, CaseIterable, Identifiable {
    case success
    case failure

    var id: String { rawValue }
}

/// How the stub store answers `purchase(_:)`.
nonisolated enum PurchaseScenario: String, CaseIterable, Identifiable {
    case success
    case pending
    case cancelled
    case failure
    case notAllowed

    var id: String { rawValue }
}

/// How the stub store answers `restorePurchases()`.
nonisolated enum RestoreScenario: String, CaseIterable, Identifiable {
    case success
    case nothingToRestore
    case failure

    var id: String { rawValue }
}

/// Simulated network latency of the stub store.
nonisolated enum StubLatency: String, CaseIterable, Identifiable {
    /// No delay. Used by UI tests.
    case instant
    /// Close to a real App Store round trip. The default.
    case realistic
    /// Long enough to inspect loading states comfortably.
    case slow

    var id: String { rawValue }

    var products: Duration {
        switch self {
        case .instant: .zero
        case .realistic: .milliseconds(1200)
        case .slow: .seconds(4)
        }
    }

    var purchase: Duration {
        switch self {
        case .instant: .zero
        case .realistic: .milliseconds(1600)
        case .slow: .seconds(5)
        }
    }

    var restore: Duration {
        switch self {
        case .instant: .zero
        case .realistic: .milliseconds(1400)
        case .slow: .seconds(4)
        }
    }
}

/// Switchboard for the stub store's answers, shared by `StubPurchaseService` and the debug menu.
/// It starts from the launch configuration and lives in memory only.
final class PurchaseScenarioStore: ObservableObject {
    @Published var products: ProductsScenario
    @Published var purchase: PurchaseScenario
    @Published var restore: RestoreScenario
    @Published var latency: StubLatency

    init(configuration: LaunchConfiguration) {
        products = configuration.products
        purchase = configuration.purchase
        restore = configuration.restore
        latency = configuration.latency
    }
}
