import DesignSystem
import SwiftUI

/// Renders whatever `AppCoordinator.route` points at and animates between routes.
struct AppCoordinatorView: View {
    @ObservedObject var coordinator: AppCoordinator

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ZStack {
            switch coordinator.route {
            case let .paywall(paywall):
                PaywallFlowView(coordinator: paywall)
                    // A new flow is a new screen: fresh view state, and its `.task` starts the new view model.
                    .id(coordinator.route.id)
                    .transition(reduceMotion ? .opacity : .move(edge: .bottom))
                    .zIndex(1)
            case let .home(membership):
                AppShellView(membership: membership, onShowPlans: coordinator.showPaywall)
                    .transition(.opacity)
            }
        }
        .animation(reduceMotion ? DSMotion.reduced : DSMotion.screen, value: coordinator.route.id)
        .debugMenu(isPresented: $coordinator.isDebugMenuPresented) {
            DebugMenuView(scenarios: coordinator.scenarios, onRestartPaywall: coordinator.showPaywall)
        }
    }
}

private extension View {
    /// Shake the device (⌃⌘Z in Simulator) to open the debug menu. Compiled out of Release builds.
    @ViewBuilder
    func debugMenu(isPresented: Binding<Bool>, @ViewBuilder content: @escaping () -> some View) -> some View {
        #if DEBUG
        onShake { isPresented.wrappedValue = true }
            .sheet(isPresented: isPresented, content: content)
        #else
        self
        #endif
    }
}
