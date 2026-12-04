import DesignSystem
import SwiftUI

/// Placeholder for the rest of the app, which the paywall leads into. Out of scope for the task, but
/// it makes "Close" and "Continue" land somewhere real and lets the paywall be opened again.
struct AppShellView: View {
    let membership: Membership
    let onShowPlans: () -> Void

    var body: some View {
        VStack(spacing: DSSpacing.l) {
            DSSymbolBadge(isPremium ? .premium : .freeTier, tone: isPremium ? .success : .accent)
            VStack(spacing: DSSpacing.s) {
                DSText(title, style: .title, color: DSColor.textTitle, alignment: .center)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("home.title")
                DSText(message, style: .body, color: DSColor.textSecondary, alignment: .center)
            }
            if !isPremium {
                DSButton(ShellStrings.seePlans, action: onShowPlans)
                    .padding(.top, DSSpacing.s)
                    .accessibilityIdentifier("home.seePlans")
            }
        }
        .padding(.horizontal, DSSpacing.xxxl)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .dsScreenBackground()
    }

    private var isPremium: Bool {
        if case .premium = membership { true } else { false }
    }

    private var title: String {
        isPremium ? ShellStrings.premiumTitle : ShellStrings.freeTitle
    }

    private var message: String {
        isPremium ? ShellStrings.premiumMessage : ShellStrings.freeMessage
    }
}

private enum ShellStrings {
    static var premiumTitle: String {
        String(localized: "home.premium.title", defaultValue: "You're a Premium Builder", comment: "Home title for subscribers")
    }

    static var premiumMessage: String {
        String(
            localized: "home.premium.message",
            defaultValue: "Your monthly crate of curated pieces is on its way.",
            comment: "Home message for subscribers"
        )
    }

    static var freeTitle: String {
        String(localized: "home.free.title", defaultValue: "Free Plan", comment: "Home title without a subscription")
    }

    static var freeMessage: String {
        String(
            localized: "home.free.message",
            defaultValue: "Upgrade any time to get a curated crate of LEGO pieces every month.",
            comment: "Home message without a subscription"
        )
    }

    static var seePlans: String {
        String(localized: "home.free.action", defaultValue: "See Premium Plans", comment: "Opens the paywall from home")
    }
}

#Preview("Free") {
    AppShellView(membership: .free) {}
}

#Preview("Premium") {
    AppShellView(membership: .premium(Entitlement(productID: ProductCatalog.yearlyID, source: .purchase))) {}
}
