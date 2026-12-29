//
//  CopyPathTests.swift
//  FinderaTests
//

import AppKit
import Foundation
import Testing
@testable import Findera

@MainActor
struct CopyPathTests {
    @Test func pathsAreJoinedByLineFeeds() {
        let paths = [
            URL(fileURLWithPath: "/Users/me/Notes/", isDirectory: true),
            URL(fileURLWithPath: "/Users/me/a b.txt"),
        ]
        #expect(CopyPath.text(for: paths) == "/Users/me/Notes\n/Users/me/a b.txt")
    }

    @Test func theRootFolderKeepsItsSlash() {
        #expect(CopyPath.posixPath(for: URL(fileURLWithPath: "/", isDirectory: true)) == "/")
    }

    @Test func aSinglePathHasNoLineFeed() {
        #expect(CopyPath.text(for: [URL(fileURLWithPath: "/tmp/a.txt")]) == "/tmp/a.txt")
    }

    @Test func copyReplacesWhatThePasteboardHeld() {
        // A pasteboard of its own, so the user's clipboard is left alone.
        let pasteboard = NSPasteboard.withUniqueName()
        defer { pasteboard.releaseGlobally() }
        pasteboard.setString("old", forType: .string)
        let copied = CopyPath.copy("/tmp/a.txt\n/tmp/b.txt", to: pasteboard)
        #expect(copied)
        #expect(pasteboard.string(forType: .string) == "/tmp/a.txt\n/tmp/b.txt")
        #expect(pasteboard.types?.filter { $0 == .string }.count == 1)
    }
}
