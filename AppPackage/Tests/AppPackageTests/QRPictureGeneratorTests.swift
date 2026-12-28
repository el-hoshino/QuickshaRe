//
//  QRPictureGeneratorTests.swift
//  QRPictureGeneratorTests
//
//  Created by 史翔新 on 2019/12/17.
//  Copyright © 2019 Crazism. All rights reserved.
//

import CoreImage
import Testing
import UIKit
@testable import AppPackage

@MainActor
struct QRPictureGeneratorTests {
    @Test
    func `A generated QR code preserves the UTF-8 bytes`() throws {
        let message = "History\n東口で待ち合わせ\n东门见"
        let generator = QRPictureGenerator()
        let picture = try #require(generator.qrPicture(for: message))
        let image = picture.uiImage
        Attachment.record(image, named: "QR code")

        let detector = try #require(CIDetector(ofType: CIDetectorTypeQRCode, context: nil))
        let features = detector.features(in: try #require(CIImage(image: image)))
        let code = try #require(features.first as? CIQRCodeFeature)
        let decoded = try #require(code.messageString)
        #expect(Array(decoded.utf8) == Array(message.utf8))
    }

    @Test
    func `A payload beyond QR capacity returns nil`() {
        let generator = QRPictureGenerator()
        #expect(generator.qrPicture(for: String(repeating: "🗾", count: 1_000)) == nil)
    }
}
