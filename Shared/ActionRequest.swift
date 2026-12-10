//
//  ActionRequest.swift
//  Findera
//

import Foundation

/// What the extension asks the app to do.
nonisolated struct ActionRequest: Codable, Equatable, Sendable {
    var action: AppAction
    var context: FinderContext
    /// The terminal to open. nil means the default terminal.
    var terminal: TerminalID?
}

nonisolated enum ActionRequestError: Error, Equatable {
    case notFinderaURL
    case unknownCommand
    case missingPayload
    case malformedPayload
    case unsupportedVersion
    case tooLarge
    case tooManyItems
    case invalidPath
}

/// Encodes requests as findera:// URLs, and decodes them with strict validation.
nonisolated enum ActionRequestCodec {
    nonisolated enum Command: Equatable {
        case perform(ActionRequest)
        case showSettings
    }

    /// The wire format. URLs travel in their string form, which keeps a folder's trailing slash.
    private struct Envelope: Codable {
        let version: Int
        let action: AppAction
        let targeted: URL?
        let items: [URL]
        let terminal: TerminalID?
    }

    static let version = 1
    static let maxPayloadBytes = 1_000_000
    static let maxItems = 10_000

    static var settingsURL: URL {
        URL(string: "findera://settings")!
    }

    /// nil when the request is too large to send.
    static func url(for request: ActionRequest) -> URL? {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        let envelope = Envelope(
            version: version,
            action: request.action,
            targeted: request.context.targeted,
            items: request.context.items,
            terminal: request.terminal
        )
        guard let data = try? encoder.encode(envelope), data.count <= maxPayloadBytes,
              var components = URLComponents(string: "findera://request") else {
            return nil
        }
        components.queryItems = [URLQueryItem(name: "payload", value: data.base64URLEncodedString())]
        return components.url
    }

    static func command(from url: URL) throws -> Command {
        guard url.scheme?.lowercased() == "findera", let host = url.host else {
            throw ActionRequestError.notFinderaURL
        }
        switch host {
        case "settings":
            return .showSettings
        case "request":
            return .perform(try request(from: url))
        default:
            throw ActionRequestError.unknownCommand
        }
    }

    static func request(from url: URL) throws -> ActionRequest {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              let payload = components.queryItems?.first(where: { $0.name == "payload" })?.value,
              !payload.isEmpty else {
            throw ActionRequestError.missingPayload
        }
        guard let data = Data(base64URLEncoded: payload) else {
            throw ActionRequestError.malformedPayload
        }
        guard data.count <= maxPayloadBytes else {
            throw ActionRequestError.tooLarge
        }
        guard let envelope = try? JSONDecoder().decode(Envelope.self, from: data) else {
            throw ActionRequestError.malformedPayload
        }
        guard envelope.version == version else {
            throw ActionRequestError.unsupportedVersion
        }
        guard envelope.items.count <= maxItems else {
            throw ActionRequestError.tooManyItems
        }
        return ActionRequest(
            action: envelope.action,
            context: FinderContext(targeted: try envelope.targeted.map(localFile), items: try envelope.items.map(localFile)),
            terminal: envelope.terminal
        )
    }

    /// Lets only plain local files through.
    private static func localFile(_ url: URL) throws -> URL {
        guard url.isFileURL, (url.host ?? "").isEmpty, url.path.hasPrefix("/"),
              !url.absoluteString.contains("\0") else {
            throw ActionRequestError.invalidPath
        }
        return url
    }
}

nonisolated extension Data {
    /// URL-safe Base64 without padding.
    func base64URLEncodedString() -> String {
        base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    init?(base64URLEncoded string: String) {
        var base64 = string.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        while base64.count % 4 != 0 {
            base64.append("=")
        }
        guard let data = Data(base64Encoded: base64) else { return nil }
        self = data
    }
}
