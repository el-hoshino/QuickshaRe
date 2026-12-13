import Foundation
import UniformTypeIdentifiers

/// A URL or text supplied to the share extension.
public enum SharedQRContent: Hashable, Sendable {
    /// A URL that does not refer to a local file.
    case url(URL)
    /// The sender's plain text, including any line breaks.
    case text(String)

    /// The string to encode and display.
    public var value: String {
        switch self {
        case .url(let url): url.absoluteString
        case .text(let text): text
        }
    }

    /// Reads distinct representations in provider order, grouping URLs before text.
    @MainActor
    public static func read(from providers: [NSItemProvider]) async -> [Self] {
        var urls: [Self] = []
        var texts: [Self] = []
        var seen: Set<Self> = []

        for provider in providers {
            for identifier in provider.registeredTypeIdentifiers {
                guard let type = UTType(identifier),
                      let content = await read(from: provider, as: type),
                      seen.insert(content).inserted else { continue }

                switch content {
                case .url: urls.append(content)
                case .text: texts.append(content)
                }
            }
        }
        return urls + texts
    }

    @MainActor
    private static func read(from provider: NSItemProvider, as type: UTType) async -> Self? {
        let isURL = type.conforms(to: .url) && !type.conforms(to: .fileURL)
        guard isURL || type == .text || type.conforms(to: .plainText) else { return nil }

        let data: Data? = await withCheckedContinuation { continuation in
            _ = provider.loadDataRepresentation(for: type) { data, _ in
                continuation.resume(returning: data)
            }
        }
        let string = data.flatMap { decode($0, as: type) }

        if isURL, let string, let content = Self(url: URL(string: string)) {
            return content
        } else if isURL {
            // An NSURL registered with NSItemProvider(object:) can supply a binary
            // property list for public.url. Let Foundation read the URL in that case.
            let url: URL? = await withCheckedContinuation { continuation in
                _ = provider.loadObject(ofClass: URL.self) { url, _ in
                    continuation.resume(returning: url)
                }
            }
            return Self(url: url)
        } else if let string, !string.isEmpty {
            return .text(string)
        } else {
            return nil
        }
    }

    private init?(url: URL?) {
        guard let url, url.scheme != nil, !url.isFileURL else { return nil }
        self = .url(url)
    }

    private static func decode(_ data: Data, as type: UTType) -> String? {
        // If the sender uses NSItemProvider(item:typeIdentifier:) with an NSString,
        // loadDataRepresentation can return a keyed archive even for plain text or a URL.
        if data.starts(with: "bplist00".utf8),
           let archive = try? NSKeyedUnarchiver(forReadingFrom: data) {
            defer { archive.finishDecoding() }
            return archive.decodeObject(of: NSString.self, forKey: NSKeyedArchiveRootObjectKey) as String?
        } else if type.conforms(to: .utf16ExternalPlainText) || type.conforms(to: .utf16PlainText) {
            let encoding: String.Encoding
            if data.starts(with: [0xFE, 0xFF]) || data.starts(with: [0xFF, 0xFE]) {
                encoding = .utf16
            } else if type.conforms(to: .utf16ExternalPlainText) {
                encoding = .utf16BigEndian
            } else {
                encoding = .utf16LittleEndian
            }
            return String(data: data, encoding: encoding)
        } else {
            return String(data: data, encoding: .utf8)
        }
    }
}
