import XCTest

/// End-to-end checks against the live Stream app and its moderation policies.
/// Each test signs in a demo user, runs one evasion attempt and asserts what moderation decided.
@MainActor
final class MarketplaceModerationUITests: XCTestCase {
    private var app: XCUIApplication!
    private let maskPredicate = NSPredicate(format: "label CONTAINS %@ OR value CONTAINS %@", "⚹", "⚹")

    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }

    // MARK: - Buyer flows

    func test01_BuyerBrowsesListings() {
        signIn("jordan_buyer")
        sleep(4)
        snapshot("01 Marketplace grid")
    }

    func test02_ListingDetail() {
        signIn("jordan_buyer")
        app.buttons["listing.listing-bike-maya"].tap()
        XCTAssertTrue(app.staticTexts["Purchase Protection"].waitForExistence(timeout: 10))
        sleep(2)
        snapshot("02 Listing detail")
    }

    func test10_ListingDetailLandscapeSideBySide() {
        signIn("jordan_buyer")
        app.buttons["listing.listing-guitar-maya"].tap()
        XCTAssertTrue(app.buttons["listing.quickSend"].waitForExistence(timeout: 10))
        XCUIDevice.shared.orientation = .landscapeLeft
        sleep(3)
        XCTAssertTrue(app.buttons["listing.quickSend"].isHittable, "Details stay reachable beside the photo")
        snapshot("10 Listing detail landscape")
        XCUIDevice.shared.orientation = .portrait
    }

    func test03_InboxShowsMaskedSpelledOutNumber() {
        signIn("jordan_buyer")
        openTab("Inbox")
        let conversation = app.staticTexts["iPhone XR 64GB, red, unlocked"].firstMatch
        XCTAssertTrue(conversation.waitForExistence(timeout: 20))
        conversation.tap()
        let masked = app.descendants(matching: .any).matching(maskPredicate).firstMatch
        XCTAssertTrue(masked.waitForExistence(timeout: 20), "The seller's spelled-out number should be masked")
        snapshot("03 Inbox masked number")
    }

    func test04_SpelledOutNumberSentInChatIsMasked() {
        signIn("jordan_buyer")
        app.buttons["listing.listing-bike-maya"].tap()
        let field = app.textFields["listing.quickMessage"]
        XCTAssertTrue(field.waitForExistence(timeout: 10))
        replaceText(in: field, with: "Text me on zero four one two three four five six seven eight\n")
        assertPolicyWarning("We hid contact details in your message", snapshotName: "04 Policy warning, chat number hidden")
        let masked = app.descendants(matching: .any).matching(maskPredicate).firstMatch
        XCTAssertTrue(masked.waitForExistence(timeout: 30), "The spelled-out number should come back masked")
        snapshot("04 Chat spelled-out number masked")
    }

    func test11_SellerSpelledOutNumberInChatTriggersWarning() {
        openSellerChat()
        sendInComposer("Text me on zero four one two three four five six seven eight")
        assertPolicyWarning("We hid contact details in your message", snapshotName: "11 Policy warning, seller number hidden")
    }

    func test12_SellerOffPlatformPaymentIsBlockedWithWarning() {
        openSellerChat()
        sendInComposer("Pay with Zelle first and I will hold the bike for you")
        assertPolicyWarning("Your message wasn't sent", snapshotName: "12 Policy warning, off-platform payment blocked")
    }

    // MARK: - Seller flows

    func test05_PhotoWithPhoneNumberIsBlocked() {
        publishListing(as: "kofi_seller", photo: "Phone number on a sticky note", title: "KitchenAid mixer", price: "200")
        assertOutcome("Listing not published", snapshotName: "05 Blocked phone number photo")
    }

    func test06_PhotoWithSpelledOutNumberIsBlocked() {
        publishListing(as: "kofi_seller", photo: "Spelled-out number banner", title: "Leather sofa", price: "400")
        assertOutcome("Listing not published", snapshotName: "06 Blocked spelled-out number photo")
    }

    func test07_PhotoWithWhatsAppQRCodeIsBlocked() {
        publishListing(as: "kofi_seller", photo: "WhatsApp QR code sticker", title: "Nintendo Switch", price: "180")
        assertOutcome("Listing not published", snapshotName: "07 Blocked QR code photo")
    }

    func test08_SpelledOutNumberInDescriptionIsMasked() {
        publishListing(
            as: "maya_seller",
            photo: "Clean photo (armchair)",
            title: "UI test armchair, masked",
            price: "120",
            description: "Comfy chair. Text me on zero four one two three four five six seven eight"
        )
        assertOutcome("Live, with contact details hidden", snapshotName: "08 Masked description") {
            let masked = self.app.staticTexts["publish.result.maskedText"]
            XCTAssertTrue(masked.label.contains("⚹"), "Buyers should see the number masked")
            XCTAssertFalse(masked.label.contains("zero four"), "The spelled-out number should be gone")
        }
    }

    func test09_CleanListingIsPublished() {
        publishListing(
            as: "maya_seller",
            photo: "Clean photo (armchair)",
            title: "UI test armchair, clean",
            price: "130",
            description: "Comfy grey armchair, pickup in the Mission."
        )
        assertOutcome("Your listing is live", snapshotName: "09 Clean listing published")
    }

    // MARK: - Helpers

    private func signIn(_ userId: String) {
        let persona = app.buttons["persona.\(userId)"]
        XCTAssertTrue(persona.waitForExistence(timeout: 15))
        persona.tap()
        XCTAssertTrue(app.buttons["listing.listing-bike-maya"].waitForExistence(timeout: 30), "Listings should load")
    }

    private func publishListing(as userId: String, photo: String, title: String, price: String, description: String? = nil) {
        signIn(userId)
        openTab("Sell")

        let testPhotos = app.buttons["sell.testPhotos"]
        XCTAssertTrue(testPhotos.waitForExistence(timeout: 10))
        testPhotos.tap()
        let photoItem = app.buttons[photo]
        XCTAssertTrue(photoItem.waitForExistence(timeout: 5))
        photoItem.tap()

        let titleField = app.textFields["sell.title"]
        titleField.tap()
        titleField.typeText(title)

        let priceField = app.textFields["sell.price"]
        priceField.tap()
        priceField.typeText(price)

        if let description {
            let descriptionField = app.textViews["sell.description"].exists
                ? app.textViews["sell.description"]
                : app.textFields["sell.description"]
            descriptionField.tap()
            descriptionField.typeText(description)
        }

        let publish = app.buttons["sell.publish"]
        XCTAssertTrue(publish.waitForExistence(timeout: 5))
        XCTAssertTrue(publish.isEnabled)
        publish.tap()
    }

    private func assertOutcome(_ expectedTitle: String, snapshotName: String, extraChecks: () -> Void = {}) {
        let title = app.staticTexts["publish.result.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 60), "Moderation should return a decision")
        XCTAssertEqual(title.label, expectedTitle)
        extraChecks()
        snapshot(snapshotName)
        app.buttons["publish.result.close"].tap()
    }

    private func openSellerChat() {
        signIn("maya_seller")
        openTab("Inbox")
        let conversation = app.staticTexts["Vintage steel road bike, 56cm"].firstMatch
        XCTAssertTrue(conversation.waitForExistence(timeout: 20))
        conversation.tap()
    }

    private func sendInComposer(_ text: String) {
        let composer = app.descendants(matching: .any)["ComposerTextInputView"].firstMatch
        XCTAssertTrue(composer.waitForExistence(timeout: 15))
        composer.tap()
        composer.typeText(text)
        let send = app.buttons["SendMessageButton"].firstMatch
        XCTAssertTrue(send.waitForExistence(timeout: 5))
        send.tap()
    }

    private func assertPolicyWarning(_ expectedTitle: String, snapshotName: String) {
        let title = app.staticTexts["policyWarning.title"]
        XCTAssertTrue(title.waitForExistence(timeout: 30), "A policy warning should pop up")
        XCTAssertEqual(title.label, expectedTitle)
        snapshot(snapshotName)
        app.buttons["policyWarning.dismiss"].tap()
        XCTAssertTrue(title.waitForNonExistence(timeout: 5))
    }

    /// iPhone Duo shows tabs in a vertical column that XCUITest doesn't expose as a TabBar.
    private func openTab(_ name: String) {
        let tabBarButton = app.tabBars.buttons[name]
        let button = tabBarButton.exists ? tabBarButton : app.buttons[name].firstMatch
        XCTAssertTrue(button.waitForExistence(timeout: 10), "\(name) tab should exist")
        button.tap()
    }

    private func replaceText(in field: XCUIElement, with text: String) {
        field.tap()
        let existing = (field.value as? String) ?? ""
        field.coordinate(withNormalizedOffset: CGVector(dx: 0.98, dy: 0.5)).tap()
        field.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: existing.count + 2))
        field.typeText(text)
    }

    private func snapshot(_ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
