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
    
    func testQRCodeGenerationFromMainApp() throws {
        let app = XCUIApplication()
        app.launch()

        let input = app.textViews["qr-input"]
        let generate = app.buttons["generate-qr"]
        XCTAssertTrue(input.waitForExistence(timeout: 5))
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

    func testQRCodeGenerationFromSafari() {
        
        let app = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari")
        app.launch()
        
        XCTContext.runActivity(named: "Go to about:blank page") { _ -> Void in
            let urlBar = app.otherElements["CapsuleNavigationBar?isSelected=true"]
            urlBar.tap()
            let urlField = urlBar.textFields["URL"]
            urlField.typeText("about:blank")
            app.buttons["Go"].tap()
        }
        
        XCTContext.runActivity(named: "Call Share menu") { _ -> Void in
            let shareButton = app.buttons["ShareButton"]
            shareButton.tap()
        }
        
        XCTContext.runActivity(named: "Open QuickshaRe") { _ -> Void in
            let shareList = app.otherElements["ActivityListView"]
            XCTAssert(shareList.waitForExistence(timeout: 2))
            // For some reason it seems impossible to properly specify the correct QuickshaRe button by text, so I can only specify it by index and pray that it can work on CI
            // Ref: https://gist.github.com/AvdLee/719b2de80d74fc503ca1c64a23706d93#gistcomment-3142859
            let button = shareList.cells.allElementsBoundByIndex[2]
            button.tap()
        }
        
        XCTContext.runActivity(named: "Check label and image display") { _ -> Void in
            let view = app.otherElements["Share View"]
            let label = view.staticTexts["about:blank"]
            let image = view.images["QR Image"]
            XCTAssert(view.waitForExistence(timeout: 2))
            XCTAssert(label.exists)
            XCTAssert(image.exists)
        }
        
    }
    
}
