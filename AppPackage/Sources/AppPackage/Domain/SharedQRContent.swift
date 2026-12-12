@preconcurrency import Foundation
import UniformTypeIdentifiers

public enum SharedQRContent: Hashable, Sendable {
    case url(URL)
    case text(String)

    public var value: String {
        switch self {
        case .url(let url): url.absoluteString
        case .text(let text): text
        }
    }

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

        let item = try? await provider.loadItem(forTypeIdentifier: type.identifier)
        if isURL, let url = item as? URL {
            return url.isFileURL ? nil : .url(url)
        }

        let string: String?
        if let text = item as? String {
            string = text
        } else {
            let data: Data?
            if let loaded = item as? Data {
                data = loaded
            } else {
                data = await withCheckedContinuation { continuation in
                    _ = provider.loadDataRepresentation(forTypeIdentifier: type.identifier) { data, _ in
                        continuation.resume(returning: data)
                    }
                }
            }
            string = data.flatMap { decode($0, as: type) }
        }

        if isURL {
            if let string, let url = URL(string: string), url.scheme != nil, !url.isFileURL {
                return .url(url)
            }

            // NSURL item providers can return a binary property list for public.url.
            let url: URL? = await withCheckedContinuation { continuation in
                _ = provider.loadObject(ofClass: URL.self) { url, _ in
                    continuation.resume(returning: url)
                }
            }
            guard let url, url.scheme != nil, !url.isFileURL else { return nil }
            return .url(url)
        }

        guard let string, !string.isEmpty else { return nil }
        return .text(string)
    }

    private static func decode(_ data: Data, as type: UTType) -> String? {
        if type.conforms(to: .utf16ExternalPlainText) || type.conforms(to: .utf16PlainText) {
            if data.starts(with: [0xFE, 0xFF]) || data.starts(with: [0xFF, 0xFE]) {
                return String(data: data, encoding: .utf16)
            }
            let encoding: String.Encoding = type.conforms(to: .utf16ExternalPlainText) ? .utf16BigEndian : .utf16LittleEndian
            return String(data: data, encoding: encoding)
        }
        return String(data: data, encoding: .utf8)
    }
}
