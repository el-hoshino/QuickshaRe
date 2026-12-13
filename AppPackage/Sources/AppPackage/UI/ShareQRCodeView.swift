import SwiftUI

/// Closes the share request in the UIKit host.
private struct CloseShareAction: Sendable {
    var perform: @MainActor @Sendable () -> Void

    @MainActor
    func callAsFunction() {
        perform()
    }
}

private extension EnvironmentValues {
    @Entry var closeShare: CloseShareAction?
}

/// Presents the representations supplied by a share extension and records each displayed code.
public struct ShareQRCodeView: View {
    /// A shared value paired with the outcome of encoding it.
    public struct Item {
        fileprivate var payload: QRPayload
        fileprivate var picture: Picture?

        /// Preserves the sender's content type even if the text looks like a URL.
        public init(content: SharedQRContent, picture: Picture?) {
            switch content {
            case .url:
                payload = QRPayload(content.value, kind: .url)
            case .text:
                payload = QRPayload(content.value, kind: .text)
            }
            self.picture = picture
        }
    }

    @Environment(\.addHistory) private var addHistory
    @Environment(\.closeShare) private var closeShare
    @State private var selection: QRPayload?
    private var items: [Item]?

    /// Shows a progress indicator while `items` is `nil` and an empty state for an empty array.
    public init(items: [Item]?) {
        self.items = items
    }

    /// Supplies the host action that ends the current share request.
    public func onClose(perform action: @escaping @MainActor @Sendable () -> Void) -> some View {
        environment(\.closeShare, CloseShareAction(perform: action))
    }

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 24) {
                    if let items {
                        content(for: items)
                    } else {
                        ProgressView()
                    }
                }
                .frame(maxWidth: 420)
                .padding(.horizontal, 24)
                .padding(.vertical, 16)
                .frame(maxWidth: .infinity)
            }
            .background(Color.qrPanel)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    QRBrand()
                }
                if let closeShare {
                    ToolbarItem(placement: .cancellationAction) {
                        Button {
                            closeShare()
                        } label: {
                            Label("Close", systemImage: "xmark")
                                .labelStyle(.iconOnly)
                        }
                    }
                }
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("Share View")
    }

    @ViewBuilder private func content(for items: [Item]) -> some View {
        if let selected = items.first(where: { $0.payload == selection }) ?? items.first {
            if items.count > 1 {
                Picker("Content type", selection: selectedPayload(defaultingTo: selected.payload)) {
                    ForEach(items, id: \.payload) { item in
                        Text(item.payload.kind.title).tag(item.payload)
                    }
                }
                .pickerStyle(.segmented)
            }

            if let picture = selected.picture {
                Text("Scan to share")
                    .font(.title2.bold())
                    .accessibilityAddTraits(.isHeader)
                QRScanCard(picture: picture, maximumWidth: 242)
                    .onChange(of: selected.payload, initial: true) {
                        addHistory?(selected.payload.text)
                    }
            } else {
                QRCodeUnavailableView()
            }

            QRPayloadCard(payload: selected.payload)
        } else {
            ContentUnavailableView(
                "Nothing to share",
                systemImage: "qrcode",
                description: Text("Share a link or text to generate a QR code.")
            )
        }
    }

    private func selectedPayload(defaultingTo payload: QRPayload) -> Binding<QRPayload> {
        Binding {
            selection ?? payload
        } set: { value in
            selection = value
        }
    }
}
