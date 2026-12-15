import SwiftUI

/// Shows the selected code without adding it to History again.
struct QRCodeBrowser<Sidebar: View>: View {
    @Environment(\.horizontalSizeClass) var horizontalSizeClass: UserInterfaceSizeClass?
    @Environment(\.generateQRCode) var generateQRCode: GenerateQRCodeAction
    @State private var selection: String?
    @ViewBuilder var sidebar: (Binding<String?>) -> Sidebar

    var body: some View {
        NavigationSplitView {
            sidebar($selection)
                .background(Color.qrCanvas)
        } detail: {
            if let selection {
                QRCodeImageView(
                    content: selection,
                    picture: generateQRCode(for: selection),
                    isInline: horizontalSizeClass == .regular
                )
                .navigationTitle(Text("QR code", bundle: .module))
                .navigationBarTitleDisplayMode(.inline)
            } else {
                ContentUnavailableView(.init("Select a QR code", bundle: .module), systemImage: "qrcode")
            }
        }
        .navigationSplitViewStyle(.balanced)
    }
}

struct QRCodeList: View {
    var entries: [String]
    @Binding var selection: String?
    var onDelete: (String) -> Void

    var body: some View {
        List(entries, id: \.self, selection: $selection) { entry in
            NavigationLink(value: entry) {
                QRCodeRow(payload: QRPayload(entry))
            }
            .swipeActions(edge: .trailing) {
                Button(.init("Delete", bundle: .module), systemImage: "trash", role: .destructive) {
                    onDelete(entry)
                    if selection == entry {
                        selection = nil
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
    }
}

private struct QRCodeRow: View {
    var payload: QRPayload

    var body: some View {
        HStack(spacing: 12) {
            QRPayloadIcon(kind: payload.kind)
            VStack(alignment: .leading, spacing: 4) {
                Text(verbatim: payload.rowTitle)
                    .font(.headline)
                    .lineLimit(1)
                if payload.rowSubtitle != payload.rowTitle {
                    Text(verbatim: payload.rowSubtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }
            }
        }
        .padding(.vertical, 4)
        .accessibilityIdentifier(payload.text)
    }
}
