//
//  TextInputView.swift
//  QuickshaRe
//
//  Created by 史翔新 on 2020/01/09.
//  Copyright © 2020 Crazism. All rights reserved.
//

import SwiftUI

/// Edits a draft and presents its QR code next to the editor or on a separate screen.
public struct TextInputView: View {
    @Environment(\.horizontalSizeClass) var horizontalSizeClass: UserInterfaceSizeClass?
    @Environment(\.generateQRCode) var generateQRCode: GenerateQRCodeAction
    @Environment(\.addHistory) var addHistory: AddHistoryAction
    @State private var result: GenerationResult?
    @State private var presentsResult: Bool = false
    @State private var isStacked: Bool = false

    /// Creates an empty editor that uses the environment's QR generator.
    public init() {}

    public var body: some View {
        let showsPreview = horizontalSizeClass == .regular
        NavigationStack {
            CreationLayout(isStacked: isStacked) {
                QRComposer(
                    isInline: showsPreview,
                    showsHeading: !showsPreview || !isStacked,
                    onGenerate: generate
                )
                if showsPreview {
                    QRPreview(result: result, showsPayload: !isStacked)
                }
            }
            .background(Color.qrCanvas)
            .toolbar(showsPreview ? .automatic : .hidden, for: .navigationBar)
            .navigationDestination(isPresented: showsPreview ? .constant(false) : $presentsResult) {
                if let result {
                    QRResultScreen(result: result)
                }
            }
        }
        .onGeometryChange(for: Bool.self) { geometry in
            // The display division stays fixed when the keyboard changes the available height.
            guard #available(iOS 27.1, *),
                  let division = geometry.reservedRegions(kind: .division, options: .includeInactive).first else {
                return false
            }
            return division.frame.width > division.frame.height
        } action: { stacked in
            isStacked = stacked
        }
    }

    private func generate(_ text: String) {
        guard !text.isEmpty else { return }
        let picture = generateQRCode(for: text)
        result = GenerationResult(text: text, picture: picture)
        presentsResult = true
        if picture != nil {
            addHistory(text)
        }
    }
}

private struct GenerationResult {
    var text: String
    var picture: Picture?
}

/// Keeps the editor in the same slot as the preview moves from its side to above it.
private struct CreationLayout: Layout {
    var isStacked: Bool

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        proposal.replacingUnspecifiedDimensions()
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let editor = subviews.first else { return }
        guard subviews.count == 2 else {
            editor.place(at: bounds.origin, proposal: ProposedViewSize(bounds.size))
            return
        }

        let (input, preview) = isStacked
            ? bounds.divided(atDistance: bounds.height / 2, from: .maxYEdge)
            : bounds.divided(atDistance: bounds.width / 2, from: .minXEdge)
        editor.place(at: input.origin, proposal: ProposedViewSize(input.size))
        subviews[1].place(at: preview.origin, proposal: ProposedViewSize(preview.size))
    }
}

private struct QRPreview: View {
    @Environment(\.dynamicTypeSize) var dynamicTypeSize: DynamicTypeSize
    @ScaledMetric(relativeTo: .body) private var heightWithInstructions: CGFloat = 300
    var result: GenerationResult?
    var showsPayload: Bool

    private var showsInstructions: Bool {
        !dynamicTypeSize.isAccessibilitySize
    }

    private var title: LocalizedStringResource {
        showsInstructions
            ? .init("Your QR code will appear here", bundle: .module)
            : .init("QR preview", bundle: .module)
    }

    var body: some View {
        if let result {
            QRCodeImageView(
                content: result.text, picture: result.picture, isInline: true, showsPayload: showsPayload
            )
        } else {
            ContentUnavailableView(
                title,
                systemImage: "qrcode",
                description: showsInstructions ? Text("Tap Generate QR code to preview it.", bundle: .module) : nil
            )
            .frame(
                maxWidth: showsInstructions ? 344 : 548,
                maxHeight: showsInstructions ? heightWithInstructions : 300
            )
            .background(Color(uiColor: .secondarySystemGroupedBackground), in: .rect(cornerRadius: 24))
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }
}

private struct QRResultScreen: View {
    @Environment(\.dismiss) var dismiss: DismissAction
    var result: GenerationResult

    var body: some View {
        QRCodeImageView(content: result.text, picture: result.picture)
            .navigationTitle(Text("QR code", bundle: .module))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.visible, for: .navigationBar)
            .toolbar(.hidden, for: .tabBar)
            .safeAreaInset(edge: .bottom) {
                Button {
                    dismiss()
                } label: {
                    Label(.init("Back to input", bundle: .module), systemImage: "arrow.backward")
                        .fontWeight(.semibold)
                        .frame(maxWidth: .infinity, minHeight: 36)
                }
                .controlSize(.large)
                .buttonBorderShape(.capsule)
                .buttonStyle(.bordered)
                .foregroundStyle(.primary)
                .padding(.horizontal, 24)
                .padding(.vertical, 8)
                .background(Color.qrCanvas)
            }
    }
}

#Preview {
    TextInputView()
        .environment(\.qrCodeGenerator, QRPictureGenerator())
}
