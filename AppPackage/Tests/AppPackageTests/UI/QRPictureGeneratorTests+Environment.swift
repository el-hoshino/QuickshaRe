import SwiftUI
import XCTest
@testable import AppPackage

extension QRPictureGeneratorTests {
    func testOnlyTheExistingActionKeepsItsGeneratorAfterRemoval() {
        var environment = EnvironmentValues()
        environment.qrCodeGenerator = QRPictureGenerator()
        let isGeneratorAlive = { [weak generator = environment.qrCodeGenerator] in generator != nil }
        let generateQRCode = environment.generateQRCode

        environment.qrCodeGenerator = nil

        XCTAssertNil(environment.generateQRCode(for: "Draft"))
        XCTAssertTrue(isGeneratorAlive())
        XCTAssertNotNil(generateQRCode(for: "Draft"))
    }
}
