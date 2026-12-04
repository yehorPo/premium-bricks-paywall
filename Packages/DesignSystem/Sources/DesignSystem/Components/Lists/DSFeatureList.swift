import SwiftUI

/// One benefit line in a feature list.
public struct DSFeature: Identifiable, Equatable {
    public let id: String
    public let icon: DSIcon
    public let title: String
    public let subtitle: String

    public init(id: String? = nil, icon: DSIcon, title: String, subtitle: String) {
        self.id = id ?? title
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
    }
}

/// Figma: advantage row (icon badge + title/subtitle, 12 pt gap, top-aligned).
public struct DSFeatureRow: View {
    private let feature: DSFeature

    public init(_ feature: DSFeature) {
        self.feature = feature
    }

    public var body: some View {
        HStack(alignment: .top, spacing: DSSpacing.m) {
            DSIconBadge(feature.icon)
            VStack(alignment: .leading, spacing: 0) {
                DSText(feature.title, style: .bodyEmphasized, color: DSColor.textPrimary)
                DSText(feature.subtitle, style: .body, color: DSColor.textSecondary)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Figma: `Advantages`, a leading-aligned stack that hugs its widest row, so a parent can centre it as a block.
public struct DSFeatureList: View {
    private let features: [DSFeature]

    public init(_ features: [DSFeature]) {
        self.features = features
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.m) {
            ForEach(features) { feature in
                DSFeatureRow(feature)
            }
        }
    }
}

#Preview {
    DSFeatureList([
        DSFeature(icon: .bricks, title: "500+ curated pieces", subtitle: "Hand-picked for each build set"),
        DSFeature(icon: .shipping, title: "Free shipping, monthly", subtitle: "New crate at your door every month"),
        DSFeature(icon: .guide, title: "Exclusive build guides", subtitle: "Step-by-step in the companion app"),
        DSFeature(icon: .checkmark, title: "Cancel anytime", subtitle: "No questions, no fees")
    ])
    .padding()
}
