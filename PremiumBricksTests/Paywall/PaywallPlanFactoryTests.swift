import Testing
@testable import PremiumBricks

struct PaywallPlanFactoryTests {
    private let sut = PaywallPlanFactory()
    private let monthly = SubscriptionProduct.fixture(
        id: "monthly",
        cents: 1499,
        period: .monthly,
        freeTrial: SubscriptionPeriod(value: 7, unit: .day)
    )
    private let yearly = SubscriptionProduct.fixture(id: "yearly", cents: 12999, period: .yearly)

    @Test func ordersLongestCommitmentFirst() {
        let plans = sut.makePlans(from: [monthly, yearly])

        #expect(plans.map(\.id) == ["yearly", "monthly"])
    }

    @Test func yearlyPlanMatchesTheDesign() throws {
        let plan = try #require(sut.makePlans(from: [monthly, yearly]).first)

        #expect(plan.title == "Yearly")
        #expect(plan.badge == "Best value")
        #expect(plan.price == "$129.99")
        #expect(plan.callToAction == "Continue")
    }

    /// Figma says "Save 30%", but $129.99 vs 12 × $14.99 = $179.88 is a 27.7% saving.
    /// The paywall shows the honest figure, rounded down.
    @Test func yearlyDetailsShowMonthlyEquivalentAndRealSavings() throws {
        let plan = try #require(sut.makePlans(from: [monthly, yearly]).first)

        #expect(plan.details == ["$10.83 / month", "Save 27%"])
    }

    @Test func monthlyPlanMatchesTheDesign() throws {
        let plan = try #require(sut.makePlans(from: [monthly, yearly]).last)

        #expect(plan.title == "Monthly")
        #expect(plan.badge == nil)
        #expect(plan.details == ["7-day free trial, then billed monthly"])
        #expect(plan.price == "$14.99")
        #expect(plan.callToAction == "Start Free Trial")
    }

    @Test func defaultSelectionIsThePlanWithTheTrial() {
        let plans = sut.makePlans(from: [monthly, yearly])

        #expect(sut.defaultSelection(in: plans)?.id == "monthly")
    }

    @Test func defaultSelectionFallsBackToFirstPlan() {
        let plainMonthly = SubscriptionProduct.fixture(id: "monthly", cents: 1499, period: .monthly)
        let plans = sut.makePlans(from: [plainMonthly, yearly])

        #expect(sut.defaultSelection(in: plans)?.id == "yearly")
    }

    @Test func singlePlanGetsNoBadge() {
        #expect(sut.makePlans(from: [yearly]).first?.badge == nil)
    }

    @Test(arguments: [
        (12999, 27), // 27.7% → 27
        (11999, 33), // 33.3% → 33
        (8994, 50) // exactly 50%
    ])
    func savingsAreRoundedDown(yearlyCents: Int, expectedPercent: Int) {
        let yearly = SubscriptionProduct.fixture(id: "yearly", cents: yearlyCents, period: .yearly)

        #expect(sut.savingsPercent(of: yearly, comparedTo: monthly) == expectedPercent)
    }

    @Test func noSavingsClaimWhenYearlyIsNotCheaper() throws {
        let expensiveYearly = SubscriptionProduct.fixture(id: "yearly", cents: 19999, period: .yearly)

        #expect(sut.savingsPercent(of: expensiveYearly, comparedTo: monthly) == nil)
        let plan = try #require(sut.makePlans(from: [monthly, expensiveYearly]).first)
        #expect(plan.details == ["$16.67 / month"])
        #expect(plan.badge == nil)
    }

    @Test func yearlyTrialMentionsYearlyBilling() {
        let trialYearly = SubscriptionProduct.fixture(
            id: "yearly",
            cents: 12999,
            period: .yearly,
            freeTrial: SubscriptionPeriod(value: 2, unit: .week)
        )

        #expect(sut.makePlans(from: [trialYearly]).first?.details == ["14-day free trial, then billed yearly"])
    }
}
