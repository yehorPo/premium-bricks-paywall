import Foundation
import OSLog

protocol AnalyticsService: AnyObject {
    func track(_ event: AnalyticsEvent)
}

/// Product analytics events. One enum keeps event names and parameters consistent and greppable.
nonisolated enum AnalyticsEvent: Equatable {
    case paywallViewed
    case plansLoaded(count: Int)
    case plansFailed(reason: String)
    case planSelected(productID: String)
    case purchaseStarted(productID: String)
    case purchaseSucceeded(productID: String)
    case purchasePending(productID: String)
    case purchaseCancelled(productID: String)
    case purchaseFailed(productID: String, reason: String)
    case restoreStarted
    case restoreSucceeded(productID: String)
    case restoreNothingFound
    case restoreFailed(reason: String)
    case legalDocumentOpened(document: String)
    case paywallClosed

    var name: String {
        switch self {
        case .paywallViewed: "paywall_viewed"
        case .plansLoaded: "paywall_plans_loaded"
        case .plansFailed: "paywall_plans_failed"
        case .planSelected: "paywall_plan_selected"
        case .purchaseStarted: "purchase_started"
        case .purchaseSucceeded: "purchase_succeeded"
        case .purchasePending: "purchase_pending"
        case .purchaseCancelled: "purchase_cancelled"
        case .purchaseFailed: "purchase_failed"
        case .restoreStarted: "restore_started"
        case .restoreSucceeded: "restore_succeeded"
        case .restoreNothingFound: "restore_nothing_found"
        case .restoreFailed: "restore_failed"
        case .legalDocumentOpened: "legal_document_opened"
        case .paywallClosed: "paywall_closed"
        }
    }

    var parameters: [String: String] {
        switch self {
        case .paywallViewed, .restoreStarted, .restoreNothingFound, .paywallClosed:
            [:]
        case let .plansLoaded(count):
            ["count": String(count)]
        case let .plansFailed(reason), let .restoreFailed(reason):
            ["reason": reason]
        case let .planSelected(productID), let .purchaseStarted(productID), let .purchaseSucceeded(productID),
             let .purchasePending(productID), let .purchaseCancelled(productID), let .restoreSucceeded(productID):
            ["product_id": productID]
        case let .purchaseFailed(productID, reason):
            ["product_id": productID, "reason": reason]
        case let .legalDocumentOpened(document):
            ["document": document]
        }
    }
}

/// Analytics stub: writes events to the unified log instead of sending them anywhere.
final class ConsoleAnalyticsService: AnalyticsService {
    func track(_ event: AnalyticsEvent) {
        let parameters = event.parameters
            .sorted { $0.key < $1.key }
            .map { "\($0.key)=\($0.value)" }
            .joined(separator: " ")
        Log.analytics.info("\(event.name, privacy: .public) \(parameters, privacy: .public)")
    }
}
