/// Ends the current share request through its host.
struct CloseShareAction: Sendable {
    var perform: @MainActor @Sendable () -> Void

    @MainActor
    func callAsFunction() {
        perform()
    }
}
