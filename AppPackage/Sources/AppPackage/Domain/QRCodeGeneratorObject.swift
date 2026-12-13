//
//  QRCodeGeneratorObject.swift
//  QuickshaRe
//
//  Created by 史 翔新 on 2021/01/28.
//  Copyright © 2021 Crazism. All rights reserved.
//

import SwiftUI

/// A source of QR code images for the app and its previews.
public protocol QRCodeGeneratorObject: AnyObject {
    /// Returns a QR code for the exact text, or `nil` if it cannot be encoded.
    func qrPicture(for text: String) -> Picture?
}

public extension EnvironmentValues {
    /// The generator supplied by the root of the view hierarchy.
    @Entry var qrCodeGenerator: (any QRCodeGeneratorObject)?
}
