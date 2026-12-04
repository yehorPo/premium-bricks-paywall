import Combine
import Foundation
import OSLog

/// Paywall presentation logic: loads plans, keeps the selection, runs purchase and restore, and turns
/// their outcomes into state, haptics and analytics. Navigation goes through `PaywallRouting`.
///
/// Intents are `async`, so tests can await an operation and inspect the state before and after it.
/// Free of UIKit and SwiftUI: no view or design-system types in here.
final class PaywallViewModel: ObservableObject {
    @Published private(set) var state = PaywallViewState()

    let content: PaywallContent
    weak var router: (any PaywallRouting)?

    private let purchaseService: any PurchaseService
    private let analytics: any AnalyticsService
    private let haptics: any HapticsService
    private let planFactory: PaywallPlanFactory

    private var hasStarted = false
    private var isFetchingPlans = false

    init(
        content: PaywallContent,
        purchaseService: any PurchaseService,
        analytics: any AnalyticsService,
        haptics: any HapticsService,
        planFactory: PaywallPlanFactory = PaywallPlanFactory()
    ) {
        self.content = content
        self.purchaseService = purchaseService
        self.analytics = analytics
        self.haptics = haptics
        self.planFactory = planFactory
    }

    // MARK: - Lifecycle

    /// Call whenever the screen appears. Tracks the view once, then loads plans unless they are already loaded,
    /// failed (retrying is the user's call) or in flight. A load cancelled because the screen went away is
    /// picked up again on the next appearance.
    func start() async {
        if !hasStarted {
            hasStarted = true
            analytics.track(.paywallViewed)
        }
        guard state.plans == .loading else { return }
        await loadPlans()
    }

    func retryLoadingPlans() async {
        await loadPlans()
    }

    // MARK: - Selection & purchase

    func selectPlan(id: PaywallPlan.ID) {
        guard !state.isBusy, state.selectedPlanID != id, state.availablePlans.contains(where: { $0.id == id }) else { return }
        state.selectedPlanID = id
        haptics.play(.selection)
        analytics.track(.planSelected(productID: id))
    }

    func purchase() async {
        guard state.canPurchase, let plan = state.selectedPlan else { return }

        state.activity = .purchasing
        analytics.track(.purchaseStarted(productID: plan.id))

        let overlay: PaywallOverlay
        do {
            switch try await purchaseService.purchase(plan.product) {
            case let .success(entitlement):
                overlay = .purchaseSucceeded(planTitle: plan.title, entitlement: entitlement)
                haptics.play(.success)
                analytics.track(.purchaseSucceeded(productID: plan.id))
            case .pending:
                overlay = .purchasePending
                haptics.play(.warning)
                analytics.track(.purchasePending(productID: plan.id))
            case .userCancelled:
                overlay = .purchaseCancelled
                analytics.track(.purchaseCancelled(productID: plan.id))
            }
        } catch {
            let reason = PurchaseError(error)
            overlay = .purchaseFailed(reason)
            haptics.play(.error)
            analytics.track(.purchaseFailed(productID: plan.id, reason: reason.rawValue))
        }

        state.activity = .idle
        state.overlay = overlay
    }

    func restorePurchases() async {
        guard !state.isBusy else { return }

        state.activity = .restoring
        state.overlay = .restoring
        analytics.track(.restoreStarted)

        let overlay: PaywallOverlay
        do {
            switch try await purchaseService.restorePurchases() {
            case let .restored(entitlement):
                overlay = .restoreSucceeded(entitlement)
                haptics.play(.success)
                analytics.track(.restoreSucceeded(productID: entitlement.productID))
            case .nothingToRestore:
                overlay = .nothingToRestore
                haptics.play(.warning)
                analytics.track(.restoreNothingFound)
            }
        } catch {
            let reason = PurchaseError(error)
            overlay = .restoreFailed(reason)
            haptics.play(.error)
            analytics.track(.restoreFailed(reason: reason.rawValue))
        }

        state.activity = .idle
        state.overlay = overlay
    }

    // MARK: - Overlays

    func handleOverlayAction(_ action: PaywallOverlayAction) async {
        let overlay = state.overlay
        state.overlay = nil

        switch action {
        case .dismiss:
            break
        case .finish:
            finish(after: overlay)
        case .retryPurchase:
            await purchase()
        case .retryRestore:
            await restorePurchases()
        }
    }

    /// Called when a self-dismissing toast times out or is tapped.
    func dismissToast() {
        guard state.overlay == .purchaseCancelled else { return }
        state.overlay = nil
    }

    // MARK: - Navigation

    func openLegalDocument(_ document: LegalDocument) {
        guard !state.isBusy else { return }
        analytics.track(.legalDocumentOpened(document: document.rawValue))
        router?.openLegalDocument(document)
    }

    func close() {
        guard !state.isBusy else { return }
        analytics.track(.paywallClosed)
        router?.finishPaywall(with: .dismissed)
    }

    // MARK: - Private

    private func loadPlans() async {
        guard !isFetchingPlans else { return }
        isFetchingPlans = true
        defer { isFetchingPlans = false }

        state.plans = .loading
        do {
            let products = try await purchaseService.loadProducts()
            let plans = planFactory.makePlans(from: products)
            guard !plans.isEmpty else {
                state.plans = .failed
                analytics.track(.plansFailed(reason: PurchaseError.productUnavailable.rawValue))
                return
            }
            state.plans = .loaded(plans)
            if state.selectedPlan == nil {
                state.selectedPlanID = planFactory.defaultSelection(in: plans)?.id
            }
            analytics.track(.plansLoaded(count: plans.count))
        } catch is CancellationError {
            // The screen went away mid-request. Plans stay `.loading`, so the next `start()` resumes.
        } catch {
            state.plans = .failed
            analytics.track(.plansFailed(reason: PurchaseError(error).rawValue))
        }
    }

    private func finish(after overlay: PaywallOverlay?) {
        switch overlay {
        case let .purchaseSucceeded(_, entitlement):
            router?.finishPaywall(with: .purchased(entitlement))
        case let .restoreSucceeded(entitlement):
            router?.finishPaywall(with: .restored(entitlement))
        default:
            Log.navigation.error("Ignored .finish: no successful purchase or restore on screen")
        }
    }
}
