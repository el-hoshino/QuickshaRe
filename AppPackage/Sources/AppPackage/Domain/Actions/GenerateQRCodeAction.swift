struct GenerateQRCodeAction: Sendable {
    private var execution: @MainActor @Sendable (String) -> Picture?

    private init(execution: @escaping @MainActor @Sendable (String) -> Picture?) {
        self.execution = execution
    }

    init(generator: QRPictureGenerator) {
        self.init(execution: generator.qrPicture)
    }

    static func emptyAction() -> Self {
        Self { _ in nil }
    }

    #if DEBUG
    static func preview(_ execution: @escaping @MainActor @Sendable (String) -> Picture? = { _ in nil }) -> Self {
        Self(execution: execution)
    }
    #endif

    @MainActor
    func callAsFunction(for text: String) -> Picture? {
        execution(text)
    }
}
