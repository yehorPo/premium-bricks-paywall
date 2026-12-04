import SwiftUI

/// Text styled exclusively through typography and colour tokens.
///
/// Takes an already-localised `String`: copy is owned by features, the design system only renders it.
public struct DSText: View {
    private let text: String
    private let style: DSTextStyle
    private let color: Color
    private let alignment: TextAlignment

    public init(
        _ text: String,
        style: DSTextStyle,
        color: Color = DSColor.textPrimary,
        alignment: TextAlignment = .leading
    ) {
        self.text = text
        self.style = style
        self.color = color
        self.alignment = alignment
    }

    public var body: some View {
        Text(verbatim: text)
            .dsTextStyle(style)
            .foregroundStyle(color)
            .multilineTextAlignment(alignment)
    }
}

#Preview("Typography") {
    VStack(alignment: .leading, spacing: DSSpacing.s) {
        DSText("Title 22/28 Bold", style: .title, color: DSColor.textTitle)
        DSText("Headline 17/22 Semibold", style: .headline)
        DSText("Body 15/20 Regular", style: .body, color: DSColor.textSecondary)
        DSText("Body 15/20 Semibold", style: .bodyEmphasized)
        DSText("Footnote 13/18", style: .footnote, color: DSColor.textSecondary)
        DSText("Caption 12/16", style: .caption, color: DSColor.textSecondary)
        DSText("Badge 10/14", style: .badge, color: DSColor.success)
    }
    .padding()
}
