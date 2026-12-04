import Combine
import Foundation
import OSLog

/// How the paywall flow ended.
nonisolated enum PaywallResult: Equatable {
    case purchased(Entitlement)
    case restored(Entitlement)
    case dismissed
}

/// Navigation requests the paywall's view model can make. The view model holds it weakly.
protocol PaywallRouting: AnyObject {
    func openLegalDocument(_ document: LegalDocument)
    func finishPaywall(with result: PaywallResult)
}

/// Owns the paywall flow: builds its module, presents legal documents, and reports how the flow ended.
/// Views never navigate on their own; they observe `sheet`.
final class PaywallCoordinator: ObservableObject, PaywallRouting {
    nonisolated enum Sheet: Identifiable, Equatable {
        case legalDocument(LegalDocument, URL)

        var id: String {
            switch self {
            case let .legalDocument(document, _): document.rawValue
            }
        }
    }

    @Published var sheet: Sheet?

    let viewModel: PaywallViewModel
    var onFinish: ((PaywallResult) -> Void)?

    private let legalLinks: any LegalLinksProviding

    init(moduleBuilder: any PaywallModuleBuilding, legalLinks: any LegalLinksProviding) {
        self.legalLinks = legalLinks
        viewModel = moduleBuilder.makeViewModel()
        viewModel.router = self
    }

    func openLegalDocument(_ document: LegalDocument) {
        Log.navigation.info("Paywall → legal document \(document.rawValue, privacy: .public)")
        sheet = .legalDocument(document, legalLinks.url(for: document))
    }

    func finishPaywall(with result: PaywallResult) {
        Log.navigation.info("Paywall finished: \(String(describing: result), privacy: .public)")
        sheet = nil
        onFinish?(result)
    }
}
