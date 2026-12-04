import Foundation
@testable import PremiumBricks

/// Suspends callers until `open()`, so a test can look at state while an operation is in flight.
final class AsyncGate {
    private var waiters: [CheckedContinuation<Void, Never>] = []
    private var arrivalObservers: [CheckedContinuation<Void, Never>] = []
    private var isOpen = false
    private var arrivals = 0

    /// Called by the code under test. Returns at once if the gate is already open.
    func wait() async {
        guard !isOpen else { return }
        arrivals += 1
        arrivalObservers.forEach { $0.resume() }
        arrivalObservers.removeAll()
        await withCheckedContinuation { waiters.append($0) }
    }

    /// Called by the test. Returns once the code under test has reached `wait()`.
    func untilReached() async {
        guard arrivals == 0 else { return }
        await withCheckedContinuation { arrivalObservers.append($0) }
    }

    func open() {
        isOpen = true
        waiters.forEach { $0.resume() }
        waiters.removeAll()
    }
}

final class PurchaseServiceSpy: PurchaseService {
    var activeEntitlement: Entitlement?

    var productsResult: Result<[SubscriptionProduct], PurchaseError> = .success(ProductCatalog.products)
    var purchaseResult: Result<PurchaseOutcome, PurchaseError> = .success(.success(.fixture()))
    var restoreResult: Result<RestoreOutcome, PurchaseError> = .success(.restored(.fixture(source: .restore)))
    /// When set, every call suspends on it before answering.
    var gate: AsyncGate?

    private(set) var loadProductsCallCount = 0
    private(set) var purchasedProductIDs: [String] = []
    private(set) var restoreCallCount = 0

    func loadProducts() async throws -> [SubscriptionProduct] {
        loadProductsCallCount += 1
        await gate?.wait()
        try Task.checkCancellation()
        return try productsResult.get()
    }

    func purchase(_ product: SubscriptionProduct) async throws -> PurchaseOutcome {
        purchasedProductIDs.append(product.id)
        await gate?.wait()
        return try purchaseResult.get()
    }

    func restorePurchases() async throws -> RestoreOutcome {
        restoreCallCount += 1
        await gate?.wait()
        return try restoreResult.get()
    }
}

final class AnalyticsSpy: AnalyticsService {
    private(set) var events: [AnalyticsEvent] = []

    func track(_ event: AnalyticsEvent) {
        events.append(event)
    }
}

final class HapticsSpy: HapticsService {
    private(set) var played: [HapticFeedback] = []

    func play(_ feedback: HapticFeedback) {
        played.append(feedback)
    }
}

final class PaywallRouterSpy: PaywallRouting {
    private(set) var openedDocuments: [LegalDocument] = []
    private(set) var results: [PaywallResult] = []

    func openLegalDocument(_ document: LegalDocument) {
        openedDocuments.append(document)
    }

    func finishPaywall(with result: PaywallResult) {
        results.append(result)
    }
}

final class LegalLinksStub: LegalLinksProviding {
    func url(for document: LegalDocument) -> URL {
        URL(staticString: "https://example.com/legal").appending(path: document.rawValue)
    }
}

struct ImmediateSleeper: TaskSleeping {
    func sleep(for duration: Duration) async throws {}
}

struct PaywallModuleBuilderStub: PaywallModuleBuilding {
    let purchaseService: any PurchaseService

    func makeViewModel() -> PaywallViewModel {
        PaywallViewModel(
            content: .premiumBricks,
            purchaseService: purchaseService,
            analytics: AnalyticsSpy(),
            haptics: HapticsSpy()
        )
    }
}

struct PaywallCoordinatorFactoryStub: PaywallCoordinatorMaking {
    let purchaseService: any PurchaseService

    func makeCoordinator() -> PaywallCoordinator {
        PaywallCoordinator(
            moduleBuilder: PaywallModuleBuilderStub(purchaseService: purchaseService),
            legalLinks: LegalLinksStub()
        )
    }
}

// MARK: - Fixtures

extension Entitlement {
    static func fixture(productID: String = ProductCatalog.monthlyID, source: Source = .purchase) -> Entitlement {
        Entitlement(productID: productID, source: source)
    }
}

extension SubscriptionProduct {
    static func fixture(
        id: String,
        cents: Int,
        period: SubscriptionPeriod,
        freeTrial: SubscriptionPeriod? = nil
    ) -> SubscriptionProduct {
        SubscriptionProduct(
            id: id,
            displayName: id,
            price: Decimal(cents: cents),
            priceFormatStyle: .currency(code: "USD").locale(Locale(identifier: "en_US")),
            period: period,
            freeTrial: freeTrial
        )
    }
}
