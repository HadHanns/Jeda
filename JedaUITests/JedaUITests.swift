import XCTest

final class JedaUITests: XCTestCase {
    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    @MainActor
    func testOnboardingAcceptanceAndSettingsAccess() throws {
        let app = XCUIApplication()
        app.launchArguments = ["-uitesting"]
        app.launch()

        let acceptButton = app.buttons["onboarding.acceptButton"]
        XCTAssertTrue(acceptButton.waitForExistence(timeout: 5))
        XCTAssertFalse(app.tabBars.firstMatch.exists)

        acceptButton.tap()

        XCTAssertTrue(app.tabBars.firstMatch.waitForExistence(timeout: 5))

        let skipHealthButton = app.buttons["today.skipHealthButton"]
        if skipHealthButton.waitForExistence(timeout: 2) {
            skipHealthButton.tap()
        }

        let tookMedButton = app.buttons["today.tookMedicationButton"]
        XCTAssertTrue(tookMedButton.waitForExistence(timeout: 5))
        tookMedButton.tap()

        let nameField = app.textFields["doseSheet.newMedField"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 5))
        nameField.tap()
        nameField.typeText("Levodopa")

        app.buttons["doseSheet.saveButton"].tap()
        XCTAssertTrue(app.staticTexts["Levodopa"].waitForExistence(timeout: 5))

        let offButton = app.buttons["today.labelOffButton"]
        XCTAssertTrue(offButton.waitForExistence(timeout: 5))
        offButton.tap()

        XCTAssertTrue(app.buttons["today.undoLabelButton"].waitForExistence(timeout: 3))
        app.buttons["today.undoLabelButton"].tap()

        app.buttons["today.labelOnButton"].tap()
        XCTAssertTrue(app.buttons["today.undoLabelButton"].waitForExistence(timeout: 3))

        let timelineTab = app.tabBars.buttons.element(boundBy: 1)
        XCTAssertTrue(timelineTab.exists)
        timelineTab.tap()

        XCTAssertTrue(app.otherElements["timeline.chart"].waitForExistence(timeout: 5))
        app.buttons["timeline.prevDayButton"].tap()
        XCTAssertFalse(app.otherElements["timeline.chart"].exists)
        XCTAssertTrue(app.staticTexts["No records for this day"].waitForExistence(timeout: 5))

        let briefTab = app.tabBars.buttons.element(boundBy: 2)
        XCTAssertTrue(briefTab.exists)
        briefTab.tap()
        XCTAssertTrue(app.buttons["brief.sharePDFButton"].waitForExistence(timeout: 5))

        let settingsTab = app.tabBars.buttons.element(boundBy: 3)
        XCTAssertTrue(settingsTab.exists)
        settingsTab.tap()

        XCTAssertTrue(app.switches["settings.remindersToggle"].waitForExistence(timeout: 5))
    }
}
