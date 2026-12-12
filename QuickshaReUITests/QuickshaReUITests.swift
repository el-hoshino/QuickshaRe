//
//  QuickshaReUITests.swift
//  QuickshaReUITests
//
//  Created by 史翔新 on 2019/12/17.
//  Copyright © 2019 Crazism. All rights reserved.
//

import XCTest
import CoreImage

@MainActor
class QuickshaReUITests: XCTestCase {
    
    func testQRCodeGenerationFromMainApp() {
        
        let app = XCUIApplication()
        app.launch()
        
        let inputTextField = app.textFields["Type here to input text"]
        let generateButton = app.buttons["Generate"]
        
        XCTContext.runActivity(named: "Check initial screen") { activity -> Void in
            
            XCTAssert(inputTextField.exists)
            XCTAssert(generateButton.exists)
            
            let screenshot = app.screenshot()
            let attachment = XCTAttachment(screenshot: screenshot)
            activity.add(attachment)
            
        }
        
        let testMessage = "Share any text via QR Code! \(UUID())"
        
        XCTContext.runActivity(named: "Check text input") { _ -> Void in
            
            inputTextField.tap()
            inputTextField.typeText(testMessage)
            // For some reason `generateButton.isHittable` becomes false which causes it unable to tap, so a little workaround for it.
            generateButton.hitArea()
            
        }
        
        let label = app.staticTexts[testMessage]
        
        XCTContext.runActivity(named: "Check QR Code output") { activity -> Void in
            
            XCTAssert(label.waitForExistence(timeout: 2))
            
            let screenshot = app.screenshot()
            let attachment = XCTAttachment(screenshot: screenshot)
            activity.add(attachment)
            
            let detector = CIDetector(ofType: CIDetectorTypeQRCode, context: nil)!
            let features = detector.features(in: CIImage(image: screenshot.image)!) as! [CIQRCodeFeature] // swiftlint:disable:this force_cast
            XCTAssertEqual(features[0].messageString, testMessage)
            
        }

        XCTContext.runActivity(named: "Check saved history after relaunch") { _ in
            app.terminate()
            app.launch()

            let history = app.buttons["History"]
            XCTAssertTrue(history.waitForExistence(timeout: 5))
            history.tap()
            XCTAssertTrue(app.navigationBars["History"].waitForExistence(timeout: 5))
            XCTAssertTrue(app.staticTexts[testMessage].waitForExistence(timeout: 5))
        }
        
    }
    
    func testFavoriteQRCanBeReopenedAfterRelaunch() {
        let app = XCUIApplication()
        app.launch()

        let message = "Favorite QR \(UUID())"
        let input = app.textFields["Type here to input text"]
        XCTAssertTrue(input.waitForExistence(timeout: 5))
        input.tap()
        input.typeText(message + "\n")
        app.buttons["Generate"].tap()

        let add = app.buttons["Add to Favorites"]
        XCTAssertTrue(add.waitForExistence(timeout: 5))
        add.tap()
        XCTAssertTrue(app.buttons["Remove from Favorites"].waitForExistence(timeout: 5))

        app.terminate()
        app.launch()

        let favorites = app.buttons["Favorites"]
        XCTAssertTrue(favorites.waitForExistence(timeout: 5))
        favorites.tap()

        let row = app.staticTexts[message]
        XCTAssertTrue(row.waitForExistence(timeout: 5))
        row.tap()

        let remove = app.buttons["Remove from Favorites"]
        XCTAssertTrue(remove.waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts[message].exists)
        remove.tap()

        app.terminate()
        app.launch()
        XCTAssertTrue(favorites.waitForExistence(timeout: 5))
        favorites.tap()
        XCTAssertTrue(app.navigationBars["Favorites"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts[message].exists)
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

private extension XCUIElement {
    
    func hitArea() {
        let coordinate = coordinate(withNormalizedOffset: .zero)
        coordinate.tap()
    }
    
}
