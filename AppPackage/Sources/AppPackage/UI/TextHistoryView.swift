//
//  TextHistoryView.swift
//
//  Created by 史 翔新 on 2023/04/16.
//

import SwiftUI

/// Browses generated codes in reverse chronological order.
public struct TextHistoryView: View {
    public init() {}

    public var body: some View {
        QRCodeBrowser { selection in
            HistoryList(selection: selection)
                .navigationTitle(Text("History", bundle: .module))
        }
    }
}

struct HistoryList: View {
    @Environment(\.histories) var histories: [History]?
    @Environment(\.deleteHistory) var deleteHistory: DeleteHistoryAction
    @Binding var selection: String?

    var body: some View {
        if let histories {
            QRCodeList(entries: histories, selection: $selection) { entry in
                deleteHistory(of: entry)
            }
            .overlay {
                if histories.isEmpty {
                    ContentUnavailableView(
                        .init("No history yet", bundle: .module),
                        systemImage: "archivebox",
                        description: Text("Generated QR codes appear here.", bundle: .module)
                    )
                }
            }
        } else {
            ProgressView()
        }
    }
}

#if DEBUG
#Preview(traits: .modifier(SavedCodesPreview())) {
    @Previewable @State var generator: QRPictureGenerator = .init()
    TextHistoryView()
        .environment(\.qrCodeGenerator, generator)
}
#endif
