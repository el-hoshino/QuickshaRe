import XCTest
@testable import AppPackage

@MainActor
final class GenerateQRCodeActionTests: XCTestCase {
    func testGenerationRecoversAfterAnOversizedPayload() {
        let generateQRCode = GenerateQRCodeAction(generator: QRPictureGenerator())

        XCTAssertNil(generateQRCode(for: String(repeating: "🗾", count: 1_000)))
        XCTAssertNotNil(generateQRCode(for: "Small enough"))
    }

    #if DEBUG
    func testPreviewReceivesTheOriginalText() {
        var receivedText: String?
        let generateQRCode = GenerateQRCodeAction.preview { text in
            receivedText = text
            return nil
        }

        let text = "  First line\nSecond line  "
        XCTAssertNil(generateQRCode(for: text))
        XCTAssertEqual(receivedText, text)
    }
    #endif
}
