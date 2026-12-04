import Testing
@testable import PremiumBricks

struct PaywallViewModelTests {
    private let service = PurchaseServiceSpy()
    private let analytics = AnalyticsSpy()
    private let haptics = HapticsSpy()
    private let router = PaywallRouterSpy()
    private let sut: PaywallViewModel

    init() {
        sut = PaywallViewModel(content: .premiumBricks, purchaseService: service, analytics: analytics, haptics: haptics)
        sut.router = router
    }

    // MARK: - Loading

    @Test func startsLoadingWithPurchaseDisabled() {
        #expect(sut.state.plans == .loading)
        #expect(sut.state.callToAction == "Continue")
        #expect(!sut.state.canPurchase)
    }

    @Test func showsPlaceholdersWhileFetching() async {
        let gate = AsyncGate()
        service.gate = gate

        let start = Task { await sut.start() }
        await gate.untilReached()

        #expect(sut.state.plans == .loading)
        #expect(!sut.state.canPurchase)

        gate.open()
        await start.value
    }

    @Test func loadsPlansAndPreselectsTheTrial() async {
        await sut.start()

        #expect(sut.state.availablePlans.map(\.id) == [ProductCatalog.yearlyID, ProductCatalog.monthlyID])
        #expect(sut.state.selectedPlanID == ProductCatalog.monthlyID)
        #expect(sut.state.callToAction == "Start Free Trial")
        #expect(sut.state.canPurchase)
        #expect(analytics.events == [.paywallViewed, .plansLoaded(count: 2)])
    }

    @Test func startIsIdempotent() async {
        await sut.start()
        await sut.start()

        #expect(service.loadProductsCallCount == 1)
    }

    @Test func loadCancelledByDisappearingResumesOnNextAppearance() async {
        let gate = AsyncGate()
        service.gate = gate

        let firstAppearance = Task { await sut.start() }
        await gate.untilReached()
        firstAppearance.cancel()
        gate.open()
        await firstAppearance.value
        #expect(sut.state.plans == .loading)

        await sut.start()

        #expect(sut.state.availablePlans.count == 2)
        #expect(service.loadProductsCallCount == 2)
        #expect(analytics.events.filter { $0 == .paywallViewed }.count == 1)
    }

    @Test func failedLoadIsNotRetriedOnReappearance() async {
        service.productsResult = .failure(.network)
        await sut.start()

        await sut.start()

        #expect(sut.state.plans == .failed)
        #expect(service.loadProductsCallCount == 1)
    }

    @Test func loadingFailureShowsErrorAndRetryRecovers() async {
        service.productsResult = .failure(.network)
        await sut.start()

        #expect(sut.state.plans == .failed)
        #expect(!sut.state.canPurchase)
        #expect(analytics.events.last == .plansFailed(reason: "network"))

        service.productsResult = .success(ProductCatalog.products)
        await sut.retryLoadingPlans()

        #expect(sut.state.availablePlans.count == 2)
        #expect(sut.state.canPurchase)
    }

    @Test func emptyCatalogCountsAsFailure() async {
        service.productsResult = .success([])

        await sut.start()

        #expect(sut.state.plans == .failed)
        #expect(analytics.events.last == .plansFailed(reason: "productUnavailable"))
    }

    // MARK: - Selection

    @Test func selectingPlanUpdatesButtonAndGivesFeedback() async {
        await sut.start()

        sut.selectPlan(id: ProductCatalog.yearlyID)

        #expect(sut.state.selectedPlanID == ProductCatalog.yearlyID)
        #expect(sut.state.callToAction == "Continue")
        #expect(haptics.played == [.selection])
        #expect(analytics.events.last == .planSelected(productID: ProductCatalog.yearlyID))
    }

    @Test func reselectingOrSelectingUnknownPlanIsIgnored() async {
        await sut.start()

        sut.selectPlan(id: ProductCatalog.monthlyID)
        sut.selectPlan(id: "com.example.unknown")

        #expect(sut.state.selectedPlanID == ProductCatalog.monthlyID)
        #expect(haptics.played.isEmpty)
    }

    // MARK: - Purchase

    @Test func purchaseInFlightLocksTheScreen() async {
        await sut.start()
        let gate = AsyncGate()
        service.gate = gate

        let purchase = Task { await sut.purchase() }
        await gate.untilReached()

        #expect(sut.state.activity == .purchasing)
        #expect(sut.state.isBusy)
        #expect(!sut.state.canPurchase)

        // Taps while busy are ignored.
        await sut.purchase()
        sut.selectPlan(id: ProductCatalog.yearlyID)
        sut.close()
        #expect(service.purchasedProductIDs == [ProductCatalog.monthlyID])
        #expect(sut.state.selectedPlanID == ProductCatalog.monthlyID)
        #expect(router.results.isEmpty)

        gate.open()
        await purchase.value
        #expect(sut.state.activity == .idle)
    }

    @Test func successfulPurchaseCelebratesThenLeavesThePaywall() async {
        let entitlement = Entitlement.fixture()
        service.purchaseResult = .success(.success(entitlement))
        await sut.start()

        await sut.purchase()

        #expect(sut.state.overlay == .purchaseSucceeded(planTitle: "Monthly", entitlement: entitlement))
        #expect(haptics.played == [.success])
        #expect(analytics.events.suffix(2) == [
            .purchaseStarted(productID: ProductCatalog.monthlyID),
            .purchaseSucceeded(productID: ProductCatalog.monthlyID)
        ])

        await sut.handleOverlayAction(.finish)

        #expect(sut.state.overlay == nil)
        #expect(router.results == [.purchased(entitlement)])
    }

    @Test func pendingPurchaseExplainsTheWait() async {
        service.purchaseResult = .success(.pending)
        await sut.start()

        await sut.purchase()

        #expect(sut.state.overlay == .purchasePending)
        #expect(haptics.played == [.warning])

        await sut.handleOverlayAction(.dismiss)
        #expect(sut.state.overlay == nil)
        #expect(router.results.isEmpty)
    }

    @Test func cancelledPurchaseShowsDismissibleToast() async {
        service.purchaseResult = .success(.userCancelled)
        await sut.start()

        await sut.purchase()

        #expect(sut.state.overlay == .purchaseCancelled)
        #expect(haptics.played.isEmpty)

        sut.dismissToast()
        #expect(sut.state.overlay == nil)
    }

    @Test func failedPurchaseCanBeRetried() async {
        service.purchaseResult = .failure(.network)
        await sut.start()

        await sut.purchase()

        #expect(sut.state.overlay == .purchaseFailed(.network))
        #expect(haptics.played == [.error])
        #expect(analytics.events.last == .purchaseFailed(productID: ProductCatalog.monthlyID, reason: "network"))

        service.purchaseResult = .success(.success(.fixture()))
        await sut.handleOverlayAction(.retryPurchase)

        #expect(sut.state.overlay == .purchaseSucceeded(planTitle: "Monthly", entitlement: .fixture()))
        #expect(service.purchasedProductIDs.count == 2)
    }

    @Test func purchasesTheSelectedPlan() async {
        await sut.start()
        sut.selectPlan(id: ProductCatalog.yearlyID)

        await sut.purchase()

        #expect(service.purchasedProductIDs == [ProductCatalog.yearlyID])
    }

    @Test func purchaseIsIgnoredWithoutPlans() async {
        service.productsResult = .failure(.network)
        await sut.start()

        await sut.purchase()

        #expect(service.purchasedProductIDs.isEmpty)
    }

    // MARK: - Restore

    @Test func restoreShowsProgressThenLeavesOnContinue() async {
        let entitlement = Entitlement.fixture(source: .restore)
        service.restoreResult = .success(.restored(entitlement))
        await sut.start()
        let gate = AsyncGate()
        service.gate = gate

        let restore = Task { await sut.restorePurchases() }
        await gate.untilReached()

        #expect(sut.state.overlay == .restoring)
        #expect(sut.state.activity == .restoring)

        gate.open()
        await restore.value

        #expect(sut.state.overlay == .restoreSucceeded(entitlement))
        #expect(haptics.played == [.success])

        await sut.handleOverlayAction(.finish)
        #expect(router.results == [.restored(entitlement)])
    }

    @Test func restoreWithNothingFound() async {
        service.restoreResult = .success(.nothingToRestore)
        await sut.start()

        await sut.restorePurchases()

        #expect(sut.state.overlay == .nothingToRestore)
        #expect(analytics.events.last == .restoreNothingFound)
    }

    @Test func failedRestoreCanBeRetried() async {
        service.restoreResult = .failure(.network)
        await sut.start()

        await sut.restorePurchases()
        #expect(sut.state.overlay == .restoreFailed(.network))

        service.restoreResult = .success(.nothingToRestore)
        await sut.handleOverlayAction(.retryRestore)

        #expect(sut.state.overlay == .nothingToRestore)
        #expect(service.restoreCallCount == 2)
    }

    // MARK: - Navigation

    @Test func closeLeavesThePaywall() async {
        await sut.start()

        sut.close()

        #expect(router.results == [.dismissed])
        #expect(analytics.events.last == .paywallClosed)
    }

    @Test func legalLinksAreRoutedToTheCoordinator() {
        sut.openLegalDocument(.termsOfUse)
        sut.openLegalDocument(.privacyPolicy)

        #expect(router.openedDocuments == [.termsOfUse, .privacyPolicy])
        #expect(analytics.events == [
            .legalDocumentOpened(document: "termsOfUse"),
            .legalDocumentOpened(document: "privacyPolicy")
        ])
    }

    @Test func finishWithoutSuccessIsIgnored() async {
        await sut.start()

        await sut.handleOverlayAction(.finish)

        #expect(router.results.isEmpty)
    }

    @Test func toastDismissalDoesNotClearOtherOverlays() async {
        service.purchaseResult = .success(.pending)
        await sut.start()
        await sut.purchase()

        sut.dismissToast()

        #expect(sut.state.overlay == .purchasePending)
    }
}
