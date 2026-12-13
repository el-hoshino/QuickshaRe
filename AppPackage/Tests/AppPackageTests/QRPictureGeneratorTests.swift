//
//  QRPictureGeneratorTests.swift
//  QRPictureGeneratorTests
//
//  Created by 史翔新 on 2019/12/17.
//  Copyright © 2019 Crazism. All rights reserved.
//

import XCTest
import CoreImage
@testable import AppPackage

@MainActor
final class QRPictureGeneratorTests: XCTestCase {
    func testPictureGeneration() throws {
        let message = "abc"
        let generator = QRPictureGenerator()
        let picture = try XCTUnwrap(generator.qrPicture(for: message))
        let image = picture.uiImage
        add(XCTAttachment(image: image))

        let detector = try XCTUnwrap(CIDetector(ofType: CIDetectorTypeQRCode, context: nil))
        let features = detector.features(in: try XCTUnwrap(CIImage(image: image)))
        let code = try XCTUnwrap(features.first as? CIQRCodeFeature)
        XCTAssertEqual(code.messageString, message)
    }

    func testPayloadBeyondQRCapacityReturnsNil() {
        let generator = QRPictureGenerator()
        XCTAssertNil(generator.qrPicture(for: String(repeating: "🗾", count: 1_000)))
    }
}
