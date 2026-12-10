//
//  SharedSettingsTests.swift
//  FinderaTests
//

import Foundation
import Testing
@testable import Findera

struct SharedSettingsTests {
    @Test func missingKeysReadAsDefaults() {
        #expect(SharedSettings.read(from: nil) == SharedSettings.Snapshot())
    }

    @Test func writtenValuesReadBack() {
        let defaults = makeDefaults()
        let snapshot = SharedSettings.Snapshot(
            contextMenuEnabled: false,
            contextMenuActions: [.copyPath],
            contextMenuUseSubmenu: true,
            menuTerminals: [.iterm2, .ghostty],
            defaultTerminal: .ghostty
        )
        SharedSettings.write(snapshot, to: defaults)
        #expect(SharedSettings.read(from: defaults) == snapshot)
    }

    @Test func invalidStoredValuesFallBack() {
        let defaults = makeDefaults()
        defaults.set(["bogus", "copyPath"], forKey: SharedSettings.Key.contextMenuActions)
        defaults.set(["bogus"], forKey: SharedSettings.Key.menuTerminals)
        defaults.set("bogus", forKey: SharedSettings.Key.defaultTerminal)
        let snapshot = SharedSettings.read(from: defaults)
        #expect(snapshot.contextMenuActions == [.copyPath])
        #expect(snapshot.menuTerminals == [.terminal])
        #expect(snapshot.defaultTerminal == .terminal)
    }

    @Test func aDefaultTerminalOutsideTheMenuFallsBackToTheFirstOne() {
        let defaults = makeDefaults()
        defaults.set(["iterm2", "ghostty"], forKey: SharedSettings.Key.menuTerminals)
        defaults.set("terminal", forKey: SharedSettings.Key.defaultTerminal)
        let snapshot = SharedSettings.read(from: defaults)
        #expect(snapshot.defaultTerminal == .iterm2)
    }
}
