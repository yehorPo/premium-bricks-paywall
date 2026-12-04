import DesignSystem
import SwiftUI

/// The paywall screen. Pure composition of design-system components; behaviour lives in `PaywallViewModel`.
struct PaywallView: View {
    @ObservedObject var viewModel: PaywallViewModel

    private var state: PaywallViewState { viewModel.state }

    var body: some View {
        DSHeroScrollLayout(hero: Image("PaywallHero"), metrics: .paywall) {
            VStack(spacing: 0) {
                PaywallHeaderSection(content: viewModel.content)
                Spacer(minLength: DSSpacing.xxl)
                VStack(spacing: DSSpacing.l) {
                    PaywallPurchaseSection(
                        state: state,
                        disclosures: viewModel.content.disclosures,
                        onSelectPlan: viewModel.selectPlan(id:),
                        onPurchase: { Task { await viewModel.purchase() } },
                        onRetry: { Task { await viewModel.retryLoadingPlans() } }
                    )
                    PaywallLinksSection(
                        onRestore: { Task { await viewModel.restorePurchases() } },
                        onOpenDocument: viewModel.openLegalDocument
                    )
                    .disabled(state.isBusy)
                }
                .padding(.bottom, DSSize.homeIndicatorClearance + DSSpacing.xxs)
            }
        }
        .overlay(alignment: .topTrailing) {
            DSCloseButton(accessibilityLabel: PaywallStrings.close, action: viewModel.close)
                .padding(.trailing, DSSpacing.l)
                .disabled(state.isBusy)
                .accessibilityIdentifier(PaywallAccessibilityID.close)
        }
        .dsOverlay(
            state.overlay.map(DSOverlay.init(paywallOverlay:)),
            onAction: { action in Task { await viewModel.handleOverlayAction(action) } },
            onToastDismiss: viewModel.dismissToast
        )
        .dsScreenBackground()
        .task { await viewModel.start() }
    }
}

extension DSHeroMetrics {
    /// Figma: 390 pt frame, 390 × 270 hero, content starting at y = 219.
    static let paywall = Self(referenceWidth: 390, heroHeight: 270, contentOffset: 219)
}

/// Identifiers shared with the UI tests.
enum PaywallAccessibilityID {
    static let title = "paywall.title"
    static let close = "paywall.close"
    static let purchase = "paywall.purchase"
    static let plansLoading = "paywall.plans.loading"
    static let plansError = "paywall.plans.error"
    static let restore = "paywall.restore"
    static let terms = "paywall.terms"
    static let privacy = "paywall.privacy"

    static func plan(_ id: String) -> String {
        "paywall.plan.\(id)"
    }
}

#Preview("Paywall") {
    let scenarios = PurchaseScenarioStore(configuration: LaunchConfiguration())
    let viewModel = PaywallViewModel(
        content: .premiumBricks,
        purchaseService: StubPurchaseService(catalog: ProductCatalog.products, scenarios: scenarios, sleeper: TaskSleeper()),
        analytics: ConsoleAnalyticsService(),
        haptics: SystemHapticsService()
    )
    return PaywallView(viewModel: viewModel)
}
