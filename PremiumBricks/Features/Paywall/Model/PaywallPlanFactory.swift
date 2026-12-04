import Foundation

/// Turns store products into display-ready plans. Pure and deterministic, so the business rules behind
/// the copy (ordering, "Best value", savings, trial wording, button title) are unit-tested in isolation.
nonisolated struct PaywallPlanFactory {
    func makePlans(from products: [SubscriptionProduct]) -> [PaywallPlan] {
        let bestValueID = products.count > 1 ? cheapestPerMonth(in: products)?.id : nil
        let monthlyReference = products.first { $0.period == .monthly }

        return products
            // Longest commitment first, as in the design: Yearly above Monthly.
            .sorted { ($0.period.months ?? 0) > ($1.period.months ?? 0) }
            .map { product in
                PaywallPlan(
                    id: product.id,
                    title: title(for: product),
                    badge: product.id == bestValueID ? PaywallStrings.bestValue : nil,
                    details: details(for: product, monthlyReference: monthlyReference),
                    price: product.displayPrice,
                    callToAction: product.freeTrial == nil ? PaywallStrings.continue : PaywallStrings.startFreeTrial,
                    product: product
                )
            }
    }

    /// The design's first screen preselects the plan with the free trial; otherwise the first plan.
    func defaultSelection(in plans: [PaywallPlan]) -> PaywallPlan? {
        plans.first { $0.product.freeTrial != nil } ?? plans.first
    }

    /// Whole-percent saving of `product` versus paying `monthly` for the same span, rounded down so the
    /// claim is never overstated. `nil` when the products can't be compared or there's no saving.
    func savingsPercent(of product: SubscriptionProduct, comparedTo monthly: SubscriptionProduct) -> Int? {
        guard
            let months = product.period.months, months > 1,
            let monthlyMonths = monthly.period.months, monthlyMonths > 0
        else { return nil }

        let fullPrice = monthly.price / Decimal(monthlyMonths) * Decimal(months)
        guard fullPrice > 0 else { return nil }

        let percent = NSDecimalNumber(decimal: (1 - product.price / fullPrice) * 100).doubleValue
        let wholePercent = Int(percent.rounded(.down))
        return wholePercent > 0 ? wholePercent : nil
    }

    // MARK: - Private

    private func title(for product: SubscriptionProduct) -> String {
        switch product.period {
        case .yearly: PaywallStrings.yearly
        case .monthly: PaywallStrings.monthly
        default: product.displayName
        }
    }

    private func details(for product: SubscriptionProduct, monthlyReference: SubscriptionProduct?) -> [String] {
        if let trial = product.freeTrial {
            return [trialDescription(days: trial.approximateDays, period: product.period)]
        }

        guard let months = product.period.months, months > 1 else { return [] }

        let perMonth = (product.price / Decimal(months)).formatted(product.priceFormatStyle)
        var segments = [PaywallStrings.pricePerMonth(perMonth)]
        if let monthly = monthlyReference, let percent = savingsPercent(of: product, comparedTo: monthly) {
            let formatted = (Double(percent) / 100).formatted(.percent.precision(.fractionLength(0)))
            segments.append(PaywallStrings.savings(formatted))
        }
        return segments
    }

    private func trialDescription(days: Int, period: SubscriptionPeriod) -> String {
        period.unit == .year ? PaywallStrings.trialThenYearly(days: days) : PaywallStrings.trialThenMonthly(days: days)
    }

    private func cheapestPerMonth(in products: [SubscriptionProduct]) -> SubscriptionProduct? {
        products
            .compactMap { product in product.period.months.map { (product, product.price / Decimal($0)) } }
            .min { $0.1 < $1.1 }?
            .0
    }
}
