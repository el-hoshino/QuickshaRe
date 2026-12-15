import SwiftUI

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

    @Environment(\.addHistory) var addHistory: AddHistoryAction
    @State private var selection: QRPayload?
    private var items: [Item]?
    private var onClose: @MainActor @Sendable () -> Void

    /// Shows a progress indicator while `items` is `nil` and an empty state for an empty array.
    /// The host ends the current share request in `onClose`.
    public init(items: [Item]?, onClose: @escaping @MainActor @Sendable () -> Void) {
        self.items = items
        self.onClose = onClose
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
                ToolbarItem(placement: .cancellationAction) {
                    Button(action: onClose) {
                        Label(.init("Close", bundle: .module), systemImage: "xmark")
                            .labelStyle(.iconOnly)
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
                Picker(
                    .init("Content type", bundle: .module),
                    selection: selectedPayload(defaultingTo: selected.payload)
                ) {
                    ForEach(items, id: \.payload) { item in
                        Text(item.payload.kind.title, bundle: .module).tag(item.payload)
                    }
                }
                .pickerStyle(.segmented)
            }

            if let picture = selected.picture {
                Text(selected.payload.kind.scanHeading, bundle: .module)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)
                    .accessibilityAddTraits(.isHeader)
                QRScanCard(picture: picture, maximumWidth: 242)
                    .onChange(of: selected.payload, initial: true) {
                        addHistory(selected.payload.text)
                    }
            } else {
                QRCodeUnavailableView()
            }

            QRPayloadCard(payload: selected.payload)
        } else {
            ContentUnavailableView(
                .init("Nothing to share", bundle: .module),
                systemImage: "qrcode",
                description: Text("Share a link or text to generate a QR code.", bundle: .module)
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

private extension QRPayload.Kind {
    var scanHeading: LocalizedStringKey {
        switch self {
        case .url: "Scan to open the link"
        case .text: "Scan to read the text"
        }
    }
}
