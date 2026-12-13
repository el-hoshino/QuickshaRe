//
//  QuickshaReUITests.swift
//  QuickshaReUITests
//
//  Created by 史翔新 on 2019/12/17.
//  Copyright © 2019 Crazism. All rights reserved.
//

import XCTest
import CoreImage
import UIKit
import UniformTypeIdentifiers

@MainActor
class QuickshaReUITests: XCTestCase {
    
    func testDraftKeepsFocusWhenKeyboardAppears() {
        let app = XCUIApplication()
        app.launch()

        let input = app.textViews["qr-input"]
        XCTAssertTrue(input.waitForExistence(timeout: 5))
        input.tap()
        input.typeText("First line")
        input.typeText("\nSecond line")

        XCTAssertEqual(input.value as? String, "First line\nSecond line")
        let generate = app.buttons["generate-qr"]
        XCTAssertTrue(generate.isEnabled)
        XCTAssertTrue(generate.isHittable)

        let dismiss = app.buttons["dismiss-keyboard"]
        XCTAssertTrue(dismiss.waitForExistence(timeout: 5))
        let keyboard = app.keyboards.firstMatch
        let hadOnscreenKeyboard = keyboard.exists && keyboard.frame.intersects(app.frame)
        dismiss.tap()
        XCTAssertTrue(dismiss.waitForNonExistence(timeout: 5))
        if hadOnscreenKeyboard {
            XCTAssertTrue(keyboard.waitForNonExistence(timeout: 5))
        }

        let saved = app.buttons["Saved"]
        XCTAssertTrue(saved.waitForExistence(timeout: 5))
        XCTAssertTrue(saved.isHittable)
        saved.tap()
        XCTAssertTrue(input.waitForNonExistence(timeout: 5))
        app.buttons["Create"].tap()
        XCTAssertTrue(input.waitForExistence(timeout: 5))
        XCTAssertEqual(input.value as? String, "First line\nSecond line")
    }

    func testOversizedDraftShowsInlineErrorAndCanBeCorrected() {
        let app = XCUIApplication()
        app.launch()

        let input = app.textViews["qr-input"]
        let generate = app.buttons["generate-qr"]
        XCTAssertTrue(input.waitForExistence(timeout: 5))

        func paste(_ text: String) {
            UIPasteboard.general.setItems(
                [[UTType.utf8PlainText.identifier: text]],
                options: [.localOnly: true, .expirationDate: Date().addingTimeInterval(120)]
            )
            app.buttons["Paste"].tap()
            let populated = XCTNSPredicateExpectation(predicate: NSPredicate(format: "value == %@", text), object: input)
            XCTAssertEqual(XCTWaiter.wait(for: [populated], timeout: 5), .completed)
        }

        let title = "Long note \(UUID())"
        let draft = title + "\n" + String(repeating: "Meet at the east entrance. ", count: 150)
        paste(draft)
        generate.tap()

        let error = app.staticTexts["QR code unavailable"]
        XCTAssertTrue(error.waitForExistence(timeout: 5))
        XCTAssertFalse(app.alerts.firstMatch.exists)
        XCTAssertFalse(app.images["QR Image"].exists)
        XCTAssertFalse(app.staticTexts["Ready to scan"].exists)
        XCTAssertFalse(app.buttons["Add to Favorites"].exists)
        attachScreenshot(named: "Oversized draft", of: app)

        app.buttons["Back to input"].tap()
        XCTAssertTrue(input.waitForExistence(timeout: 5))
        XCTAssertEqual(input.value as? String, draft)

        openSaved(in: app)
        XCTAssertFalse(app.staticTexts[title].exists)
        app.buttons["Create"].tap()
        XCTAssertTrue(input.waitForExistence(timeout: 5))
        paste("Short note")
        generate.tap()
        XCTAssertTrue(app.images["QR Image"].waitForExistence(timeout: 5))
        XCTAssertFalse(error.exists)
    }

    func testLargeTextResultKeepsTheSourceReadable() {
        let app = XCUIApplication()
        let contentSize = UIContentSizeCategory.accessibilityExtraExtraExtraLarge
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", contentSize.rawValue]
        app.launch()
        let input = app.textViews["qr-input"]
        XCTAssertTrue(input.waitForExistence(timeout: 5))
        let message = "Hello"
        input.tap()
        input.typeText(message)
        app.buttons["generate-qr"].tap()

        let code = app.images["QR Image"]
        XCTAssertTrue(code.waitForExistence(timeout: 5))
        if input.exists && input.isHittable {
            XCTAssertEqual(input.value as? String, message)
        } else {
            let back = app.buttons["Back to input"]
            XCTAssertTrue(back.waitForExistence(timeout: 5))
            let source = app.staticTexts[message]
            XCTAssertTrue(source.waitForExistence(timeout: 5))
            XCTAssertGreaterThan(source.frame.width, source.frame.height, "The short source should fit on one line.")
            if !source.isHittable || source.frame.maxY > back.frame.minY {
                code.swipeUp()
            }
            XCTAssertTrue(source.isHittable)
            XCTAssertLessThanOrEqual(source.frame.maxY, back.frame.minY)
        }
    }

    func testLandscapeResultKeepsTheCodeClearOfTheBackButton() throws {
        try verifyLandscapeGeneration(contentSize: .large)
    }

    func testLargeTextControlsStayAboveTheLandscapeKeyboard() throws {
        try verifyLandscapeGeneration(contentSize: .accessibilityExtraExtraExtraLarge)
    }

    private func verifyLandscapeGeneration(contentSize: UIContentSizeCategory) throws {
        let device = XCUIDevice.shared
        let previousOrientation = device.orientation
        device.orientation = .landscapeLeft
        defer { device.orientation = previousOrientation == .unknown ? .portrait : previousOrientation }

        let app = XCUIApplication()
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", contentSize.rawValue]
        app.launch()
        let input = app.textViews["qr-input"]
        XCTAssertTrue(input.waitForExistence(timeout: 5))
        let message = "https://github.com/el-hoshino/QuickshaRe"
        input.tap()
        input.typeText(message)
        let generate = app.buttons["generate-qr"]
        XCTAssertTrue(input.isHittable)
        XCTAssertTrue(generate.isHittable)
        let paste = app.buttons["Paste"]
        let dismiss = app.buttons["dismiss-keyboard"]
        XCTAssertTrue(dismiss.isHittable)
        XCTAssertFalse(dismiss.frame.intersects(paste.frame))
        XCTAssertFalse(paste.frame.intersects(input.frame))
        let keyboard = app.keyboards.firstMatch
        let isKeyboardVisible = keyboard.waitForExistence(timeout: 5) && keyboard.frame.intersects(app.frame)
        if contentSize.isAccessibilityCategory {
            try XCTSkipUnless(isKeyboardVisible, "This test requires the onscreen keyboard.")
        }
        if isKeyboardVisible {
            XCTAssertLessThanOrEqual(input.frame.maxY, keyboard.frame.minY)
            XCTAssertLessThanOrEqual(generate.frame.maxY, keyboard.frame.minY)
        }
        generate.tap()

        let code = app.images["QR Image"]
        let back = app.buttons["Back to input"]
        XCTAssertTrue(code.waitForExistence(timeout: 5))
        XCTAssertGreaterThan(app.frame.width, app.frame.height)
        if input.exists && input.isHittable {
            XCTAssertFalse(code.frame.intersects(input.frame))
        } else {
            XCTAssertTrue(back.waitForExistence(timeout: 5))
            XCTAssertLessThanOrEqual(code.frame.maxY, back.frame.minY)
        }
        let screenshot = XCUIScreen.main.screenshot()
        let image = try XCTUnwrap(CIImage(image: screenshot.image))
        let detector = try XCTUnwrap(CIDetector(ofType: CIDetectorTypeQRCode, context: nil))
        let values = detector.features(in: image).compactMap { ($0 as? CIQRCodeFeature)?.messageString }
        XCTAssertTrue(values.contains(message))
        attachScreenshot(screenshot, named: "Landscape result")
    }

    func testQRCodeGenerationFromMainApp() throws {
        let app = XCUIApplication()
        app.launch()

        let input = app.textViews["qr-input"]
        let generate = app.buttons["generate-qr"]
        XCTAssertTrue(input.waitForExistence(timeout: 5))
        XCTAssertEqual(input.value as? String, "")
        XCTAssertFalse(generate.isEnabled)
        attachScreenshot(named: "Create", of: app)

        let message = "Share any text via QR Code!\nMeet at the east entrance."
        input.tap()
        input.typeText(message)
        generate.tap()

        XCTAssertTrue(app.staticTexts["Ready to scan"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts[message].exists)
        attachScreenshot(named: "QR result", of: app)

        let detector = try XCTUnwrap(CIDetector(ofType: CIDetectorTypeQRCode, context: nil))
        let image = try XCTUnwrap(CIImage(image: app.screenshot().image))
        let codes = detector.features(in: image).compactMap { ($0 as? CIQRCodeFeature)?.messageString }
        XCTAssertTrue(codes.contains(message))

        app.buttons["Back to input"].tap()
        XCTAssertTrue(input.waitForExistence(timeout: 5))
        XCTAssertEqual(input.value as? String, message)

        generate.tap()
        XCTAssertTrue(app.images["QR Image"].waitForExistence(timeout: 5))
        app.navigationBars.buttons["Back"].tap()
        XCTAssertTrue(input.waitForExistence(timeout: 5))
        XCTAssertEqual(input.value as? String, message)
        XCTAssertTrue(app.buttons["Saved"].isHittable)

        app.terminate()
        app.launch()
        openSaved(in: app)
        XCTAssertTrue(app.staticTexts["Share any text via QR Code!"].waitForExistence(timeout: 5))
        attachScreenshot(named: "Saved history", of: app)
    }

    func testEmptyFavoritesCanSwitchBackToHistory() {
        let app = XCUIApplication()
        app.launchArguments += ["-FavoriteQRContents", "()"]
        app.launch()
        openSaved(in: app)

        app.buttons["Favorites"].tap()
        let viewHistory = app.buttons["View History"]
        XCTAssertTrue(viewHistory.waitForExistence(timeout: 5))
        viewHistory.tap()

        XCTAssertTrue(app.buttons["History"].isSelected)
        XCTAssertFalse(viewHistory.exists)
    }

    func testFavoriteQRCanBeReopenedAfterRelaunch() {
        let app = XCUIApplication()
        app.launch()

        let message = "Favorite QR \(UUID())"
        let input = app.textViews["qr-input"]
        XCTAssertTrue(input.waitForExistence(timeout: 5))
        input.tap()
        input.typeText(message)
        app.buttons["generate-qr"].tap()

        let add = app.buttons["Add to Favorites"]
        XCTAssertTrue(add.waitForExistence(timeout: 5))
        add.tap()
        XCTAssertTrue(app.buttons["Remove from Favorites"].exists)

        app.terminate()
        app.launch()
        openSaved(in: app)
        app.buttons["Favorites"].tap()

        let row = app.staticTexts[message]
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.tap()

        let remove = app.buttons["Remove from Favorites"]
        XCTAssertTrue(remove.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts[message].exists)
        remove.tap()

        app.terminate()
        app.launch()
        openSaved(in: app)
        app.buttons["Favorites"].tap()
        XCTAssertFalse(app.staticTexts[message].exists)
    }

    func testCanPasteURLOnlyClipboardItem() throws {
        let app = XCUIApplication()
        app.launch()

        let clipboard = UIPasteboard.general
        let url = try XCTUnwrap(URL(string: "https://github.com/el-hoshino/QuickshaRe"))
        clipboard.setItems(
            [[UTType.url.identifier: url]],
            options: [.localOnly: true, .expirationDate: Date().addingTimeInterval(120)]
        )

        let paste = app.buttons["Paste"]
        XCTAssertTrue(paste.waitForExistence(timeout: 5))
        XCTAssertTrue(paste.isEnabled)
        paste.tap()

        let input = app.textViews["qr-input"]
        let predicate = NSPredicate(format: "value == %@", url.absoluteString)
        let populated = XCTNSPredicateExpectation(predicate: predicate, object: input)
        XCTAssertEqual(XCTWaiter.wait(for: [populated], timeout: 5), .completed)
        XCTAssertTrue(app.buttons["generate-qr"].isEnabled)
        app.buttons["generate-qr"].tap()
        XCTAssertTrue(app.staticTexts["Ready to scan"].waitForExistence(timeout: 5))
        let detector = try XCTUnwrap(CIDetector(ofType: CIDetectorTypeQRCode, context: nil))
        let screenshot = app.screenshot()
        let image = try XCTUnwrap(CIImage(image: screenshot.image))
        let codes = detector.features(in: image).compactMap { ($0 as? CIQRCodeFeature)?.messageString }
        XCTAssertTrue(codes.contains(url.absoluteString))
        attachScreenshot(named: "URL result", of: app)
    }

    private func openSaved(in app: XCUIApplication) {
        let saved = app.buttons["Saved"]
        XCTAssertTrue(saved.waitForExistence(timeout: 5))
        saved.tap()
        XCTAssertTrue(app.navigationBars["Saved"].waitForExistence(timeout: 5))
    }

    private func attachScreenshot(named name: String, of app: XCUIApplication) {
        attachScreenshot(app.screenshot(), named: name)
    }

    private func attachScreenshot(_ screenshot: XCUIScreenshot, named name: String) {
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func testQRCodeGenerationFromSafari() throws {
        let safari = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari")
        let url = try XCTUnwrap(URL(string: "https://example.com/?quickshare-test=\(UUID())"))
        safari.open(url)

        let shareButton = safari.buttons["ShareButton"]
        if shareButton.isHittable {
            shareButton.tap()
        } else {
            let address = safari.textFields["TabBarItemTitle"]
            XCTAssertTrue(address.waitForExistence(timeout: 10))
            address.press(forDuration: 0.7)
            let shareAction = safari.buttons.matching(
                NSPredicate(format: "label IN %@", ["Share", "共有"])
            ).firstMatch
            XCTAssertTrue(shareAction.waitForExistence(timeout: 5))
            shareAction.tap()
        }

        let shareAction = safari.descendants(matching: .any).matching(
            NSPredicate(format: "label IN %@", ["QuickshaRe", "Share via QR"])
        ).firstMatch
        XCTAssertTrue(shareAction.waitForExistence(timeout: 5))
        shareAction.tap()

        let result = safari.staticTexts["Scan to share"]
        XCTAssertTrue(result.waitForExistence(timeout: 10))
        XCTAssertTrue(safari.staticTexts[url.absoluteString].exists)
        XCTAssertTrue(safari.images["QR Image"].exists)
        attachScreenshot(named: "Safari share extension", of: safari)
        safari.buttons["Close"].tap()
        XCTAssertTrue(result.waitForNonExistence(timeout: 5))

        let app = XCUIApplication()
        app.launch()
        openSaved(in: app)
        let historyRow = app.descendants(matching: .any).matching(identifier: url.absoluteString).firstMatch
        XCTAssertTrue(historyRow.waitForExistence(timeout: 5))
        historyRow.tap()
        XCTAssertTrue(app.staticTexts[url.absoluteString].waitForExistence(timeout: 5))
    }
}
