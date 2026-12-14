//
//  QRPictureGenerator.swift
//  QuickshaRe
//
//  Created by 史翔新 on 2020/01/08.
//  Copyright © 2020 Crazism. All rights reserved.
//

import CoreImage.CIFilterBuiltins

/// Generates QR codes with high error correction, reusing a Core Image context.
public final class QRPictureGenerator: QRCodeGeneratorObject {
    private let context: CIContext = .init()

    /// Creates a generator for repeated use.
    public init() {}

    // No cleanup needs the main actor. In iOS 26.0, Swift can crash when it
    // runs an isolated deinitializer outside a task (swiftlang/swift#88036).
    nonisolated deinit {}

    /// Returns a QR code for the UTF-8 representation of `text`, or `nil` if generation fails.
    public func qrPicture(for text: String) -> Picture? {
        let filter = CIFilter.qrCodeGenerator()
        filter.correctionLevel = "H"
        filter.message = Data(text.utf8)
        guard let qrCode = filter.outputImage,
              let image = context.createCGImage(qrCode, from: qrCode.extent) else {
            return nil
        }
        return Picture(cgImage: image)
    }
}
