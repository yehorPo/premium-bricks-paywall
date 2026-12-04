import SwiftUI

public extension View {
    /// Renders a `DSOverlay` above the view.
    ///
    /// - Blocking overlays (HUD, popup) dim the screen, swallow touches and hide the content below from VoiceOver.
    /// - The HUD and the popup share one Liquid Glass identity. On iOS 26 the HUD morphs into the result popup
    ///   inside a `GlassEffectContainer`; earlier systems get a matched-geometry morph of the material fallback.
    /// - Toasts dismiss themselves after `duration` (doubled under VoiceOver) or on tap.
    func dsOverlay<ActionID: Hashable>(
        _ overlay: DSOverlay<ActionID>?,
        onAction: @escaping (ActionID) -> Void,
        onToastDismiss: @escaping () -> Void
    ) -> some View {
        modifier(DSOverlayPresenter(overlay: overlay, onAction: onAction, onToastDismiss: onToastDismiss))
    }
}

private struct DSOverlayPresenter<ActionID: Hashable>: ViewModifier {
    let overlay: DSOverlay<ActionID>?
    let onAction: (ActionID) -> Void
    let onToastDismiss: () -> Void

    @Namespace private var namespace
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOverEnabled

    private var isBlocking: Bool { overlay?.isBlocking ?? false }

    func body(content: Content) -> some View {
        content
            .accessibilityHidden(isBlocking)
            .overlay {
                overlayLayer
                    .animation(reduceMotion ? DSMotion.reduced : DSMotion.overlay, value: overlay)
            }
    }

    private var overlayLayer: some View {
        ZStack {
            if isBlocking {
                DSColor.scrim
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture {}
                    .transition(.opacity)
                    .accessibilityHidden(true)
            }
            DSGlassContainer(spacing: DSSpacing.xl) {
                ZStack {
                    switch overlay {
                    case let .progress(progress):
                        DSProgressHUD(progress, morph: surfaceMorph)
                            .transition(surfaceTransition)
                    case let .popup(popup):
                        DSStatePopup(popup, morph: surfaceMorph, onAction: onAction)
                            .id(popup.id)
                            .transition(surfaceTransition)
                    case let .toast(toast):
                        DSToastView(toast, morph: toastMorph, onTap: onToastDismiss)
                            .frame(maxHeight: .infinity, alignment: .top)
                            .padding(.top, DSSpacing.s)
                            .transition(.move(edge: .top).combined(with: .opacity))
                            .task(id: toast.id) {
                                await dismissAfterDelay(of: toast)
                            }
                    case nil:
                        EmptyView()
                    }
                }
            }
        }
    }

    private var surfaceMorph: DSGlassMorph {
        DSGlassMorph(id: "ds.overlay.surface", namespace: namespace)
    }

    private var toastMorph: DSGlassMorph {
        DSGlassMorph(id: "ds.overlay.toast", namespace: namespace)
    }

    /// Liquid Glass animates its own appearance and morphs; the fallback scales in like a system alert.
    private var surfaceTransition: AnyTransition {
        if #available(iOS 26.0, *) {
            return .opacity
        }
        return reduceMotion ? .opacity : .scale(scale: 0.92).combined(with: .opacity)
    }

    private func dismissAfterDelay(of toast: DSToastContent) async {
        let seconds = voiceOverEnabled ? toast.duration * 2 : toast.duration
        do {
            try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
            onToastDismiss()
        } catch {
            // Cancelled: the toast was replaced or dismissed early, so there is nothing to do.
        }
    }
}
