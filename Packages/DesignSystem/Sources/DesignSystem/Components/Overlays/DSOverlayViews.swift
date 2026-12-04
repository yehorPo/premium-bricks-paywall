import SwiftUI
import UIKit

/// Glass card that reports the outcome of an operation: symbol, title, message, and one or two actions.
public struct DSStatePopup<ActionID: Hashable>: View {
    private let content: DSPopupContent<ActionID>
    private let morph: DSGlassMorph?
    private let onAction: (ActionID) -> Void

    public init(_ content: DSPopupContent<ActionID>, morph: DSGlassMorph? = nil, onAction: @escaping (ActionID) -> Void) {
        self.content = content
        self.morph = morph
        self.onAction = onAction
    }

    public var body: some View {
        VStack(spacing: DSSpacing.l) {
            DSSymbolBadge(content.symbol, tone: content.tone)
            VStack(spacing: DSSpacing.s) {
                DSText(content.title, style: .titleSmall, color: DSColor.textPrimary, alignment: .center)
                    .accessibilityAddTraits(.isHeader)
                DSText(content.message, style: .body, color: DSColor.textSecondary, alignment: .center)
            }
            .fixedSize(horizontal: false, vertical: true)
            VStack(spacing: DSSpacing.s) {
                DSGlassActionButton(content.primaryAction.title, prominence: .primary) {
                    onAction(content.primaryAction.id)
                }
                if let secondary = content.secondaryAction {
                    DSGlassActionButton(secondary.title, prominence: .secondary) {
                        onAction(secondary.id)
                    }
                }
            }
            .padding(.top, DSSpacing.xxs)
        }
        .padding(DSSpacing.xxl)
        .frame(maxWidth: DSSize.popupMaxWidth)
        .dsGlassSurface(.regular, in: RoundedRectangle(cornerRadius: DSRadius.popup, style: .continuous), morph: morph)
        .padding(.horizontal, DSSpacing.xxl)
        .accessibilityElement(children: .contain)
        .accessibilityAddTraits(.isModal)
        .accessibilityIdentifier("ds.popup")
        .accessibilityAction(.escape) {
            if let escape = content.escapeAction {
                onAction(escape)
            }
        }
        .onAppear { UIAccessibility.post(notification: .screenChanged, argument: nil) }
    }
}

/// Blocking activity indicator on glass. Shares its morph id with `DSStatePopup`, so the HUD flows into the result.
public struct DSProgressHUD: View {
    private let content: DSProgressContent
    private let morph: DSGlassMorph?

    public init(_ content: DSProgressContent, morph: DSGlassMorph? = nil) {
        self.content = content
        self.morph = morph
    }

    public var body: some View {
        VStack(spacing: DSSpacing.m) {
            ProgressView()
                .controlSize(.large)
                .tint(DSColor.textSecondary)
            DSText(content.title, style: .bodyEmphasized, color: DSColor.textPrimary, alignment: .center)
        }
        .padding(.horizontal, DSSpacing.xxl)
        .padding(.vertical, DSSpacing.xl)
        .frame(minWidth: DSSize.hudMinWidth)
        .dsGlassSurface(.regular, in: RoundedRectangle(cornerRadius: DSRadius.popup, style: .continuous), morph: morph)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits([.isModal, .updatesFrequently])
        .accessibilityIdentifier("ds.progress")
        .onAppear { UIAccessibility.post(notification: .screenChanged, argument: nil) }
    }
}

/// Non-blocking capsule message on interactive glass. Tapping it dismisses it early.
public struct DSToastView: View {
    private let content: DSToastContent
    private let morph: DSGlassMorph?
    private let onTap: () -> Void

    public init(_ content: DSToastContent, morph: DSGlassMorph? = nil, onTap: @escaping () -> Void) {
        self.content = content
        self.morph = morph
        self.onTap = onTap
    }

    public var body: some View {
        Button(action: onTap) {
            HStack(spacing: DSSpacing.s) {
                content.symbol.image
                    .font(.body.weight(.semibold))
                    .foregroundStyle(content.tone.color)
                    .accessibilityHidden(true)
                DSText(content.message, style: .bodyEmphasized, color: DSColor.textPrimary)
                    .lineLimit(2)
            }
            .padding(.horizontal, DSSpacing.xl)
            .padding(.vertical, DSSpacing.m)
            .dsGlassSurface(.regular, in: Capsule(), isInteractive: true, morph: morph)
        }
        .buttonStyle(DSPressableButtonStyle(pressedScale: 0.96))
        .padding(.horizontal, DSSpacing.l)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("ds.toast")
        .onAppear { UIAccessibility.post(notification: .announcement, argument: content.message) }
    }
}

/// Full-width popup button. Liquid Glass button styles on iOS 26, a filled capsule before that.
struct DSGlassActionButton: View {
    enum Prominence {
        case primary
        case secondary
    }

    private let title: String
    private let prominence: Prominence
    private let action: () -> Void

    init(_ title: String, prominence: Prominence, action: @escaping () -> Void) {
        self.title = title
        self.prominence = prominence
        self.action = action
    }

    var body: some View {
        if #available(iOS 26.0, *) {
            glassButton
        } else {
            Button(action: action) {
                label
                    .padding(.vertical, DSSpacing.m)
                    .background(Capsule().fill(prominence == .primary ? DSColor.accent : DSColor.fillSecondary))
                    .contentShape(Capsule())
            }
            .buttonStyle(DSPressableButtonStyle())
        }
    }

    @available(iOS 26.0, *)
    @ViewBuilder private var glassButton: some View {
        switch prominence {
        case .primary:
            Button(action: action) { label }
                .buttonStyle(.glassProminent)
                .tint(DSColor.accent)
                .controlSize(.large)
        case .secondary:
            Button(action: action) { label }
                .buttonStyle(.glass)
                .controlSize(.large)
        }
    }

    private var label: some View {
        DSText(
            title,
            style: .headline,
            color: prominence == .primary ? DSColor.textOnAccent : DSColor.textPrimary,
            alignment: .center
        )
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .frame(maxWidth: .infinity)
    }
}
