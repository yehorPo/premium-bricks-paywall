import Testing
@testable import PremiumBricks

struct StubPurchaseServiceTests {
    private let scenarios = PurchaseScenarioStore(configuration: LaunchConfiguration(latency: .instant))
    private let sut: StubPurchaseService

    init() {
        sut = StubPurchaseService(catalog: ProductCatalog.products, scenarios: scenarios, sleeper: ImmediateSleeper())
    }

    @Test func servesTheCatalog() async throws {
        #expect(try await sut.loadProducts() == ProductCatalog.products)
    }

    @Test func productsFailureThrowsNetworkError() async {
        scenarios.products = .failure

        await #expect(throws: PurchaseError.network) {
            _ = try await sut.loadProducts()
        }
    }

    @Test func successfulPurchaseGrantsEntitlement() async throws {
        let product = try #require(ProductCatalog.products.first)

        let outcome = try await sut.purchase(product)

        let expected = Entitlement(productID: product.id, source: .purchase)
        #expect(outcome == .success(expected))
        #expect(sut.activeEntitlement == expected)
    }

    @Test(arguments: [
        (PurchaseScenario.pending, PurchaseOutcome.pending),
        (PurchaseScenario.cancelled, PurchaseOutcome.userCancelled)
    ])
    func nonFinalOutcomesGrantNothing(scenario: PurchaseScenario, expected: PurchaseOutcome) async throws {
        scenarios.purchase = scenario

        let outcome = try await sut.purchase(try #require(ProductCatalog.products.first))

        #expect(outcome == expected)
        #expect(sut.activeEntitlement == nil)
    }

    @Test(arguments: [
        (PurchaseScenario.failure, PurchaseError.network),
        (PurchaseScenario.notAllowed, PurchaseError.paymentNotAllowed)
    ])
    func failuresThrow(scenario: PurchaseScenario, expected: PurchaseError) async throws {
        scenarios.purchase = scenario
        let product = try #require(ProductCatalog.products.first)

        await #expect(throws: expected) {
            _ = try await sut.purchase(product)
        }
    }

    @Test func restoreReturnsTheSessionEntitlement() async throws {
        let monthly = try #require(ProductCatalog.products.first { $0.id == ProductCatalog.monthlyID })
        _ = try await sut.purchase(monthly)

        #expect(try await sut.restorePurchases() == .restored(Entitlement(productID: monthly.id, source: .restore)))
    }

    @Test func restoreWithoutSessionPurchaseSimulatesEarlierYearlyPlan() async throws {
        #expect(try await sut.restorePurchases() == .restored(Entitlement(productID: ProductCatalog.yearlyID, source: .restore)))
    }

    @Test func restoreCanFindNothingOrFail() async throws {
        scenarios.restore = .nothingToRestore
        #expect(try await sut.restorePurchases() == .nothingToRestore)

        scenarios.restore = .failure
        await #expect(throws: PurchaseError.network) {
            _ = try await sut.restorePurchases()
        }
    }
}

struct PurchaseErrorTests {
    @Test func foreignErrorsNormaliseToUnknown() {
        struct SomethingElse: Error {}

        #expect(PurchaseError(SomethingElse()) == .unknown)
        #expect(PurchaseError(PurchaseError.paymentNotAllowed) == .paymentNotAllowed)
    }

    @Test func onlyTransientErrorsAreRetryable() {
        #expect(PurchaseError.network.isRetryable)
        #expect(PurchaseError.unknown.isRetryable)
        #expect(!PurchaseError.paymentNotAllowed.isRetryable)
        #expect(!PurchaseError.productUnavailable.isRetryable)
    }
}
