import SwiftUI

/// Selectable subscription option. Figma: `Yearly` / `Monthly` cards.
///
/// White card, 12 pt radius and padding. The selected card gets a 2 pt inner accent border and a checked radio.
/// VoiceOver reads it as one button with the "Selected" trait.
public struct DSPlanCard: View {
    private let title: String
    private let badge: String?
    private let details: [String]
    private let price: String
    private let isSelected: Bool
    private let action: () -> Void

    public init(
        title: String,
        badge: String? = nil,
        details: [String],
        price: String,
        isSelected: Bool,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.badge = badge
        self.details = details
        self.price = price
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: DSSpacing.m) {
                HStack(spacing: DSSpacing.s) {
                    DSRadioIndicator(isSelected: isSelected)
                    VStack(alignment: .leading, spacing: DSSpacing.xxxs) {
                        HStack(spacing: DSSpacing.s) {
                            DSText(title, style: .headline, color: DSColor.textEmphasis)
                            if let badge {
                                DSBadge(badge)
                            }
                        }
                        DSDetailLine(details)
                    }
                }
                Spacer(minLength: 0)
                DSText(price, style: .headline, color: DSColor.textEmphasis)
                    .fixedSize()
                    .layoutPriority(1)
            }
            .padding(DSSpacing.m)
            .dsCardSurface(isHighlighted: isSelected)
        }
        .buttonStyle(DSPressableButtonStyle(pressedScale: 0.985))
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
    }
}

/// Loading stand-in for `DSPlanCard`: same structure and text metrics, so swapping in real content doesn't shift the layout.
public struct DSPlanCardPlaceholder: View {
    private let hasSecondarySegment: Bool

    /// - Parameter hasSecondarySegment: matches cards whose details row holds a separator (20 pt instead of 18 pt).
    public init(hasSecondarySegment: Bool) {
        self.hasSecondarySegment = hasSecondarySegment
    }

    public var body: some View {
        HStack(spacing: DSSpacing.m) {
            HStack(spacing: DSSpacing.s) {
                Circle()
                    .fill(DSColor.skeleton)
                    .frame(width: DSSize.selectionGlyph, height: DSSize.selectionGlyph)
                    .frame(width: DSSize.selectionIndicator, height: DSSize.selectionIndicator)
                VStack(alignment: .leading, spacing: DSSpacing.xxxs) {
                    DSText("Monthly", style: .headline)
                        .dsSkeleton()
                    DSText("$00.00 / month · trial", style: .footnote)
                        .dsSkeleton()
                        .frame(height: hasSecondarySegment ? DSSize.detailLineHeight : nil)
                }
            }
            Spacer(minLength: 0)
            DSText("$000.00", style: .headline)
                .dsSkeleton()
        }
        .dsShimmer()
        .padding(DSSpacing.m)
        .dsCardSurface(isHighlighted: false)
        .accessibilityHidden(true)
    }
}

extension View {
    /// The plan-card container: surface fill, radius, and an optional 2 pt inner accent border.
    func dsCardSurface(isHighlighted: Bool) -> some View {
        let shape = RoundedRectangle(cornerRadius: DSRadius.medium, style: .continuous)
        return background(shape.fill(DSColor.surfacePrimary))
            .overlay(
                shape
                    .strokeBorder(DSColor.accent, lineWidth: DSSize.selectionBorder)
                    .opacity(isHighlighted ? 1 : 0)
            )
            .contentShape(shape)
            .animation(DSMotion.selection, value: isHighlighted)
    }
}

#Preview {
    VStack(spacing: DSSpacing.s) {
        DSPlanCard(title: "Yearly", badge: "Best value", details: ["$10.83 / month", "Save 27%"], price: "$129.99", isSelected: false) {}
        DSPlanCard(title: "Monthly", details: ["7-day free trial, then billed monthly"], price: "$14.99", isSelected: true) {}
        DSPlanCardPlaceholder(hasSecondarySegment: true)
        DSPlanCardPlaceholder(hasSecondarySegment: false)
    }
    .padding()
    .dsScreenBackground()
}
