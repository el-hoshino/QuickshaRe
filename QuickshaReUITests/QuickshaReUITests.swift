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
        XCTAssertTrue(app.buttons["generate-qr"].isEnabled)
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
        let attachment = XCTAttachment(screenshot: app.screenshot())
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
