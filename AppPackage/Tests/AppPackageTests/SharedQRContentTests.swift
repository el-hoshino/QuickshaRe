import XCTest
import UniformTypeIdentifiers
import AppPackage

@MainActor
final class SharedQRContentTests: XCTestCase {
    func testLoadsURLAndExplicitUTF8PlainText() async throws {
        let text = "Meet at the east entrance. 入口で待ち合わせ"
        let textProvider = NSItemProvider()
        textProvider.registerDataRepresentation(for: .utf8PlainText, visibility: .all) { complete in
            complete(Data(text.utf8), nil)
            return nil
        }

        let url = try XCTUnwrap(URL(string: "https://example.com"))
        let urlProvider = NSItemProvider(object: url as NSURL)
        let providers = [textProvider, urlProvider, textProvider]
        let contents = await SharedQRContent.read(from: providers)
        XCTAssertEqual(contents, [.url(url), .text(text)])
    }

    func testReadsBothRepresentationsFromOneProvider() async throws {
        let url = try XCTUnwrap(URL(string: "https://example.com/path?query=1"))
        let text = "入口で待ち合わせ"
        let provider = NSItemProvider(object: text as NSString)
        provider.registerDataRepresentation(for: .url, visibility: .all) { complete in
            complete(Data(url.absoluteString.utf8), nil)
            return nil
        }

        let contents = await SharedQRContent.read(from: [provider])
        XCTAssertEqual(contents, [.url(url), .text(text)])
    }

    func testReadsArchivedStringAsURL() async throws {
        let url = try XCTUnwrap(URL(string: "https://example.com/meet?gate=east"))
        let provider = try archivedProvider(for: url.absoluteString as NSString, type: .url)

        let contents = await SharedQRContent.read(from: [provider])
        XCTAssertEqual(contents, [.url(url)])
    }

    func testReadsOnlyStringsFromArchivedUTF16Representations() async throws {
        let text = "入口で待ち合わせ"
        let file = URL(fileURLWithPath: "/tmp/private.txt")
        let providers = try [
            archivedProvider(for: text as NSString, type: .utf16PlainText),
            archivedProvider(for: file as NSURL, type: .utf16PlainText),
        ]

        let contents = await SharedQRContent.read(from: providers)
        XCTAssertEqual(contents, [.text(text)])
    }

    private func archivedProvider(for object: any NSSecureCoding, type: UTType) throws -> NSItemProvider {
        let data = try NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: true)
        let provider = NSItemProvider()
        provider.registerDataRepresentation(for: type, visibility: .all) { complete in
            complete(data, nil)
            return nil
        }
        return provider
    }

    func testIgnoresFileURLAndKeepsTextFromNextProvider() async {
        let file = NSItemProvider(object: URL(fileURLWithPath: "/tmp/private.txt") as NSURL)
        let text = NSItemProvider(object: "Share this instead" as NSString)

        let contents = await SharedQRContent.read(from: [file, text])
        XCTAssertEqual(contents, [.text("Share this instead")])
    }

    func testLoadsUTF16ExternalPlainTextWithoutBOM() async {
        let provider = NSItemProvider()
        provider.registerDataRepresentation(for: .utf16ExternalPlainText, visibility: .all) { complete in
            complete(Data([0x53, 0x17]), nil)
            return nil
        }
        let contents = await SharedQRContent.read(from: [provider])
        XCTAssertEqual(contents, [.text("北")])
    }
}
