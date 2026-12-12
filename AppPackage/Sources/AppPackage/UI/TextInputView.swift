//
//  TextInputView.swift
//  QuickshaRe
//
//  Created by 史翔新 on 2020/01/09.
//  Copyright © 2020 Crazism. All rights reserved.
//

import CoreTransferable
import SwiftUI

struct QRPasteContent: Transferable {
    let text: String

    static var transferRepresentation: some TransferRepresentation {
        ProxyRepresentation(importing: { (url: URL) in Self(text: url.absoluteString) })
        ProxyRepresentation(importing: { (text: String) in Self(text: text) })
    }
}

public struct TextInputView: View {
    private struct GeneratedCode: Hashable {
        private let id = UUID()
        let text: String
        let picture: Picture

        static func == (lhs: Self, rhs: Self) -> Bool {
            lhs.id == rhs.id
        }

        func hash(into hasher: inout Hasher) {
            hasher.combine(id)
        }
    }

    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.qrCodeGenerator) private var generator
    @Environment(\.addHistory) private var addHistory
    @ScaledMetric(relativeTo: .largeTitle) private var headlineSize = 43.0
    @FocusState private var isEditing: Bool
    @State private var draft = ""
    @State private var generatedCode: GeneratedCode?
    @State private var compactPath: [GeneratedCode] = []
    @State private var showsGenerationError = false

    public init() {}

    public var body: some View {
        Group {
            if horizontalSizeClass == .regular {
                NavigationStack {
                    expandedLayout
                        .toolbar {
                            ToolbarItem(placement: .primaryAction) {
                                if let generatedCode {
                                    QRFavoriteButton(content: generatedCode.text)
                                }
                            }
                        }
                }
            } else {
                NavigationStack(path: $compactPath) {
                    composer(inline: false)
                        .toolbar(.hidden, for: .navigationBar)
                        .navigationDestination(for: GeneratedCode.self) { code in
                            compactResult(code)
                        }
                }
            }
        }
        .alert("Couldn’t generate a QR code", isPresented: $showsGenerationError) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Try a shorter link or less text.")
        }
    }

    private var expandedLayout: some View {
        GeometryReader { geometry in
            if #available(iOS 27.1, *),
               let division = geometry.reservedRegions(kind: .division, options: .includeInactive).first {
                let isVertical = division.isActive
                    ? division.frame.width > division.frame.height
                    : geometry.size.height > geometry.size.width
                if isVertical {
                    ArrangementView {
                        preview(showsPayload: false)
                    } secondary: {
                        composer(inline: true, showsHeading: false)
                    }
                    .arrangementViewStyle(.split)
                } else {
                    ArrangementView {
                        composer(inline: true)
                    } secondary: {
                        preview()
                    }
                    .arrangementViewStyle(.split)
                }
            } else {
                HStack(spacing: 0) {
                    composer(inline: true)
                    preview()
                }
            }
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
        Button(action: generate) {
            Text("Generate QR code")
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity, minHeight: 36)
        }
        .controlSize(.large)
        .buttonBorderShape(.capsule)
        .accessibilityIdentifier("generate-qr")
    }

    private func generate() {
        guard !draft.isEmpty else { return }
        guard let picture = generator?.qrPictureIfAvailable(for: draft) else {
            showsGenerationError = true
            return
        }
        isEditing = false
        let code = GeneratedCode(text: draft, picture: picture)
        generatedCode = code
        addHistory?(code.text)
        compactPath = [code]
    }

    @ViewBuilder private func preview(showsPayload: Bool = true) -> some View {
        if let generatedCode {
            QRCodeImageView(
                content: generatedCode.text, picture: generatedCode.picture, isInline: true, showsPayload: showsPayload
            )
        } else {
            ScrollView {
                ContentUnavailableView(
                    "Your QR code will appear here",
                    systemImage: "qrcode",
                    description: Text("Tap Generate QR code to preview it.")
                )
                .frame(maxWidth: 344, minHeight: 300)
                .background(Color(uiColor: .secondarySystemGroupedBackground), in: .rect(cornerRadius: 24))
                .padding(24)
                .frame(maxWidth: .infinity)
            }
            .background(Color.qrCanvas)
        }
    }

    private func compactResult(_ code: GeneratedCode) -> some View {
        QRCodeImageView(content: code.text, picture: code.picture)
            .navigationTitle("QR code")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.visible, for: .navigationBar)
            .toolbar(.hidden, for: .tabBar)
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    QRFavoriteButton(content: code.text)
                }
            }
            .safeAreaInset(edge: .bottom) {
                backToInput
                    .padding(.horizontal, 24)
                    .padding(.vertical, 8)
            }
    }

    @ViewBuilder private var backToInput: some View {
        let action = Button {
            compactPath.removeAll()
        } label: {
            Label("Back to input", systemImage: "arrow.backward")
                .fontWeight(.semibold)
                .frame(maxWidth: .infinity, minHeight: 36)
        }
        .controlSize(.large)
        .buttonBorderShape(.capsule)

        if #available(iOS 26, *) {
            action.buttonStyle(.glass)
        } else {
            action.buttonStyle(.bordered)
        }
    }
}

#Preview {
    TextInputView()
        .environment(\.qrCodeGenerator, QRPictureGenerator())
}
