import Foundation

/// The paywall's static copy: everything except the plans, which come from the store.
nonisolated struct PaywallContent: Equatable {
    nonisolated enum FeatureIcon: Equatable {
        case bricks
        case shipping
        case guide
        case checkmark
    }

    nonisolated struct Feature: Identifiable, Equatable {
        let id: String
        let icon: FeatureIcon
        let title: String
        let subtitle: String
    }

    let title: String
    let subtitle: String
    let features: [Feature]
    let disclosures: [String]

    static var premiumBricks: PaywallContent {
        PaywallContent(
            title: PaywallStrings.title,
            subtitle: PaywallStrings.subtitle,
            features: [
                Feature(
                    id: "pieces",
                    icon: .bricks,
                    title: PaywallStrings.featurePiecesTitle,
                    subtitle: PaywallStrings.featurePiecesSubtitle
                ),
                Feature(
                    id: "shipping",
                    icon: .shipping,
                    title: PaywallStrings.featureShippingTitle,
                    subtitle: PaywallStrings.featureShippingSubtitle
                ),
                Feature(
                    id: "guides",
                    icon: .guide,
                    title: PaywallStrings.featureGuidesTitle,
                    subtitle: PaywallStrings.featureGuidesSubtitle
                ),
                Feature(
                    id: "cancel",
                    icon: .checkmark,
                    title: PaywallStrings.featureCancelTitle,
                    subtitle: PaywallStrings.featureCancelSubtitle
                )
            ],
            disclosures: [PaywallStrings.renewalTerms, PaywallStrings.cancellationTerms]
        )
    }
}
