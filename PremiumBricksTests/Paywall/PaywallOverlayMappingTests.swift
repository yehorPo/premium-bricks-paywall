import DesignSystem
import Testing
@testable import PremiumBricks

/// The mapping is where the paywall's UX rules live: what blocks, what can be retried, how each popup is escaped.
struct PaywallOverlayMappingTests {
    @Test func networkFailureOffersRetry() throws {
        let popup = try popup(for: .purchaseFailed(.network))

        #expect(popup.symbol == .offline)
        #expect(popup.tone == .danger)
        #expect(popup.primaryAction.id == .retryPurchase)
        #expect(popup.secondaryAction?.id == .dismiss)
        #expect(popup.escapeAction == .dismiss)
    }

    @Test(arguments: [PurchaseError.paymentNotAllowed, .productUnavailable])
    func permanentFailureOnlyAcknowledges(error: PurchaseError) throws {
        let popup = try popup(for: .purchaseFailed(error))

        #expect(popup.symbol == .failure)
        #expect(popup.primaryAction == DSPopupAction("OK", id: .dismiss))
        #expect(popup.secondaryAction == nil)
        #expect(popup.escapeAction == .dismiss)
    }

    @Test func failedRestoreRetriesTheRestore() throws {
        #expect(try popup(for: .restoreFailed(.unknown)).primaryAction.id == .retryRestore)
    }

    @Test func successPopupsLeaveThePaywallEvenWhenEscaped() throws {
        let purchased = try popup(for: .purchaseSucceeded(planTitle: "Yearly", entitlement: .fixture()))
        let restored = try popup(for: .restoreSucceeded(.fixture(source: .restore)))

        #expect(purchased.message.contains("Yearly"))
        #expect(purchased.escapeAction == .finish)
        #expect(restored.escapeAction == .finish)
    }

    @Test func onlyTheCancellationToastLeavesTheScreenUsable() {
        #expect(DSOverlay(paywallOverlay: .restoring).isBlocking)
        #expect(DSOverlay(paywallOverlay: .purchasePending).isBlocking)
        #expect(!DSOverlay(paywallOverlay: .purchaseCancelled).isBlocking)
    }

    private func popup(for overlay: PaywallOverlay) throws -> DSPopupContent<PaywallOverlayAction> {
        guard case let .popup(content) = DSOverlay(paywallOverlay: overlay) else {
            throw MappingError.notAPopup
        }
        return content
    }

    private enum MappingError: Error {
        case notAPopup
    }
}
