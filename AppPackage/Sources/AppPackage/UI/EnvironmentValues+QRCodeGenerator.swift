import SwiftUI

public extension EnvironmentValues {
    /// The generator supplied by the root of the view hierarchy.
    @Entry var qrCodeGenerator: (any QRCodeGeneratorObject)?
}
