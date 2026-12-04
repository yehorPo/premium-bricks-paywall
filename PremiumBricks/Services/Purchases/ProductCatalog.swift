import Foundation

/// Products served by the stub store: the two plans from the Figma design, priced in USD.
nonisolated enum ProductCatalog {
    static let yearlyID = "com.example.premiumbricks.yearly"
    static let monthlyID = "com.example.premiumbricks.monthly"

    private static let usd = Decimal.FormatStyle.Currency(code: "USD", locale: Locale(identifier: "en_US"))

    /// Monthly comes first on purpose: display order is decided by the paywall, not by the store.
    static let products: [SubscriptionProduct] = [
        SubscriptionProduct(
            id: monthlyID,
            displayName: "Premium Bricks Monthly",
            price: Decimal(cents: 1499),
            priceFormatStyle: usd,
            period: .monthly,
            freeTrial: SubscriptionPeriod(value: 7, unit: .day)
        ),
        SubscriptionProduct(
            id: yearlyID,
            displayName: "Premium Bricks Yearly",
            price: Decimal(cents: 12999),
            priceFormatStyle: usd,
            period: .yearly,
            freeTrial: nil
        )
    ]
}

extension Decimal {
    /// Exact decimal from an integer amount of cents, avoiding binary floating-point literals.
    nonisolated init(cents: Int) {
        self.init(sign: cents < 0 ? .minus : .plus, exponent: -2, significand: Decimal(abs(cents)))
    }
}
