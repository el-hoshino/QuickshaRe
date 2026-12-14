import ViewInspector
import XCTest
@testable import AppPackage

@MainActor
final class ShareQRCodeViewTests: XCTestCase {
    func testScanHeadingUsesTheSharedContentTypeEvenForIdenticalValues() throws {
        let url = try XCTUnwrap(URL(string: "https://example.com"))
        let picture = try XCTUnwrap(QRPictureGenerator().qrPicture(for: url.absoluteString))
        let link = ShareQRCodeView.Item(content: .url(url), picture: picture)
        let text = ShareQRCodeView.Item(content: .text(url.absoluteString), picture: picture)

        let linkView = ShareQRCodeView(items: [link], onClose: {})
        let textView = ShareQRCodeView(items: [text], onClose: {})
        _ = try linkView.inspect().find(text: "Scan to open the link")
        _ = try textView.inspect().find(text: "Scan to read the text")
    }
}
