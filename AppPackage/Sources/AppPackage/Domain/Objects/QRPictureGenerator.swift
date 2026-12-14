//
//  QRPictureGenerator.swift
//  QuickshaRe
//
//  Created by 史翔新 on 2020/01/08.
//  Copyright © 2020 Crazism. All rights reserved.
//

import CoreImage.CIFilterBuiltins

/// Generates QR codes with high error correction, reusing a Core Image context.
public final class QRPictureGenerator {
    private let context: CIContext = .init()

    /// Creates a generator for repeated use.
    public init() {}

    // Remove this deinit when dropping iOS 26 support.
    // An implicit isolated deinitializer can crash outside a task (swiftlang/swift#88036).
    deinit {}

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
