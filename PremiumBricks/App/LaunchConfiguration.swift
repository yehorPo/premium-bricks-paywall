import Foundation
import OSLog

/// Launch-time switches for the stub store.
///
/// Values come from launch arguments through the `UserDefaults` argument domain, e.g.
/// `-PBPurchaseScenario cancelled -PBLatency instant`. Nothing is persisted. UI tests use these to reach
/// every state, and the shared scheme ships them as presets you can tick in *Edit Scheme → Arguments*.
nonisolated struct LaunchConfiguration: Equatable {
    nonisolated enum Key {
        static let products = "PBProductsScenario"
        static let purchase = "PBPurchaseScenario"
        static let restore = "PBRestoreScenario"
        static let latency = "PBLatency"
    }

    var products: ProductsScenario = .success
    var purchase: PurchaseScenario = .success
    var restore: RestoreScenario = .success
    var latency: StubLatency = .realistic

    init(
        products: ProductsScenario = .success,
        purchase: PurchaseScenario = .success,
        restore: RestoreScenario = .success,
        latency: StubLatency = .realistic
    ) {
        self.products = products
        self.purchase = purchase
        self.restore = restore
        self.latency = latency
    }

    init(defaults: UserDefaults) {
        products = Self.value(for: Key.products, in: defaults) ?? .success
        purchase = Self.value(for: Key.purchase, in: defaults) ?? .success
        restore = Self.value(for: Key.restore, in: defaults) ?? .success
        latency = Self.value(for: Key.latency, in: defaults) ?? .realistic
    }

    private static func value<Value: RawRepresentable<String>>(for key: String, in defaults: UserDefaults) -> Value? {
        guard let rawValue = defaults.string(forKey: key) else { return nil }
        guard let value = Value(rawValue: rawValue) else {
            Log.app.error("Ignoring unknown value '\(rawValue, privacy: .public)' for launch argument -\(key, privacy: .public)")
            return nil
        }
        return value
    }
}
