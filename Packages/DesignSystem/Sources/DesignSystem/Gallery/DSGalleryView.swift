import SwiftUI

/// Living catalogue of tokens and components. Reachable in the app from the debug menu (shake the device).
///
/// It's a developer tool, so its labels are deliberately not localised.
public struct DSGalleryView: View {
    @State private var selectedPlan = 1
    @State private var isButtonLoading = false
    @State private var overlay: DSOverlay<GalleryAction>?

    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSSpacing.xxl) {
                section("Colour") { colours }
                section("Typography") { typography }
                section("Buttons") { buttons }
                section("Badges & icons") { badges }
                section("Feature list") { features }
                section("Plan cards") { plans }
                section("Status card") { status }
                section("Overlays (Liquid Glass)") { overlays }
            }
            .padding(DSSpacing.l)
        }
        .dsScreenBackground()
        .dsOverlay(overlay, onAction: handle, onToastDismiss: { overlay = nil })
    }

    // MARK: - Sections

    private var colours: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 96), spacing: DSSpacing.s)], spacing: DSSpacing.s) {
            ForEach(Self.swatches, id: \.name) { swatch in
                VStack(alignment: .leading, spacing: DSSpacing.xxs) {
                    RoundedRectangle(cornerRadius: DSRadius.small, style: .continuous)
                        .fill(swatch.color)
                        .frame(height: 44)
                        .overlay(
                            RoundedRectangle(cornerRadius: DSRadius.small, style: .continuous)
                                .strokeBorder(DSColor.borderMuted, lineWidth: 0.5)
                        )
                    DSText(swatch.name, style: .caption, color: DSColor.textSecondary)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
            }
        }
    }

    private var typography: some View {
        VStack(alignment: .leading, spacing: DSSpacing.s) {
            DSText("Title · 22/28 Bold", style: .title, color: DSColor.textTitle)
            DSText("Title small · 20/25 Semibold", style: .titleSmall)
            DSText("Headline · 17/22 Semibold", style: .headline)
            DSText("Body · 15/20 Regular", style: .body)
            DSText("Body emphasized · 15/20 Semibold", style: .bodyEmphasized)
            DSText("Footnote · 13/18 Regular", style: .footnote)
            DSText("Caption · 12/16 Regular", style: .caption)
            DSText("Badge · 10/14 Semibold", style: .badge, color: DSColor.success)
        }
    }

    private var buttons: some View {
        VStack(spacing: DSSpacing.m) {
            DSButton("Primary · tap to load", isLoading: isButtonLoading) {
                isButtonLoading = true
                Task {
                    try? await Task.sleep(nanoseconds: 1_500_000_000)
                    isButtonLoading = false
                }
            }
            DSButton("Disabled") {}
                .disabled(true)
            HStack {
                DSLinkButton("Link") {}
                DSLinkButton("Loading", isLoading: true) {}
                DSLinkButton("Disabled") {}
                    .disabled(true)
                Spacer()
                DSCloseButton(accessibilityLabel: "Close") {}
            }
        }
    }

    private var badges: some View {
        HStack(spacing: DSSpacing.m) {
            DSBadge("Best value")
            ForEach(DSIcon.allCases.filter { $0 != .close }, id: \.self) { icon in
                DSIconBadge(icon)
            }
            DSRadioIndicator(isSelected: false)
            DSRadioIndicator(isSelected: true)
        }
    }

    private var features: some View {
        DSFeatureList([
            DSFeature(icon: .bricks, title: "500+ curated pieces", subtitle: "Hand-picked for each build set"),
            DSFeature(icon: .checkmark, title: "Cancel anytime", subtitle: "No questions, no fees")
        ])
    }

    private var plans: some View {
        VStack(spacing: DSSpacing.s) {
            DSPlanCard(
                title: "Yearly",
                badge: "Best value",
                details: ["$10.83 / month", "Save 27%"],
                price: "$129.99",
                isSelected: selectedPlan == 0
            ) { selectedPlan = 0 }
            DSPlanCard(
                title: "Monthly",
                details: ["7-day free trial, then billed monthly"],
                price: "$14.99",
                isSelected: selectedPlan == 1
            ) { selectedPlan = 1 }
            DSPlanCardPlaceholder(hasSecondarySegment: true)
        }
    }

    private var status: some View {
        DSStatusCard(
            symbol: .offline,
            tone: .warning,
            title: "Couldn't load plans",
            message: "Check your connection and try again.",
            actionTitle: "Try Again"
        ) {}
    }

    private var overlays: some View {
        VStack(spacing: DSSpacing.s) {
            DSButton("HUD → success popup (morph)") {
                overlay = .progress(DSProgressContent(title: "Processing…"))
                Task {
                    try? await Task.sleep(nanoseconds: 1_400_000_000)
                    overlay = .popup(Self.successPopup)
                }
            }
            DSButton("Error popup") { overlay = .popup(Self.errorPopup) }
            DSButton("Toast") {
                overlay = .toast(DSToastContent(id: UUID().uuidString, symbol: .cancelled, tone: .neutral, message: "Purchase cancelled"))
            }
        }
    }

    // MARK: - Helpers

    private func section(_ title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: DSSpacing.m) {
            DSText(title, style: .headline, color: DSColor.textTitle)
                .accessibilityAddTraits(.isHeader)
            content()
        }
    }

    private func handle(_ action: GalleryAction) {
        switch action {
        case .dismiss:
            overlay = nil
        case .retry:
            overlay = .progress(DSProgressContent(title: "Retrying…"))
            Task {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                overlay = .popup(Self.successPopup)
            }
        }
    }

    private enum GalleryAction: Hashable {
        case dismiss
        case retry
    }

    private static let successPopup = DSPopupContent<GalleryAction>(
        id: "success",
        symbol: .success,
        tone: .success,
        title: "Welcome to Premium",
        message: "Glass surfaces morph between states on iOS 26.",
        primaryAction: DSPopupAction("Done", id: .dismiss),
        escapeAction: .dismiss
    )

    private static let errorPopup = DSPopupContent<GalleryAction>(
        id: "error",
        symbol: .failure,
        tone: .danger,
        title: "Something went wrong",
        message: "Retry to watch the popup morph through the HUD.",
        primaryAction: DSPopupAction("Try Again", id: .retry),
        secondaryAction: DSPopupAction("Cancel", id: .dismiss)
    )

    private static let swatches: [(name: String, color: Color)] = [
        ("backgroundPrimary", DSColor.backgroundPrimary),
        ("surfacePrimary", DSColor.surfacePrimary),
        ("textTitle", DSColor.textTitle),
        ("textPrimary", DSColor.textPrimary),
        ("textEmphasis", DSColor.textEmphasis),
        ("textSecondary", DSColor.textSecondary),
        ("accent", DSColor.accent),
        ("accentSubtle", DSColor.accentSubtle),
        ("success", DSColor.success),
        ("warning", DSColor.warning),
        ("danger", DSColor.danger),
        ("borderMuted", DSColor.borderMuted),
        ("controlOverlay", DSColor.controlOverlay),
        ("skeleton", DSColor.skeleton)
    ]
}

#Preview {
    NavigationStack {
        DSGalleryView()
            .navigationTitle("Design System")
    }
}
