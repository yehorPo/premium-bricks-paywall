import Foundation

/// The app's view of a subscription store.
///
/// Shaped after StoreKit 2: load products, then purchase one. A purchase either succeeds, waits for approval
/// (Ask to Buy) or is cancelled by the user; real failures are thrown. Swapping the stub for a StoreKit-backed
/// implementation is a one-line change in `ServicesAssembly`.
protocol PurchaseService: AnyObject {
    /// The entitlement unlocked in this session, if any.
    var activeEntitlement: Entitlement? { get }

    func loadProducts() async throws -> [SubscriptionProduct]
    func purchase(_ product: SubscriptionProduct) async throws -> PurchaseOutcome
    func restorePurchases() async throws -> RestoreOutcome
}

/// A store product. Mirrors the subset of `StoreKit.Product` the paywall needs.
nonisolated struct SubscriptionProduct: Identifiable, Equatable {
    let id: String
    let displayName: String
    let price: Decimal
    /// Formats prices in the storefront's currency, like `Product.priceFormatStyle`.
    let priceFormatStyle: Decimal.FormatStyle.Currency
    let period: SubscriptionPeriod
    /// Free introductory period, if the product has one.
    let freeTrial: SubscriptionPeriod?

    var displayPrice: String {
        price.formatted(priceFormatStyle)
    }
}

/// A span of time such as "1 month" or "7 days". Mirrors `Product.SubscriptionPeriod`.
nonisolated struct SubscriptionPeriod: Equatable {
    nonisolated enum Unit: Equatable {
        case day
        case week
        case month
        case year
    }

    let value: Int
    let unit: Unit

    static let monthly = SubscriptionPeriod(value: 1, unit: .month)
    static let yearly = SubscriptionPeriod(value: 1, unit: .year)

    /// Length in whole months, or `nil` for periods shorter than a month.
    var months: Int? {
        switch unit {
        case .day, .week: nil
        case .month: value
        case .year: value * 12
        }
    }

    /// Approximate length in days, for describing trials ("7-day free trial").
    var approximateDays: Int {
        switch unit {
        case .day: value
        case .week: value * 7
        case .month: value * 30
        case .year: value * 365
        }
    }
}

/// Access unlocked by a purchase or a restore.
nonisolated struct Entitlement: Equatable {
    nonisolated enum Source: Equatable {
        case purchase
        case restore
    }

    let productID: String
    let source: Source
}

nonisolated enum PurchaseOutcome: Equatable {
    case success(Entitlement)
    /// Waiting for approval, e.g. Ask to Buy or Strong Customer Authentication.
    case pending
    case userCancelled
}

nonisolated enum RestoreOutcome: Equatable {
    case restored(Entitlement)
    case nothingToRestore
}

nonisolated enum PurchaseError: String, Error, Equatable {
    case network
    case paymentNotAllowed
    case productUnavailable
    case unknown

    /// Normalises any thrown error into a case the UI can explain.
    init(_ error: any Error) {
        self = (error as? PurchaseError) ?? .unknown
    }

    /// Whether repeating the same request can succeed. Restricted payments or a missing product won't fix
    /// themselves, so offering "Try Again" for them would be a dead end.
    var isRetryable: Bool {
        switch self {
        case .network, .unknown: true
        case .paymentNotAllowed, .productUnavailable: false
        }
    }
}
