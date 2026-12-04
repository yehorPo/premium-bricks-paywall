import SwiftUI

/// Renders the paywall flow its coordinator describes: the screen, plus any sheet it presents.
struct PaywallFlowView: View {
    @ObservedObject var coordinator: PaywallCoordinator

    var body: some View {
        PaywallView(viewModel: coordinator.viewModel)
            .sheet(item: $coordinator.sheet) { sheet in
                switch sheet {
                case let .legalDocument(_, url):
                    SafariView(url: url)
                        .ignoresSafeArea()
                }
            }
    }
}
