import SwiftUI

/// Single-choice indicator. Figma: 24 pt slot holding a 20 pt `#D7D7D7` ring, or a filled accent checkmark when selected.
public struct DSRadioIndicator: View {
    private let isSelected: Bool

    public init(isSelected: Bool) {
        self.isSelected = isSelected
    }

    public var body: some View {
        ZStack {
            Circle()
                .strokeBorder(DSColor.borderMuted, lineWidth: DSSize.selectionStroke)
                .opacity(isSelected ? 0 : 1)
            DSSymbol.selected.image
                .resizable()
                .scaledToFit()
                .foregroundStyle(DSColor.accent)
                .scaleEffect(isSelected ? 1 : 0.4)
                .opacity(isSelected ? 1 : 0)
        }
        .frame(width: DSSize.selectionGlyph, height: DSSize.selectionGlyph)
        .frame(width: DSSize.selectionIndicator, height: DSSize.selectionIndicator)
        .animation(DSMotion.selection, value: isSelected)
        .accessibilityHidden(true)
    }
}

/// Vertical hairline between inline segments. Figma: `Hash`, a 0 × 20 frame holding a 15 pt, 1 pt round-capped line.
///
/// The frame is deliberately zero-width so the 8 pt gaps on each side match Figma exactly.
public struct DSInlineSeparator: View {
    public init() {}

    public var body: some View {
        Capsule()
            .fill(DSColor.textSecondary)
            .frame(width: 1, height: DSSize.inlineSeparatorLength)
            .frame(width: 0, height: DSSize.detailLineHeight)
            .accessibilityHidden(true)
    }
}

/// Secondary line made of segments separated by `DSInlineSeparator`. Figma: plan details row.
public struct DSDetailLine: View {
    private let segments: [String]

    public init(_ segments: [String]) {
        self.segments = segments
    }

    public var body: some View {
        HStack(spacing: DSSpacing.s) {
            ForEach(Array(segments.enumerated()), id: \.offset) { index, segment in
                if index > 0 {
                    DSInlineSeparator()
                }
                DSText(segment, style: .footnote, color: DSColor.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    VStack(spacing: DSSpacing.l) {
        HStack {
            DSRadioIndicator(isSelected: false)
            DSRadioIndicator(isSelected: true)
        }
        DSDetailLine(["$10.83 / month", "Save 27%"])
        DSDetailLine(["7-day free trial, then billed monthly"])
    }
    .padding()
}
