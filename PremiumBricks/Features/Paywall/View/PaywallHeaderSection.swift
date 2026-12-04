import DesignSystem
import SwiftUI

/// Figma `Text`: title group above the feature list (334 pt wide, 20 pt gap).
struct PaywallHeaderSection: View {
    let content: PaywallContent

    var body: some View {
        VStack(spacing: DSSpacing.xl) {
            VStack(spacing: DSSpacing.xxs) {
                DSText(content.title, style: .title, color: DSColor.textTitle, alignment: .center)
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier(PaywallAccessibilityID.title)
                DSText(content.subtitle, style: .body, color: DSColor.textSecondary, alignment: .center)
            }
            DSFeatureList(content.features.map(DSFeature.init(paywallFeature:)))
        }
        .padding(.horizontal, DSSpacing.xxxl)
    }
}

private extension DSFeature {
    init(paywallFeature feature: PaywallContent.Feature) {
        self.init(id: feature.id, icon: DSIcon(feature.icon), title: feature.title, subtitle: feature.subtitle)
    }
}

private extension DSIcon {
    init(_ icon: PaywallContent.FeatureIcon) {
        switch icon {
        case .bricks: self = .bricks
        case .shipping: self = .shipping
        case .guide: self = .guide
        case .checkmark: self = .checkmark
        }
    }
}
