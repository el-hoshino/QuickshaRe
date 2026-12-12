import XCTest
import UniformTypeIdentifiers
import AppPackage

@MainActor
final class SharedQRContentTests: XCTestCase {
    func testLoadsURLAndExplicitUTF8PlainText() async throws {
        let text = "Meet at the east entrance. 入口で待ち合わせ"
        let textProvider = NSItemProvider()
        textProvider.registerDataRepresentation(
            forTypeIdentifier: UTType.utf8PlainText.identifier,
            visibility: .all
        ) { complete in
            complete(Data(text.utf8), nil)
            return nil
        }

        let url = try XCTUnwrap(URL(string: "https://example.com"))
        let urlProvider = NSItemProvider(object: url as NSURL)
        let providers = [textProvider, urlProvider, textProvider]
        let contents = await SharedQRContent.read(from: providers)
        XCTAssertEqual(contents, [.url(url), .text(text)])
    }
    func testLoadsUTF16ExternalPlainTextWithoutBOM() async {
        let provider = NSItemProvider()
        provider.registerDataRepresentation(
            forTypeIdentifier: UTType.utf16ExternalPlainText.identifier,
            visibility: .all
        ) { complete in
            complete(Data([0x53, 0x17]), nil)
            return nil
        }
        let contents = await SharedQRContent.read(from: [provider])
        XCTAssertEqual(contents, [.text("北")])
    }
}
