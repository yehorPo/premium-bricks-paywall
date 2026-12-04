import XCTest

/// End-to-end checks of the paywall states, driven through launch arguments. The stub store answers
/// instantly, so the tests wait on elements, never on time.
final class PaywallUITests: XCTestCase {
    private enum ID {
        static let title = "paywall.title"
        static let purchase = "paywall.purchase"
        static let close = "paywall.close"
        static let restore = "paywall.restore"
        static let plansError = "paywall.plans.error"
        static let yearly = "paywall.plan.com.example.premiumbricks.yearly"
        static let monthly = "paywall.plan.com.example.premiumbricks.monthly"
        static let homeTitle = "home.title"
    }

    private let timeout: TimeInterval = 5

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testLaunchShowsPaywallWithMonthlyTrialPreselected() {
        let app = launch()

        XCTAssertTrue(app.staticTexts[ID.title].waitForExistence(timeout: timeout))
        XCTAssertTrue(app.buttons[ID.yearly].waitForExistence(timeout: timeout))
        XCTAssertTrue(app.buttons[ID.monthly].isSelected)
        XCTAssertEqual(app.buttons[ID.purchase].label, "Start Free Trial")
    }

    /// VoiceOver reads each plan card and feature row as one element, without asset names or the radio glyph.
    @MainActor
    func testCardsAndFeatureRowsReadAsSingleElements() {
        let app = launch()
        XCTAssertTrue(app.buttons[ID.yearly].waitForExistence(timeout: timeout))

        XCTAssertEqual(app.buttons[ID.yearly].label, "Yearly, Best value, $10.83 / month, Save 27%, $129.99")
        XCTAssertFalse(app.buttons[ID.yearly].isSelected)
        XCTAssertTrue(app.staticTexts["500+ curated pieces, Hand-picked for each build set"].exists)
        XCTAssertFalse(app.images["icon-bricks"].exists, "Feature icons are decorative and must not carry their asset name")
    }

    @MainActor
    func testSelectingYearlySwitchesTheCallToAction() {
        let app = launch()
        let yearly = app.buttons[ID.yearly]
        XCTAssertTrue(yearly.waitForExistence(timeout: timeout))

        yearly.tap()

        XCTAssertTrue(yearly.isSelected)
        XCTAssertEqual(app.buttons[ID.purchase].label, "Continue")
    }

    @MainActor
    func testSuccessfulPurchaseLeadsToPremiumHome() {
        let app = launch()
        tapPurchase(in: app)

        let startBuilding = app.buttons["Start Building"]
        XCTAssertTrue(startBuilding.waitForExistence(timeout: timeout))
        app.buttons[ID.close].coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()
        XCTAssertTrue(startBuilding.exists, "The scrim must swallow taps meant for the screen below")
        startBuilding.tap()

        XCTAssertTrue(app.staticTexts[ID.homeTitle].waitForExistence(timeout: timeout))
        XCTAssertEqual(app.staticTexts[ID.homeTitle].label, "You're a Premium Builder")
    }

    @MainActor
    func testCancelledPurchaseShowsToastAndKeepsPaywall() {
        let app = launch(purchase: "cancelled")
        tapPurchase(in: app)

        XCTAssertTrue(app.buttons["Purchase cancelled"].waitForExistence(timeout: timeout))
        XCTAssertTrue(app.buttons[ID.purchase].isHittable)
    }

    @MainActor
    func testFailedPurchaseOffersRetry() {
        let app = launch(purchase: "failure")
        tapPurchase(in: app)

        XCTAssertTrue(app.staticTexts["Purchase Failed"].waitForExistence(timeout: timeout))
        XCTAssertTrue(app.buttons["Try Again"].exists)
        app.buttons["Cancel"].tap()

        XCTAssertTrue(app.buttons[ID.purchase].waitForExistence(timeout: timeout))
    }

    @MainActor
    func testRestrictedPaymentsOnlyOfferAcknowledgement() {
        let app = launch(purchase: "notAllowed")
        tapPurchase(in: app)

        XCTAssertTrue(app.staticTexts["Purchase Failed"].waitForExistence(timeout: timeout))
        XCTAssertFalse(app.buttons["Try Again"].exists, "Retrying can't lift a Screen Time restriction")
        app.buttons["OK"].tap()

        XCTAssertTrue(app.buttons[ID.purchase].waitForExistence(timeout: timeout))
    }

    @MainActor
    func testPendingPurchaseExplainsApproval() {
        let app = launch(purchase: "pending")
        tapPurchase(in: app)

        XCTAssertTrue(app.staticTexts["Waiting for Approval"].waitForExistence(timeout: timeout))
    }

    @MainActor
    func testPlansFailureShowsInlineErrorAndDisablesPurchase() {
        let app = launch(products: "failure")

        XCTAssertTrue(app.staticTexts["Couldn't load plans"].waitForExistence(timeout: timeout))
        XCTAssertTrue(app.buttons["Try Again"].exists)
        XCTAssertFalse(app.buttons[ID.purchase].isEnabled)
    }

    @MainActor
    func testRestoreWithNothingToRestore() {
        let app = launch(restore: "nothingToRestore")
        let restore = app.buttons[ID.restore]
        XCTAssertTrue(restore.waitForExistence(timeout: timeout))

        restore.tap()

        XCTAssertTrue(app.staticTexts["Nothing to Restore"].waitForExistence(timeout: timeout))
        app.buttons["OK"].tap()
        XCTAssertTrue(app.buttons[ID.restore].waitForExistence(timeout: timeout))
    }

    @MainActor
    func testCloseLeadsToFreeHome() {
        let app = launch()
        let close = app.buttons[ID.close]
        XCTAssertTrue(close.waitForExistence(timeout: timeout))

        close.tap()

        XCTAssertTrue(app.staticTexts[ID.homeTitle].waitForExistence(timeout: timeout))
        XCTAssertEqual(app.staticTexts[ID.homeTitle].label, "Free Plan")
    }

    // MARK: - Helpers

    @MainActor
    private func launch(
        products: String = "success",
        purchase: String = "success",
        restore: String = "success"
    ) -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = [
            "-PBLatency", "instant",
            "-PBProductsScenario", products,
            "-PBPurchaseScenario", purchase,
            "-PBRestoreScenario", restore
        ]
        app.launch()
        return app
    }

    @MainActor
    private func tapPurchase(in app: XCUIApplication) {
        let monthly = app.buttons[ID.monthly]
        XCTAssertTrue(monthly.waitForExistence(timeout: timeout), "Plans never loaded")
        app.buttons[ID.purchase].tap()
    }
}
