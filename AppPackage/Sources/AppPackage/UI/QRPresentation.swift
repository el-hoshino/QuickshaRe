import SwiftUI

extension Color {
    static var qrCanvas: Color { Color("QRCanvas", bundle: .module) }
    static var qrPanel: Color { Color("QRPanel", bundle: .module) }
}

/// The original text and the labels used to present it in a result or a saved row.
struct QRPayload: Hashable {
    enum Kind: Hashable {
        case url
        case text

        var title: LocalizedStringKey {
            switch self {
            case .url: "URL"
            case .text: "Text"
            }
        }

        var symbol: String {
            switch self {
            case .url: "link"
            case .text: "textformat"
            }
        }
    }

    var text: String
    var kind: Kind { explicitKind ?? (url == nil ? .text : .url) }

    private var explicitKind: Kind?
    private var url: URL? {
        guard text.rangeOfCharacter(from: .whitespacesAndNewlines) == nil,
              let url = URL(string: text), let scheme = url.scheme else {
            return nil
        }
        let requiresHost = ["http", "https"].contains(scheme.lowercased())
        guard !requiresHost || url.host != nil else { return nil }
        return url
    }

    /// Preserves the sender's declared kind, or infers it from the current text.
    init(_ text: String, kind: Kind? = nil) {
        self.text = text
        self.explicitKind = kind
    }

    /// The page name, host, or first nonempty line of the saved text.
    var rowTitle: String {
        if kind == .url, let url, let host = url.host {
            let path = url.lastPathComponent
            return path.isEmpty || path == "/" ? host : path
        } else {
            return text.split(whereSeparator: \.isNewline).first.map(String.init) ?? text
        }
    }

    /// The URL without its scheme or the next line of the saved text.
    var rowSubtitle: String {
        if kind == .url, let url, let scheme = url.scheme, url.host != nil {
            return String(text.dropFirst(scheme.count + "://".count))
        } else {
            let remaining = text.split(whereSeparator: \.isNewline).dropFirst()
            return remaining.first.map(String.init) ?? text
        }
    }
}

struct QRBrand: View {
    var body: some View {
        HStack(spacing: 9) {
            Image("QRBrand", bundle: .module)
                .accessibilityHidden(true)
            Text("QuickshaRe")
                .font(.headline)
        }
        .accessibilityElement(children: .combine)
    }
}

struct QRPayloadIcon: View {
    var kind: QRPayload.Kind

    var body: some View {
        Image(systemName: kind.symbol)
            .font(.body.weight(.semibold))
            .foregroundStyle(Color.accentColor)
            .padding(7)
            .frame(minWidth: 42, minHeight: 42)
            .background(Color(uiColor: .tertiarySystemFill), in: .rect(cornerRadius: 12))
            .accessibilityHidden(true)
    }
}

struct QRPayloadCard: View {
    var payload: QRPayload

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            QRPayloadIcon(kind: payload.kind)
            VStack(alignment: .leading, spacing: 4) {
                Text(payload.kind.title)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                Text(verbatim: payload.text)
                    .font(.subheadline)
                    .textSelection(.enabled)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(14)
        .background(Color.qrPanel, in: .rect(cornerRadius: 16))
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(Color(uiColor: .separator).opacity(0.4))
        }
    }
}

struct QRCodeUnavailableView: View {
    var body: some View {
        ContentUnavailableView(
            "QR code unavailable",
            systemImage: "exclamationmark.triangle",
            description: Text("Try a shorter link or less text.")
        )
        .frame(minHeight: 242)
    }
}

struct QRScanCard: View {
    var picture: Picture
    var maximumWidth: CGFloat = 302
    var quietZone: CGFloat = 32

    var body: some View {
        Image(uiImage: picture.uiImage)
            .interpolation(.none)
            .resizable()
            .scaledToFit()
            .padding(quietZone)
            .frame(maxWidth: maximumWidth)
            .background(.white, in: .rect(cornerRadius: 18))
            .overlay {
                RoundedRectangle(cornerRadius: 18)
                    .strokeBorder(Color(uiColor: .separator).opacity(0.35))
            }
            .accessibilityLabel("QR code")
            .accessibilityIdentifier("QR Image")
    }
}
