import DesignSystem
import SwiftUI

/// Figma `Products`: plan cards, purchase button and renewal disclosures (358 pt wide).
struct PaywallPurchaseSection: View {
    let state: PaywallViewState
    let disclosures: [String]
    let onSelectPlan: (PaywallPlan.ID) -> Void
    let onPurchase: () -> Void
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: DSSpacing.m) {
            plans
                .animation(DSMotion.standard, value: state.plans)
            VStack(spacing: DSSpacing.xs) {
                DSButton(state.callToAction, isLoading: state.activity == .purchasing, action: onPurchase)
                    .disabled(state.selectedPlan == nil || state.activity == .restoring)
                    .accessibilityIdentifier(PaywallAccessibilityID.purchase)
                VStack(spacing: 0) {
                    ForEach(disclosures, id: \.self) { line in
                        DSText(line, style: .caption, color: DSColor.textSecondary, alignment: .center)
                    }
                }
            }
        }
        .padding(.horizontal, DSSpacing.l)
    }

    @ViewBuilder private var plans: some View {
        switch state.plans {
        case .loading:
            placeholders
                .accessibilityElement()
                .accessibilityLabel(PaywallStrings.plansLoading)
                .accessibilityIdentifier(PaywallAccessibilityID.plansLoading)
                .transition(.opacity)
        case let .loaded(plans):
            VStack(spacing: DSSpacing.s) {
                ForEach(plans) { plan in
                    DSPlanCard(
                        title: plan.title,
                        badge: plan.badge,
                        details: plan.details,
                        price: plan.price,
                        isSelected: plan.id == state.selectedPlanID
                    ) {
                        onSelectPlan(plan.id)
                    }
                    .accessibilityIdentifier(PaywallAccessibilityID.plan(plan.id))
                }
            }
            .disabled(state.isBusy)
            .transition(.opacity)
        case .failed:
            // The hidden placeholders reserve the cards' height, so the button below doesn't jump.
            ZStack {
                placeholders.hidden()
                DSStatusCard(
                    symbol: .offline,
                    tone: .warning,
                    title: PaywallStrings.plansFailedTitle,
                    message: PaywallStrings.plansFailedMessage,
                    actionTitle: PaywallStrings.tryAgain,
                    action: onRetry
                )
                .accessibilityIdentifier(PaywallAccessibilityID.plansError)
            }
            .transition(.opacity)
        }
    }

    private var placeholders: some View {
        VStack(spacing: DSSpacing.s) {
            DSPlanCardPlaceholder(hasSecondarySegment: true)
            DSPlanCardPlaceholder(hasSecondarySegment: false)
        }
    }
}
