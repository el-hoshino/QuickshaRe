import XCTest
@testable import AppPackage

@MainActor
final class ComparableTests: XCTestCase {
    func testClampedValueRespectsBothBoundsAndPreservesFractions() {
        let range: ClosedRange<CGFloat> = 112...264
        XCTAssertEqual(CGFloat(90).clamped(into: range), 112)
        XCTAssertEqual(CGFloat(112).clamped(into: range), 112)
        XCTAssertEqual(CGFloat(176.5).clamped(into: range), 176.5)
        XCTAssertEqual(CGFloat(264).clamped(into: range), 264)
        XCTAssertEqual(CGFloat(300).clamped(into: range), 264)
    }

    func testClampedValueInASingleValueRangeEqualsItsBound() {
        XCTAssertEqual(5.clamped(into: 0...0), 0)
    }
}
