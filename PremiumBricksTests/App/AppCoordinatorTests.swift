import Testing
@testable import PremiumBricks

struct AppCoordinatorTests {
    private let purchaseService = PurchaseServiceSpy()
    private let sut: AppCoordinator

    init() {
        sut = AppCoordinator(
            paywallFactory: PaywallCoordinatorFactoryStub(purchaseService: purchaseService),
            purchaseService: purchaseService,
            scenarios: PurchaseScenarioStore(configuration: LaunchConfiguration())
        )
    }

    @Test func startsOnThePaywall() throws {
        _ = try currentPaywall()
    }

    @Test func purchaseLandsOnPremiumHome() throws {
        let entitlement = Entitlement.fixture()

        try currentPaywall().finishPaywall(with: .purchased(entitlement))

        #expect(membership == .premium(entitlement))
    }

    @Test func restoreLandsOnPremiumHome() throws {
        let entitlement = Entitlement.fixture(source: .restore)

        try currentPaywall().finishPaywall(with: .restored(entitlement))

        #expect(membership == .premium(entitlement))
    }

    @Test func closingWithoutSubscriptionLandsOnFreeHome() throws {
        try currentPaywall().finishPaywall(with: .dismissed)

        #expect(membership == .free)
    }

    @Test func closingKeepsAnEntitlementBoughtEarlier() throws {
        purchaseService.activeEntitlement = .fixture()

        try currentPaywall().finishPaywall(with: .dismissed)

        #expect(membership == .premium(.fixture()))
    }

    @Test func showingPaywallAgainStartsAFreshFlow() throws {
        let first = try currentPaywall()
        first.finishPaywall(with: .dismissed)

        sut.showPaywall()

        #expect(try currentPaywall() !== first)
    }

    private var membership: Membership? {
        if case let .home(membership) = sut.route { membership } else { nil }
    }

    private func currentPaywall() throws -> PaywallCoordinator {
        guard case let .paywall(coordinator) = sut.route else {
            throw RouteError.notOnPaywall(sut.route.id)
        }
        return coordinator
    }

    private enum RouteError: Error {
        case notOnPaywall(String)
    }
}

struct PaywallCoordinatorTests {
    private let sut = PaywallCoordinator(
        moduleBuilder: PaywallModuleBuilderStub(purchaseService: PurchaseServiceSpy()),
        legalLinks: LegalLinksStub()
    )

    @Test func becomesTheViewModelsRouter() {
        #expect(sut.viewModel.router === sut)
    }

    @Test func legalDocumentOpensInSheet() {
        sut.openLegalDocument(.privacyPolicy)

        #expect(sut.sheet == .legalDocument(.privacyPolicy, LegalLinksStub().url(for: .privacyPolicy)))
    }

    @Test func finishingClosesSheetAndReportsResult() {
        var reported: [PaywallResult] = []
        sut.onFinish = { reported.append($0) }
        sut.openLegalDocument(.termsOfUse)

        sut.finishPaywall(with: .dismissed)

        #expect(sut.sheet == nil)
        #expect(reported == [.dismissed])
    }
}
