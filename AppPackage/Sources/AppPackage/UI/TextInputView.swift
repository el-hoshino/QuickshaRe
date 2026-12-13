//
//  TextInputView.swift
//  QuickshaRe
//
//  Created by 史翔新 on 2020/01/09.
//  Copyright © 2020 Crazism. All rights reserved.
//

import CoreTransferable
import SwiftUI

private struct QRPasteContent: Transferable {
    var text: String

    static var transferRepresentation: some TransferRepresentation {
        ProxyRepresentation(importing: { (url: URL) in Self(text: url.absoluteString) })
        ProxyRepresentation(importing: { (text: String) in Self(text: text) })
    }
}

/// Edits a draft and presents its QR code next to the editor or on a separate screen.
public struct TextInputView: View {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.qrCodeGenerator) private var generator
    @Environment(\.addHistory) private var addHistory
    @ScaledMetric(relativeTo: .largeTitle) private var headlineSize = 43.0
    @FocusState private var isEditing: Bool
    @State private var draft = ""
    @State private var result: GenerationResult?
    @State private var presentsResult = false
    @State private var isStacked = false

    /// Creates an empty editor that uses the environment's QR generator.
    public init() {}

    public var body: some View {
        let showsPreview = horizontalSizeClass == .regular
        NavigationStack {
            CreationLayout(isStacked: isStacked) {
                composer(inline: showsPreview, showsHeading: !showsPreview || !isStacked)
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

    private func composer(inline: Bool, showsHeading: Bool = true) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: inline ? 14 : 30) {
                if showsHeading {
                    heading(inline: inline)
                }

                VStack(alignment: .leading, spacing: 14) {
                    HStack {
                        Text("Text or URL")
                            .font(.headline)
                        Spacer(minLength: 8)
                        PasteButton(payloadType: QRPasteContent.self) { items in
                            if let item = items.first {
                                draft = item.text
                            }
                        }
                    }

                    TextEditor(text: $draft)
                        .focused($isEditing)
                        .accessibilityLabel("Text or URL")
                        .accessibilityIdentifier("qr-input")
                        .scrollContentBackground(.hidden)
                        .padding(8)
                        .frame(minHeight: inline ? (showsHeading ? 125 : 82) : 162)
                        .background(Color.qrPanel, in: .rect(cornerRadius: 14))
                        .overlay(alignment: .topLeading) {
                            if draft.isEmpty {
                                Text("Paste a link or type here")
                                    .foregroundStyle(.secondary)
                                    .padding(.top, 16)
                                    .padding(.leading, 14)
                                    .allowsHitTesting(false)
                                    .accessibilityHidden(true)
                            }
                        }
                        .overlay {
                            RoundedRectangle(cornerRadius: 14)
                                .strokeBorder(isEditing ? Color.accentColor : Color(uiColor: .separator).opacity(0.4))
                                .allowsHitTesting(false)
                        }

                    generateButton
                        .disabled(draft.isEmpty)
                }
                .frame(maxWidth: 500)
                .padding(.horizontal, 24)
            }
            .padding(.vertical, 16)
            .frame(maxWidth: 548)
            .frame(maxWidth: .infinity)
        }
        .background(Color.qrCanvas)
    }

    private func heading(inline: Bool) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            QRBrand()
            VStack(alignment: .leading, spacing: 8) {
                Group {
                    if inline {
                        Text("Create QR code")
                    } else {
                        Text("Create\nQR code")
                    }
                }
                .font(.system(size: headlineSize, weight: .bold))
                .accessibilityAddTraits(.isHeader)
                Text("Share a link or text with a scan.")
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(alignment: .trailing) {
            if !inline {
                ViewThatFits(in: .horizontal) {
                    Image("QRHeaderArtwork", bundle: .module)
                        .frame(minWidth: 390, alignment: .trailing)
                        .accessibilityHidden(true)
                    Color.clear
                }
            }
        }
    }

    @ViewBuilder private var generateButton: some View {
        if #available(iOS 26, *) {
            generateAction.buttonStyle(.glassProminent)
        } else {
            generateAction.buttonStyle(.borderedProminent)
        }
    }

    private var generateAction: some View {
        Button(action: { generate(draft) }) {
            Text("Generate QR code")
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity, minHeight: 36)
        }
        .controlSize(.large)
        .buttonBorderShape(.capsule)
        .accessibilityIdentifier("generate-qr")
    }

    private func generate(_ text: String) {
        guard !text.isEmpty else { return }
        isEditing = false
        let picture = generator?.qrPicture(for: text)
        result = GenerationResult(text: text, picture: picture)
        presentsResult = true
        if picture != nil {
            addHistory?(text)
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
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    var result: GenerationResult?
    var showsPayload: Bool

    var body: some View {
        if let result {
            QRCodeImageView(
                content: result.text, picture: result.picture, isInline: true, showsPayload: showsPayload
            )
        } else {
            ContentUnavailableView(
                dynamicTypeSize.isAccessibilitySize ? "QR preview" : "Your QR code will appear here",
                systemImage: "qrcode",
                description: dynamicTypeSize.isAccessibilitySize ? nil : Text("Tap Generate QR code to preview it.")
            )
            .frame(maxWidth: dynamicTypeSize.isAccessibilitySize ? 548 : 344, maxHeight: 300)
            .background(Color(uiColor: .secondarySystemGroupedBackground), in: .rect(cornerRadius: 24))
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }
}

private struct QRResultScreen: View {
    @Environment(\.dismiss) private var dismiss
    var result: GenerationResult

    var body: some View {
        QRCodeImageView(content: result.text, picture: result.picture)
            .navigationTitle("QR code")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.visible, for: .navigationBar)
            .toolbar(.hidden, for: .tabBar)
            .safeAreaInset(edge: .bottom) {
                Button {
                    dismiss()
                } label: {
                    Label("Back to input", systemImage: "arrow.backward")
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
