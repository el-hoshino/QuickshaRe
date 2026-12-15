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
        let message = "History\n東口で待ち合わせ\n东门见"
        let generator = QRPictureGenerator()
        let picture = try XCTUnwrap(generator.qrPicture(for: message))
        let image = picture.uiImage
        add(XCTAttachment(image: image))

        let detector = try XCTUnwrap(CIDetector(ofType: CIDetectorTypeQRCode, context: nil))
        let features = detector.features(in: try XCTUnwrap(CIImage(image: image)))
        let code = try XCTUnwrap(features.first as? CIQRCodeFeature)
        let decoded = try XCTUnwrap(code.messageString)
        XCTAssertEqual(Array(decoded.utf8), Array(message.utf8))
    }

    func testPayloadBeyondQRCapacityReturnsNil() {
        let generator = QRPictureGenerator()
        XCTAssertNil(generator.qrPicture(for: String(repeating: "🗾", count: 1_000)))
    }
}
