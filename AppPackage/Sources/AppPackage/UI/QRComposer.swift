import CoreTransferable
import SwiftUI

/// Keeps the draft and keyboard focus with a single, resizable editor.
struct QRComposer: View {
    var isInline: Bool
    var showsHeading: Bool
    var onGenerate: (String) -> Void

    @Environment(\.verticalSizeClass) var verticalSizeClass: UserInterfaceSizeClass?
    @Environment(\.dynamicTypeSize) var dynamicTypeSize: DynamicTypeSize
    @ScaledMetric(relativeTo: .body) private var lineHeight: CGFloat = 22
    @State private var draft: String = ""
    @State private var hasLimitedHeight: Bool = false
    @FocusState private var isEditing: Bool

    private var verticalPadding: CGFloat {
        if usesCompactControls {
            return 0
        } else if verticalSizeClass == .compact {
            return 8
        } else {
            return 16
        }
    }

    private var usesCompactControls: Bool {
        dynamicTypeSize.isAccessibilitySize && (verticalSizeClass == .compact || hasLimitedHeight)
    }

    private var editorHeight: CGFloat {
        if !isInline {
            return 162
        } else if showsHeading {
            return 125
        } else {
            return 82
        }
    }

    var body: some View {
        let isShort = verticalSizeClass == .compact
        let minimumHeight = lineHeight + (usesCompactControls ? 22 : 38)
        let controls = isShort || usesCompactControls
            ? AnyLayout(HStackLayout(spacing: 14))
            : AnyLayout(VStackLayout(spacing: 14))

        VStack(alignment: .leading, spacing: 0) {
            if showsHeading && !dynamicTypeSize.isAccessibilitySize {
                ViewThatFits(in: .vertical) {
                    CreateHeading(isInline: isInline)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, isInline ? 14 : 30)
                    QRBrand()
                        .padding(.horizontal, 24)
                        .padding(.bottom, 12)
                    Color.clear.frame(height: 0)
                }
            }

            VStack(spacing: usesCompactControls ? 4 : 14) {
                DraftHeader(text: $draft, isEditing: $isEditing, showsTitle: !usesCompactControls)
                    .frame(maxWidth: .infinity, alignment: .leading)
                controls {
                    DraftField(text: $draft, isEditing: $isEditing)
                        .frame(minHeight: minimumHeight, maxHeight: max(minimumHeight, editorHeight))
                    GenerateButton(isDisabled: draft.isEmpty, usesSymbol: usesCompactControls) {
                        isEditing = false
                        onGenerate(draft)
                    }
                    .frame(maxWidth: isShort && !usesCompactControls ? 212 : nil)
                }
            }
            .padding(.horizontal, 24)
        }
        .padding(.vertical, verticalPadding)
        .frame(maxWidth: 548)
        .frame(maxWidth: .infinity, minHeight: 0, maxHeight: .infinity, alignment: .top)
        .onGeometryChange(for: Bool.self) { geometry in
            // At the largest text size the full button label needs two lines.
            // The keyboard can reduce a pane's height without changing its size class.
            geometry.size.height < 460
        } action: { limited in
            hasLimitedHeight = limited
        }
    }
}

private struct GenerateButton: View {
    var isDisabled: Bool
    var usesSymbol: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            if usesSymbol {
                Image(systemName: "qrcode")
                    .accessibilityLabel("Generate QR code")
                    .frame(minWidth: 44, minHeight: 44)
            } else {
                Text("Generate QR code")
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, minHeight: 36)
            }
        }
        .controlSize(.large)
        .buttonBorderShape(.capsule)
        .buttonStyle(.borderedProminent)
        .accessibilityIdentifier("generate-qr")
        .disabled(isDisabled)
    }
}

private struct CreateHeading: View {
    @ScaledMetric(relativeTo: .largeTitle) private var headlineSize: CGFloat = 43
    var isInline: Bool

    private var title: LocalizedStringKey {
        isInline ? "Create QR code" : "Create\nQR code"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            QRBrand()
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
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
            if !isInline {
                ViewThatFits(in: .horizontal) {
                    Image("QRHeaderArtwork", bundle: .module)
                        .frame(minWidth: 390, alignment: .trailing)
                        .accessibilityHidden(true)
                    Color.clear
                }
            }
        }
    }
}

private struct DraftHeader: View {
    private struct PasteContent: Transferable {
        var text: String

        static var transferRepresentation: some TransferRepresentation {
            ProxyRepresentation(importing: { (url: URL) in Self(text: url.absoluteString) })
            ProxyRepresentation(importing: { (text: String) in Self(text: text) })
        }
    }

    @Environment(\.dynamicTypeSize) var dynamicTypeSize: DynamicTypeSize
    @Binding var text: String
    @FocusState.Binding var isEditing: Bool
    var showsTitle: Bool

    private var dismissKeyboardButton: some View {
        Button {
            isEditing = false
        } label: {
            Label("Dismiss keyboard", systemImage: "keyboard.chevron.compact.down")
                .labelStyle(.iconOnly)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(.rect)
        }
        .accessibilityIdentifier("dismiss-keyboard")
    }

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
            : AnyLayout(HStackLayout(spacing: 8))

        layout {
            if showsTitle {
                Text("Text or URL")
                    .font(.headline)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            HStack(spacing: 12) {
                // On iOS 18.0, PasteButton can deliver items off the main actor.
                PasteButton(payloadType: PasteContent.self) { @Sendable items in
                    guard let item = items.first else { return }
                    Task { @MainActor in
                        text = item.text
                    }
                }
                .fixedSize()
                if isEditing {
                    dismissKeyboardButton
                }
            }
        }
    }
}

private struct DraftField: View {
    @Environment(\.dynamicTypeSize) var dynamicTypeSize: DynamicTypeSize
    @Binding var text: String
    @FocusState.Binding var isEditing: Bool

    var body: some View {
        TextEditor(text: $text)
            .focused($isEditing)
            .accessibilityLabel("Text or URL")
            .accessibilityIdentifier("qr-input")
            .scrollContentBackground(.hidden)
            .padding(8)
            .background(Color.qrPanel, in: .rect(cornerRadius: 14))
            .overlay(alignment: .topLeading) {
                if text.isEmpty && !dynamicTypeSize.isAccessibilitySize {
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
    }
}
