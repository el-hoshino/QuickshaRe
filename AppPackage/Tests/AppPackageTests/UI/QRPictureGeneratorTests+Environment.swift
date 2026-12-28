import SwiftUI
import Testing
@testable import AppPackage

extension QRPictureGeneratorTests {
    @Test
    func `Only the existing action retains the removed generator`() {
        var environment = EnvironmentValues()
        environment.qrCodeGenerator = QRPictureGenerator()
        let isGeneratorAlive = { [weak generator = environment.qrCodeGenerator] in generator != nil }
        let generateQRCode = environment.generateQRCode

        environment.qrCodeGenerator = nil

        #expect(environment.generateQRCode(for: "Draft") == nil)
        #expect(isGeneratorAlive())
        #expect(generateQRCode(for: "Draft") != nil)
    }
}
