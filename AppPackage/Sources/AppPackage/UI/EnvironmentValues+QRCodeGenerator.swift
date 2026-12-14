import SwiftUI

public extension EnvironmentValues {
    /// The generator supplied by the root of the view hierarchy.
    @Entry var qrCodeGenerator: QRPictureGenerator?
}

extension EnvironmentValues {
    var generateQRCode: GenerateQRCodeAction {
        guard let qrCodeGenerator else { return .emptyAction() }
        return GenerateQRCodeAction(generator: qrCodeGenerator)
    }
}
