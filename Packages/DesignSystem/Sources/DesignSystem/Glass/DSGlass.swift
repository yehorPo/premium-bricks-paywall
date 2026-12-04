import SwiftUI

/// Liquid Glass variants offered by the design system.
public enum DSGlassVariant: Equatable {
    case regular
    case clear
    case tinted(DSTone)
}

/// Links glass surfaces that should morph into each other.
///
/// On iOS 26+ this drives `glassEffectID(_:in:)` inside a `DSGlassContainer`. Earlier systems
/// get a `matchedGeometryEffect` on the fallback material, so the shape still flows between states.
public struct DSGlassMorph {
    public let id: String
    public let namespace: Namespace.ID

    public init(id: String, namespace: Namespace.ID) {
        self.id = id
        self.namespace = namespace
    }
}

public extension View {
    /// Places the view on a Liquid Glass surface (iOS 26+) or on a translucent material fallback.
    ///
    /// The fallback respects Reduce Transparency by switching to an opaque surface;
    /// system Liquid Glass adapts to accessibility settings on its own.
    func dsGlassSurface(
        _ variant: DSGlassVariant = .regular,
        in shape: some Shape,
        isInteractive: Bool = false,
        morph: DSGlassMorph? = nil
    ) -> some View {
        modifier(DSGlassSurfaceModifier(variant: variant, shape: shape, isInteractive: isInteractive, morph: morph))
    }
}

/// Groups glass surfaces so they can blend and morph. A plain pass-through before iOS 26.
public struct DSGlassContainer<Content: View>: View {
    private let spacing: CGFloat?
    private let content: Content

    public init(spacing: CGFloat? = nil, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.content = content()
    }

    public var body: some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer(spacing: spacing) {
                content
            }
        } else {
            content
        }
    }
}

private struct DSGlassSurfaceModifier<GlassShape: Shape>: ViewModifier {
    let variant: DSGlassVariant
    let shape: GlassShape
    let isInteractive: Bool
    let morph: DSGlassMorph?

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency

    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .glassEffect(glass, in: shape)
                .glassMorph(morph)
        } else {
            content
                .background {
                    fallbackSurface
                        .matchedGeometry(morph)
                }
        }
    }

    @available(iOS 26.0, *)
    private var glass: Glass {
        let base: Glass = switch variant {
        case .regular: .regular
        case .clear: .clear
        case let .tinted(tone): .regular.tint(tone.color.opacity(0.35))
        }
        return isInteractive ? base.interactive() : base
    }

    @ViewBuilder private var fallbackSurface: some View {
        if reduceTransparency {
            shape
                .fill(DSColor.surfacePrimary)
                .shadow(color: DSColor.glassShadow, radius: 20, x: 0, y: 8)
        } else {
            shape
                .fill(.ultraThinMaterial)
                .overlay(shape.fill(tint))
                .overlay(shape.stroke(DSColor.glassStroke, lineWidth: 0.75))
                .shadow(color: DSColor.glassShadow, radius: 24, x: 0, y: 10)
        }
    }

    private var tint: Color {
        if case let .tinted(tone) = variant {
            return tone.color.opacity(0.12)
        }
        return .clear
    }
}

private extension View {
    @available(iOS 26.0, *)
    @ViewBuilder
    func glassMorph(_ morph: DSGlassMorph?) -> some View {
        if let morph {
            glassEffectID(morph.id, in: morph.namespace)
        } else {
            self
        }
    }

    @ViewBuilder
    func matchedGeometry(_ morph: DSGlassMorph?) -> some View {
        if let morph {
            matchedGeometryEffect(id: morph.id, in: morph.namespace)
        } else {
            self
        }
    }
}
