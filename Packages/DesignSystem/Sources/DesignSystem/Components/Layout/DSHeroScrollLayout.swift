import SwiftUI

/// Reference geometry for `DSHeroScrollLayout`, in points, measured on the design's frame.
public struct DSHeroMetrics: Equatable {
    public let referenceWidth: CGFloat
    public let heroHeight: CGFloat
    public let contentOffset: CGFloat

    public init(referenceWidth: CGFloat, heroHeight: CGFloat, contentOffset: CGFloat) {
        self.referenceWidth = referenceWidth
        self.heroHeight = heroHeight
        self.contentOffset = contentOffset
    }
}

/// Scrolling screen with a full-bleed hero image under the status bar.
///
/// - Content overlaps the hero's faded bottom edge, as in Figma (hero 390 × 270, content from y = 219).
/// - Geometry scales with the screen width, so every iPhone gets the same composition.
/// - Content is at least as tall as the rest of the viewport, so a `Spacer` inside it can pin trailing
///   content to the bottom on tall screens. On short screens the whole page scrolls.
/// - The hero stretches when the page is pulled down.
public struct DSHeroScrollLayout<Content: View>: View {
    private let hero: Image
    private let metrics: DSHeroMetrics
    private let content: Content

    private static var coordinateSpace: String { "DSHeroScrollLayout" }

    public init(hero: Image, metrics: DSHeroMetrics, @ViewBuilder content: () -> Content) {
        self.hero = hero
        self.metrics = metrics
        self.content = content()
    }

    public var body: some View {
        GeometryReader { viewport in
            let scale = viewport.size.width / metrics.referenceWidth
            let contentOffset = metrics.contentOffset * scale
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 0) {
                    StretchyHero(
                        image: hero,
                        height: metrics.heroHeight * scale,
                        coordinateSpace: Self.coordinateSpace
                    )
                    .frame(height: contentOffset, alignment: .top)
                    .zIndex(-1)

                    content
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: max(0, viewport.size.height - contentOffset), alignment: .top)
                }
            }
            .coordinateSpace(name: Self.coordinateSpace)
        }
        .ignoresSafeArea(edges: .vertical)
    }
}

/// Hero image that keeps its top pinned to the screen edge and grows when the scroll view is pulled down.
private struct StretchyHero: View {
    let image: Image
    let height: CGFloat
    let coordinateSpace: String

    var body: some View {
        GeometryReader { proxy in
            let overscroll = max(0, proxy.frame(in: .named(coordinateSpace)).minY)
            image
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: proxy.size.width, height: height + overscroll)
                .clipped()
                .offset(y: -overscroll)
        }
        .accessibilityHidden(true)
    }
}
