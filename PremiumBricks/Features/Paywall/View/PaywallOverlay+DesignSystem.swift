import DesignSystem
import Foundation

/// Maps domain overlays to design-system overlays: copy, symbol and tone for every outcome.
extension DSOverlay where ActionID == PaywallOverlayAction {
    // One flat table of every outcome reads better than the same cases split across helpers.
    // swiftlint:disable:next function_body_length
    init(paywallOverlay overlay: PaywallOverlay) {
        switch overlay {
        case .restoring:
            self = .progress(DSProgressContent(title: OverlayStrings.restoring))

        case let .purchaseSucceeded(planTitle, _):
            self = .popup(DSPopupContent(
                id: "purchaseSucceeded",
                symbol: .success,
                tone: .success,
                title: OverlayStrings.purchaseSucceededTitle,
                message: OverlayStrings.purchaseSucceededMessage(plan: planTitle),
                primaryAction: DSPopupAction(OverlayStrings.startBuilding, id: .finish),
                escapeAction: .finish
            ))

        case .purchasePending:
            self = .popup(DSPopupContent(
                id: "purchasePending",
                symbol: .pending,
                tone: .warning,
                title: OverlayStrings.purchasePendingTitle,
                message: OverlayStrings.purchasePendingMessage,
                primaryAction: DSPopupAction(PaywallStrings.ok, id: .dismiss),
                escapeAction: .dismiss
            ))

        case .purchaseCancelled:
            self = .toast(DSToastContent(
                id: "purchaseCancelled",
                symbol: .cancelled,
                tone: .neutral,
                message: OverlayStrings.purchaseCancelled
            ))

        case let .purchaseFailed(error):
            self = .failure(
                id: "purchaseFailed",
                title: OverlayStrings.purchaseFailedTitle,
                error: error,
                retry: .retryPurchase
            )

        case .restoreSucceeded:
            self = .popup(DSPopupContent(
                id: "restoreSucceeded",
                symbol: .restored,
                tone: .success,
                title: OverlayStrings.restoreSucceededTitle,
                message: OverlayStrings.restoreSucceededMessage,
                primaryAction: DSPopupAction(PaywallStrings.continue, id: .finish),
                escapeAction: .finish
            ))

        case .nothingToRestore:
            self = .popup(DSPopupContent(
                id: "nothingToRestore",
                symbol: .notFound,
                tone: .accent,
                title: OverlayStrings.nothingToRestoreTitle,
                message: OverlayStrings.nothingToRestoreMessage,
                primaryAction: DSPopupAction(PaywallStrings.ok, id: .dismiss),
                escapeAction: .dismiss
            ))

        case let .restoreFailed(error):
            self = .failure(
                id: "restoreFailed",
                title: OverlayStrings.restoreFailedTitle,
                error: error,
                retry: .retryRestore
            )
        }
    }

    /// Error popup. "Try Again" only when a retry can help; otherwise a single "OK".
    private static func failure(id: String, title: String, error: PurchaseError, retry: PaywallOverlayAction) -> Self {
        .popup(DSPopupContent(
            id: id,
            symbol: error == .network ? .offline : .failure,
            tone: .danger,
            title: title,
            message: OverlayStrings.message(for: error),
            primaryAction: error.isRetryable
                ? DSPopupAction(PaywallStrings.tryAgain, id: retry)
                : DSPopupAction(PaywallStrings.ok, id: .dismiss),
            secondaryAction: error.isRetryable ? DSPopupAction(PaywallStrings.cancel, id: .dismiss) : nil,
            escapeAction: .dismiss
        ))
    }
}

private enum OverlayStrings {
    static var restoring: String {
        String(localized: "paywall.restore.progress", defaultValue: "Restoring purchases…", comment: "Progress HUD while restoring")
    }

    static var purchaseSucceededTitle: String {
        String(localized: "paywall.purchase.success.title", defaultValue: "Welcome to Premium!", comment: "Purchase succeeded: title")
    }

    static func purchaseSucceededMessage(plan: String) -> String {
        String(
            localized: "paywall.purchase.success.message",
            defaultValue: "Your \(plan) plan is active. The first crate is already on its way.",
            comment: "Purchase succeeded: message. The argument is the plan name, e.g. 'Yearly'"
        )
    }

    static var startBuilding: String {
        String(localized: "paywall.purchase.success.action", defaultValue: "Start Building", comment: "Purchase succeeded: button")
    }

    static var purchasePendingTitle: String {
        String(localized: "paywall.purchase.pending.title", defaultValue: "Waiting for Approval", comment: "Purchase pending: title")
    }

    static var purchasePendingMessage: String {
        String(
            localized: "paywall.purchase.pending.message",
            defaultValue: "Your purchase needs approval, for example through Ask to Buy. Premium unlocks as soon as it's approved.",
            comment: "Purchase pending: message"
        )
    }

    static var purchaseCancelled: String {
        String(localized: "paywall.purchase.cancelled", defaultValue: "Purchase cancelled", comment: "Toast after the user cancels")
    }

    static var purchaseFailedTitle: String {
        String(localized: "paywall.purchase.failed.title", defaultValue: "Purchase Failed", comment: "Purchase failed: title")
    }

    static var restoreSucceededTitle: String {
        String(localized: "paywall.restore.success.title", defaultValue: "Purchases Restored", comment: "Restore succeeded: title")
    }

    static var restoreSucceededMessage: String {
        String(
            localized: "paywall.restore.success.message",
            defaultValue: "Welcome back! Your Premium Bricks subscription is active again.",
            comment: "Restore succeeded: message"
        )
    }

    static var nothingToRestoreTitle: String {
        String(localized: "paywall.restore.empty.title", defaultValue: "Nothing to Restore", comment: "Restore found nothing: title")
    }

    static var nothingToRestoreMessage: String {
        String(
            localized: "paywall.restore.empty.message",
            defaultValue: "We couldn't find an active subscription for this Apple Account.",
            comment: "Restore found nothing: message"
        )
    }

    static var restoreFailedTitle: String {
        String(localized: "paywall.restore.failed.title", defaultValue: "Restore Failed", comment: "Restore failed: title")
    }

    static func message(for error: PurchaseError) -> String {
        switch error {
        case .network:
            String(
                localized: "paywall.error.network",
                defaultValue: "Couldn't reach the App Store. Check your connection and try again.",
                comment: "Error message: network"
            )
        case .paymentNotAllowed:
            String(
                localized: "paywall.error.notAllowed",
                defaultValue: "Purchases are restricted on this device. Check Screen Time settings.",
                comment: "Error message: purchases not allowed"
            )
        case .productUnavailable:
            String(
                localized: "paywall.error.unavailable",
                defaultValue: "This plan isn't available right now. Please choose another plan.",
                comment: "Error message: product unavailable"
            )
        case .unknown:
            String(
                localized: "paywall.error.unknown",
                defaultValue: "Something went wrong. Please try again.",
                comment: "Error message: unknown"
            )
        }
    }
}
