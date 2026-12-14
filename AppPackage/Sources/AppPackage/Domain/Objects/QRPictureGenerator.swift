//
//  QRPictureGenerator.swift
//  QuickshaRe
//
//  Created by 史翔新 on 2020/01/08.
//  Copyright © 2020 Crazism. All rights reserved.
//

import CoreImage.CIFilterBuiltins

// Keep this class nonisolated and apply @MainActor only to qrPicture(for:).
// The Swift runtime on iOS 26.0 can crash when an isolated deinitializer runs
// outside a task (https://github.com/swiftlang/swift/issues/88036).

/// Generates QR codes with high error correction, reusing a Core Image context.
public nonisolated final class QRPictureGenerator: Sendable {
    private let context: CIContext = .init()

    /// Creates a generator for repeated use.
    public init() {}

    /// Returns a QR code for the UTF-8 representation of `text`, or `nil` if generation fails.
    @MainActor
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
