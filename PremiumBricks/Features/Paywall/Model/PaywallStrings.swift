import Foundation

/// User-facing copy for the paywall. Keys are stable and the English text is the default value,
/// so adding a String Catalog translates the screen without touching code.
nonisolated enum PaywallStrings {
    // MARK: - Header

    static var title: String {
        String(localized: "paywall.title", defaultValue: "Premium Bricks", comment: "Paywall headline")
    }

    static var subtitle: String {
        String(
            localized: "paywall.subtitle",
            defaultValue: "A curated crate of LEGO pieces, delivered to your door every month.",
            comment: "Paywall description under the headline"
        )
    }

    static var close: String {
        String(localized: "paywall.close", defaultValue: "Close", comment: "Accessibility label of the paywall close button")
    }

    // MARK: - Features

    static var featurePiecesTitle: String {
        String(localized: "paywall.feature.pieces.title", defaultValue: "500+ curated pieces", comment: "Feature title")
    }

    static var featurePiecesSubtitle: String {
        String(localized: "paywall.feature.pieces.subtitle", defaultValue: "Hand-picked for each build set", comment: "Feature subtitle")
    }

    static var featureShippingTitle: String {
        String(localized: "paywall.feature.shipping.title", defaultValue: "Free shipping, monthly", comment: "Feature title")
    }

    static var featureShippingSubtitle: String {
        String(localized: "paywall.feature.shipping.subtitle", defaultValue: "New crate at your door every month", comment: "Feature subtitle")
    }

    static var featureGuidesTitle: String {
        String(localized: "paywall.feature.guides.title", defaultValue: "Exclusive build guides", comment: "Feature title")
    }

    static var featureGuidesSubtitle: String {
        String(localized: "paywall.feature.guides.subtitle", defaultValue: "Step-by-step in the companion app", comment: "Feature subtitle")
    }

    static var featureCancelTitle: String {
        String(localized: "paywall.feature.cancel.title", defaultValue: "Cancel anytime", comment: "Feature title")
    }

    static var featureCancelSubtitle: String {
        String(localized: "paywall.feature.cancel.subtitle", defaultValue: "No questions, no fees", comment: "Feature subtitle")
    }

    // MARK: - Plans

    static var yearly: String {
        String(localized: "paywall.plan.yearly", defaultValue: "Yearly", comment: "Name of the yearly plan")
    }

    static var monthly: String {
        String(localized: "paywall.plan.monthly", defaultValue: "Monthly", comment: "Name of the monthly plan")
    }

    static var bestValue: String {
        String(localized: "paywall.plan.bestValue", defaultValue: "Best value", comment: "Badge on the plan with the lowest monthly price")
    }

    static func pricePerMonth(_ price: String) -> String {
        String(
            localized: "paywall.plan.pricePerMonth",
            defaultValue: "\(price) / month",
            comment: "Monthly equivalent of a longer plan, e.g. '$10.83 / month'"
        )
    }

    static func savings(_ percent: String) -> String {
        String(localized: "paywall.plan.savings", defaultValue: "Save \(percent)", comment: "Savings versus the monthly plan, e.g. 'Save 27%'")
    }

    static func trialThenMonthly(days: Int) -> String {
        String(
            localized: "paywall.plan.trialThenMonthly",
            defaultValue: "\(days)-day free trial, then billed monthly",
            comment: "Trial description of a monthly plan"
        )
    }

    static func trialThenYearly(days: Int) -> String {
        String(
            localized: "paywall.plan.trialThenYearly",
            defaultValue: "\(days)-day free trial, then billed yearly",
            comment: "Trial description of a yearly plan"
        )
    }

    static var plansLoading: String {
        String(localized: "paywall.plans.loading", defaultValue: "Loading plans", comment: "Accessibility label while plans load")
    }

    static var plansFailedTitle: String {
        String(localized: "paywall.plans.failed.title", defaultValue: "Couldn't load plans", comment: "Plans failed to load: title")
    }

    static var plansFailedMessage: String {
        String(
            localized: "paywall.plans.failed.message",
            defaultValue: "Check your connection and try again.",
            comment: "Plans failed to load: message"
        )
    }

    // MARK: - Purchase

    static var startFreeTrial: String {
        String(localized: "paywall.cta.startFreeTrial", defaultValue: "Start Free Trial", comment: "CTA for a plan with a free trial")
    }

    static var `continue`: String {
        String(localized: "paywall.cta.continue", defaultValue: "Continue", comment: "CTA for a plan without a free trial")
    }

    static var renewalTerms: String {
        String(
            localized: "paywall.terms.renewal",
            defaultValue: "Auto-renews at the price above until canceled in Settings",
            comment: "Subscription disclosure, first line"
        )
    }

    static var cancellationTerms: String {
        String(
            localized: "paywall.terms.cancellation",
            defaultValue: "Cancel at least 24h before renewal.",
            comment: "Subscription disclosure, second line"
        )
    }

    // MARK: - Links

    static var restorePurchases: String {
        String(localized: "paywall.link.restore", defaultValue: "Restore Purchases", comment: "Footer link")
    }

    static var termsOfUse: String {
        String(localized: "paywall.link.terms", defaultValue: "Terms of Use", comment: "Footer link")
    }

    static var privacyPolicy: String {
        String(localized: "paywall.link.privacy", defaultValue: "Privacy Policy", comment: "Footer link")
    }

    // MARK: - Shared actions

    static var tryAgain: String {
        String(localized: "common.tryAgain", defaultValue: "Try Again", comment: "Retry button")
    }

    static var cancel: String {
        String(localized: "common.cancel", defaultValue: "Cancel", comment: "Cancel button")
    }

    static var ok: String {
        String(localized: "common.ok", defaultValue: "OK", comment: "Acknowledge button")
    }
}
