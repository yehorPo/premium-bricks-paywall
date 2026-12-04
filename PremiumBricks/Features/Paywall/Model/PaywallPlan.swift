import Foundation

/// A display-ready subscription option: copy and prices already formatted.
nonisolated struct PaywallPlan: Identifiable, Equatable {
    let id: String
    let title: String
    let badge: String?
    /// Secondary line segments, shown separated by a hairline ("$10.83 / month | Save 27%").
    let details: [String]
    let price: String
    /// Title of the purchase button while this plan is selected.
    let callToAction: String
    let product: SubscriptionProduct
}
