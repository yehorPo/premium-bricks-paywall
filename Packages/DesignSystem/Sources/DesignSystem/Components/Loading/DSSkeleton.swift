import SwiftUI

public extension View {
    /// Swaps the view for a rounded placeholder bone of exactly the same size.
    func dsSkeleton(_ isActive: Bool = true) -> some View {
        modifier(DSSkeletonModifier(isActive: isActive))
    }

    /// Sweeps a highlight across the opaque parts of the view (usually a group of `dsSkeleton` bones).
    /// Static when Reduce Motion is on.
    func dsShimmer(_ isActive: Bool = true) -> some View {
        modifier(DSShimmerModifier(isActive: isActive))
    }
}

private struct DSSkeletonModifier: ViewModifier {
    let isActive: Bool

    func body(content: Content) -> some View {
        if isActive {
            content
                .opacity(0)
                .overlay(
                    RoundedRectangle(cornerRadius: DSRadius.badge / 2, style: .continuous)
                        .fill(DSColor.skeleton)
                        .padding(.vertical, DSSpacing.xxxs)
                )
                .accessibilityHidden(true)
        } else {
            content
        }
    }
}

private struct DSShimmerModifier: ViewModifier {
    let isActive: Bool

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private static let period: TimeInterval = 1.4
    private static let bandFraction: CGFloat = 0.45

    func body(content: Content) -> some View {
        if isActive, !reduceMotion {
            content.overlay(
                TimelineView(.animation) { timeline in
                    GeometryReader { proxy in
                        let width = proxy.size.width
                        let band = width * Self.bandFraction
                        let elapsed = timeline.date.timeIntervalSinceReferenceDate
                        let progress = CGFloat(elapsed.truncatingRemainder(dividingBy: Self.period) / Self.period)
                        LinearGradient(
                            colors: [.clear, DSColor.shimmerHighlight, .clear],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .frame(width: band)
                        .offset(x: -band + progress * (width + band))
                    }
                }
                .mask(content)
                .allowsHitTesting(false)
            )
        } else {
            content
        }
    }
}
