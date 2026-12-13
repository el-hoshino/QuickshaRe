extension Comparable {
    /// Returns this value limited to the inclusive bounds of `range`.
    func clamped(into range: ClosedRange<Self>) -> Self {
        let value = max(range.lowerBound, self)
        return min(range.upperBound, value)
    }
}
