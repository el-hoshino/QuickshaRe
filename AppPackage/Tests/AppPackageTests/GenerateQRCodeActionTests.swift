import Testing
@testable import AppPackage

@MainActor
struct GenerateQRCodeActionTests {
    @Test
    func `Generation recovers after an oversized payload`() {
        let generateQRCode = GenerateQRCodeAction(generator: QRPictureGenerator())

        #expect(generateQRCode(for: String(repeating: "🗾", count: 1_000)) == nil)
        #expect(generateQRCode(for: "Small enough") != nil)
    }

    #if DEBUG
    @Test
    func `The preview receives the original text`() {
        var receivedText: String?
        let generateQRCode = GenerateQRCodeAction.preview { text in
            receivedText = text
            return nil
        }

        let text = "  First line\nSecond line  "
        #expect(generateQRCode(for: text) == nil)
        #expect(receivedText == text)
    }
    #endif
}
