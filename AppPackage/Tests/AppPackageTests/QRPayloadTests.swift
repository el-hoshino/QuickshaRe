import XCTest
@testable import AppPackage

@MainActor
final class QRPayloadTests: XCTestCase {
    func testSavedURLUsesPathOrHostForTitle() {
        let page = QRPayload("https://example.com/events/meet")
        XCTAssertEqual(page.rowTitle, "meet")
        XCTAssertEqual(page.rowSubtitle, "example.com/events/meet")

        let home = QRPayload("https://example.com/")
        XCTAssertEqual(home.rowTitle, "example.com")
    }

    func testEditingACopyRecomputesTheInferredKindAndLabels() {
        let original = QRPayload("https://example.com")
        var copy = original
        copy.text = "Meet at the station\nEast entrance"

        XCTAssertEqual(original.kind, .url)
        XCTAssertEqual(copy.kind, .text)
        XCTAssertEqual(copy.rowTitle, "Meet at the station")
        XCTAssertEqual(copy.rowSubtitle, "East entrance")
    }

    func testTextRepresentationKeepsItsKindEvenWhenItLooksLikeAURL() {
        let text = QRPayload("https://example.com", kind: .text)
        XCTAssertEqual(text.kind, .text)
        XCTAssertEqual(text.rowTitle, text.text)
    }

    func testWebURLRequiresAHost() {
        XCTAssertEqual(QRPayload("https:missing-host").kind, .text)
    }
}
