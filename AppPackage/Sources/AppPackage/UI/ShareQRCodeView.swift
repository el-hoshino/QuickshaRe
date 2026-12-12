import SwiftUI

public struct ShareQRCodeView: View {
    public struct Item {
        fileprivate let payload: QRPayload
        fileprivate let picture: Picture?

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

    @State private var selection: QRPayload?
    private let items: [Item]?
    private let onSelect: (String) -> Void
    private let onClose: () -> Void

    public init(items: [Item]?, onSelect: @escaping (String) -> Void, onClose: @escaping () -> Void) {
        self.items = items
        self.onSelect = onSelect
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
                        Label("Close", systemImage: "xmark")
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
                Picker("Content type", selection: selectedPayload(in: items)) {
                    ForEach(items, id: \.payload) { item in
                        Text(item.payload.kind.title).tag(item.payload)
                    }
                }
                .pickerStyle(.segmented)
            }

            Text("Scan to share")
                .font(.title2.bold())
                .accessibilityAddTraits(.isHeader)

            if let picture = selected.picture {
                QRScanCard(picture: picture, maximumWidth: 242)
            } else {
                ContentUnavailableView(
                    "QR code unavailable",
                    systemImage: "qrcode",
                    description: Text("This content could not be encoded.")
                )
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

    private func selectedPayload(in items: [Item]) -> Binding<QRPayload?> {
        Binding {
            selection ?? items.first?.payload
        } set: { value in
            selection = value
            if let item = items.first(where: { $0.payload == value }), item.picture != nil {
                onSelect(item.payload.text)
            }
        }
    }
}
