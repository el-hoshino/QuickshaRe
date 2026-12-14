//
//  QRCodeGeneratorObject.swift
//  QuickshaRe
//
//  Created by 史 翔新 on 2021/01/28.
//  Copyright © 2021 Crazism. All rights reserved.
//

/// A source of QR code images for the app and its previews.
@MainActor
public protocol QRCodeGeneratorObject: AnyObject, Sendable {
    /// Returns a QR code for the exact text, or `nil` if it cannot be encoded.
    func qrPicture(for text: String) -> Picture?
}
