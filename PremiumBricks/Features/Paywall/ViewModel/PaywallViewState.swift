import Foundation

/// Everything the paywall renders, as one value. The view is a pure function of it.
nonisolated struct PaywallViewState: Equatable {
    nonisolated enum Plans: Equatable {
        case loading
        case loaded([PaywallPlan])
        case failed
    }

    nonisolated enum Activity: Equatable {
        case idle
        case purchasing
        case restoring
    }

    var plans: Plans = .loading
    var selectedPlanID: PaywallPlan.ID?
    var activity: Activity = .idle
    var overlay: PaywallOverlay?

    var availablePlans: [PaywallPlan] {
        if case let .loaded(plans) = plans { plans } else { [] }
    }

    var selectedPlan: PaywallPlan? {
        availablePlans.first { $0.id == selectedPlanID }
    }

    /// An operation is in flight. Plans, links and the close button are disabled.
    var isBusy: Bool {
        activity != .idle
    }

    var callToAction: String {
        selectedPlan?.callToAction ?? PaywallStrings.continue
    }

    /// The purchase button accepts taps: a plan is selected and nothing else is running.
    var canPurchase: Bool {
        selectedPlan != nil && !isBusy
    }
}

/// Feedback shown above the paywall. Domain-level: the view maps it to design-system overlays.
nonisolated enum PaywallOverlay: Equatable {
    case restoring
    case purchaseSucceeded(planTitle: String, entitlement: Entitlement)
    case purchasePending
    case purchaseCancelled
    case purchaseFailed(PurchaseError)
    case restoreSucceeded(Entitlement)
    case nothingToRestore
    case restoreFailed(PurchaseError)
}

/// Buttons inside overlays, reported back to the view model as values.
nonisolated enum PaywallOverlayAction: Hashable {
    /// Leave the paywall after a successful purchase or restore.
    case finish
    case dismiss
    case retryPurchase
    case retryRestore
}
