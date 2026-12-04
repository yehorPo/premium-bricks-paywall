import DesignSystem
import SwiftUI

/// Figma `Links`: restore and legal links, centred in one row. Stacks vertically when large Dynamic Type
/// sizes no longer fit one row.
struct PaywallLinksSection: View {
    let onRestore: () -> Void
    let onOpenDocument: (LegalDocument) -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: DSSpacing.s) { links }
            VStack(spacing: DSSpacing.xxs) { links }
        }
        .padding(.horizontal, DSSpacing.l)
    }

    @ViewBuilder private var links: some View {
        DSLinkButton(PaywallStrings.restorePurchases, action: onRestore)
            .accessibilityIdentifier(PaywallAccessibilityID.restore)
        DSLinkButton(PaywallStrings.termsOfUse) { onOpenDocument(.termsOfUse) }
            .accessibilityIdentifier(PaywallAccessibilityID.terms)
        DSLinkButton(PaywallStrings.privacyPolicy) { onOpenDocument(.privacyPolicy) }
            .accessibilityIdentifier(PaywallAccessibilityID.privacy)
    }
}
