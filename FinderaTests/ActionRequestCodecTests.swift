//
//  ActionRequestCodecTests.swift
//  FinderaTests
//

import Foundation
import Testing
@testable import Findera

struct ActionRequestCodecTests {
    @Test func roundTripKeepsEveryField() throws {
        let request = ActionRequest(
            action: .openTerminal,
            context: FinderContext(
                targeted: URL(fileURLWithPath: "/Users/me/Notes/", isDirectory: true),
                items: [
                    URL(fileURLWithPath: "/Users/me/Notes/a b\"c'.txt"),
                    URL(fileURLWithPath: "/Users/me/Notes/Sub/", isDirectory: true),
                ]
            ),
            terminal: .ghostty
        )
        let url = try #require(ActionRequestCodec.url(for: request))
        #expect(url.scheme == "findera")
        #expect(try ActionRequestCodec.command(from: url) == .perform(request))
    }

    @Test func noCurrentDirectoryAndNoTerminalRoundTrip() throws {
        let request = ActionRequest(action: .copyPath, context: FinderContext(), terminal: nil)
        let url = try #require(ActionRequestCodec.url(for: request))
        #expect(try ActionRequestCodec.command(from: url) == .perform(request))
    }

    @Test func settingsURLAsksForSettings() throws {
        #expect(try ActionRequestCodec.command(from: ActionRequestCodec.settingsURL) == .showSettings)
    }

    @Test func foreignURLsAreRejected() {
        #expect(throws: ActionRequestError.notFinderaURL) {
            try ActionRequestCodec.command(from: URL(string: "https://example.com")!)
        }
        #expect(throws: ActionRequestError.unknownCommand) {
            try ActionRequestCodec.command(from: URL(string: "findera://other")!)
        }
    }

    @Test func missingOrBrokenPayloadIsRejected() {
        #expect(throws: ActionRequestError.missingPayload) {
            try ActionRequestCodec.command(from: URL(string: "findera://request")!)
        }
        #expect(throws: ActionRequestError.malformedPayload) {
            try ActionRequestCodec.command(from: URL(string: "findera://request?payload=not*base64")!)
        }
        #expect(throws: ActionRequestError.malformedPayload) {
            try ActionRequestCodec.command(from: URL(string: "findera://request?payload=eyJhIjoxfQ")!)
        }
    }

    @Test func relativePathsAreRejected() throws {
        let url = try #require(URL(string: "findera://request?payload=\(payload(action: "newFile", targeted: "relative/path", items: []))"))
        #expect(throws: ActionRequestError.invalidPath) {
            try ActionRequestCodec.command(from: url)
        }
    }

    @Test func filesOnOtherMachinesAreRejected() throws {
        let url = try #require(URL(string: "findera://request?payload=\(payload(action: "newFile", targeted: "file://server/share/", items: []))"))
        #expect(throws: ActionRequestError.invalidPath) {
            try ActionRequestCodec.command(from: url)
        }
    }

    @Test func unknownVersionsAreRejected() throws {
        let url = try #require(URL(string: "findera://request?payload=\(payload(action: "newFile", targeted: "/", items: [], version: 99))"))
        #expect(throws: ActionRequestError.unsupportedVersion) {
            try ActionRequestCodec.command(from: url)
        }
    }

    @Test func tooManyItemsAreRejected() throws {
        let items = (0...(ActionRequestCodec.maxItems + 1)).map { "/tmp/item\($0).txt" }
        let url = try #require(URL(string: "findera://request?payload=\(payload(action: "copyPath", targeted: nil, items: items))"))
        #expect(throws: ActionRequestError.tooManyItems) {
            try ActionRequestCodec.command(from: url)
        }
    }

    @Test func oversizedPayloadsAreRejected() throws {
        let url = try #require(URL(string: "findera://request?payload=\(payload(action: "copyPath", targeted: nil, items: [String(repeating: "x", count: 1_100_000)]))"))
        #expect(throws: ActionRequestError.tooLarge) {
            try ActionRequestCodec.command(from: url)
        }
    }

    @Test func unknownTerminalsAreRejected() throws {
        let url = try #require(URL(string: "findera://request?payload=\(payload(action: "openTerminal", targeted: "/", items: [], terminal: "bogus"))"))
        #expect(throws: ActionRequestError.malformedPayload) {
            try ActionRequestCodec.command(from: url)
        }
    }

    /// Builds a payload the way a sender would, with any values.
    private func payload(action: String, targeted: String?, items: [String], version: Int = 1, terminal: String? = nil) -> String {
        var object: [String: Any] = ["version": version, "action": action, "items": items]
        object["targeted"] = targeted
        object["terminal"] = terminal
        let data = try! JSONSerialization.data(withJSONObject: object)
        return data.base64URLEncodedString()
    }
}
