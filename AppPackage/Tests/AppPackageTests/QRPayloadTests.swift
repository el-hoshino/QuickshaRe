import Testing
@testable import AppPackage

@MainActor
struct QRPayloadTests {
    @Test
    func `A saved URL uses its last path component or host as its title`() {
        let page = QRPayload("https://example.com/events/meet")
        #expect(page.rowTitle == "meet")
        #expect(page.rowSubtitle == "example.com/events/meet")

        let home = QRPayload("https://example.com/")
        #expect(home.rowTitle == "example.com")
    }

    @Test
    func `Editing a copy recomputes its kind and labels`() {
        let original = QRPayload("https://example.com")
        var copy = original
        copy.text = "Meet at the station\nEast entrance"

        #expect(original.kind == .url)
        #expect(copy.kind == .text)
        #expect(copy.rowTitle == "Meet at the station")
        #expect(copy.rowSubtitle == "East entrance")
    }

    @Test
    func `Explicit text stays text even when it looks like a URL`() {
        let text = QRPayload("https://example.com", kind: .text)
        #expect(text.kind == .text)
        #expect(text.rowTitle == text.text)
    }

    @Test
    func `A web URL requires a host`() {
        #expect(QRPayload("https:missing-host").kind == .text)
    }
}
