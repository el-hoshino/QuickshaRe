//
//  QRPictureGenerator.swift
//  QuickshaRe
//
//  Created by 史翔新 on 2020/01/08.
//  Copyright © 2020 Crazism. All rights reserved.
//

import CoreImage.CIFilterBuiltins

public final class QRPictureGenerator {
    
    let context = CIContext()
    
    public init() {}
        
}

extension QRPictureGenerator: QRCodeGeneratorObject {
    
    public func qrPicture(for text: String) -> Picture {
        qrPictureIfAvailable(for: text)!
    }

    public func qrPictureIfAvailable(for text: String) -> Picture? {
        let filter = CIFilter.qrCodeGenerator()
        filter.correctionLevel = "H"
        filter.message = Data(text.utf8)
        guard let qrCode = filter.outputImage,
              let output = context.createCGImage(qrCode, from: qrCode.extent) else {
            return nil
        }
        return Picture(cgImage: output)
    }
}
