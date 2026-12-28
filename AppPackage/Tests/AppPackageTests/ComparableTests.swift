import Foundation
import Testing
@testable import AppPackage

@MainActor
struct ComparableTests {
    @Test
    func `Clamping respects both bounds and preserves fractions`() {
        let range: ClosedRange<CGFloat> = 112...264
        #expect(CGFloat(90).clamped(into: range) == 112)
        #expect(CGFloat(112).clamped(into: range) == 112)
        #expect(CGFloat(176.5).clamped(into: range) == 176.5)
        #expect(CGFloat(264).clamped(into: range) == 264)
        #expect(CGFloat(300).clamped(into: range) == 264)
    }

    @Test
    func `Clamping to a single value returns that value`() {
        #expect(5.clamped(into: 0...0) == 0)
    }
}
