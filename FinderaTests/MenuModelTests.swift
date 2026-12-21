//
//  MenuModelTests.swift
//  FinderaTests
//

import AppKit
import Testing
@testable import Findera

@MainActor
struct MenuModelTests {
    private let twoTerminals = SharedSettings.Snapshot(
        contextMenuEnabled: true,
        contextMenuActions: [.newFile, .copyPath, .openTerminal],
        contextMenuUseSubmenu: false,
        menuTerminals: [.terminal, .iterm2],
        defaultTerminal: .iterm2
    )

    @Test func toolbarListsTheFunctionsThenSettings() {
        let expected: [MenuEntry] = [
            .action(.newFile),
            .action(.copyPath),
            .action(.openTerminal),
            .submenu(key: "menu.openWithOther", fallback: "Open with Another Terminal", entries: [.terminal(.terminal)]),
            .separator,
            .settings,
        ]
        #expect(MenuModel.entries(for: .toolbar, settings: twoTerminals) == expected)
    }

    @Test func menuBarMenuAlsoHasQuit() {
        let entries = MenuModel.entries(for: .statusBar, settings: twoTerminals)
        #expect(entries.suffix(3) == [.separator, .settings, .quit])
    }

    @Test func aSingleTerminalLeavesNoSubmenu() {
        let single = SharedSettings.Snapshot(menuTerminals: [.iterm2], defaultTerminal: .iterm2)
        #expect(MenuModel.entries(for: .toolbar, settings: single) == [.action(.newFile), .action(.copyPath), .action(.openTerminal), .separator, .settings])
    }

    @Test func contextMenuDefaultsToTheFunctionsFlat() {
        #expect(MenuModel.entries(for: .contextMenu, settings: twoTerminals) == [.action(.newFile), .action(.copyPath), .action(.openTerminal), .submenu(key: "menu.openWithOther", fallback: "Open with Another Terminal", entries: [.terminal(.terminal)])])
    }

    @Test func contextMenuCanBeTurnedOff() {
        let off = SharedSettings.Snapshot(contextMenuEnabled: false)
        #expect(MenuModel.entries(for: .contextMenu, settings: off).isEmpty)
    }

    @Test func contextMenuShowsOnlyTheChosenFunctions() {
        let some = SharedSettings.Snapshot(contextMenuActions: [.openTerminal, .copyPath])
        #expect(MenuModel.entries(for: .contextMenu, settings: some) == [.action(.copyPath), .action(.openTerminal)])
    }

    @Test func contextMenuCanBeGroupedUnderASubmenu() {
        var grouped = twoTerminals
        grouped.contextMenuUseSubmenu = true
        let entries = MenuModel.entries(for: .contextMenu, settings: grouped)
        guard let first = entries.first, case .submenu(let key, let fallback, let inner) = first else {
            Issue.record("expected one submenu, got \(entries)")
            return
        }
        #expect(key == "menu.findera")
        #expect(fallback == "Findera")
        #expect(inner.count == 4)
    }

    @Test func functionsWithoutATargetAreLeftOut() {
        let entries = MenuModel.entries(for: .contextMenu, settings: twoTerminals, availability: .init(directory: false, paths: true))
        #expect(entries == [.action(.copyPath)])
    }

    @Test func menuItemsCarryTheirCommand() {
        let entries: [MenuEntry] = [.action(.newFile), .terminal(.ghostty), .settings, .quit, .separator]
        let menu = MenuEntryConverter.menu(from: entries, target: nil, action: nil)
        // The system may tag the Quit item with an identifier of its own, so only the commands are checked by it.
        #expect(menu.items.map(\.identifier?.rawValue).prefix(3) == ["newFile", "openTerminal.ghostty", "settings"])
        #expect(menu.items[3].action == #selector(NSApplication.terminate(_:)))
        #expect(menu.items[4].isSeparatorItem)
    }

    @Test func commandsRoundTripThroughIdentifiers() {
        let commands: [MenuCommand] = [.settings, .action(.newFile, terminal: nil), .action(.copyPath, terminal: nil), .action(.openTerminal, terminal: nil), .action(.openTerminal, terminal: .kitty)]
        for command in commands {
            #expect(MenuCommand(identifier: command.identifier) == command)
        }
        #expect(MenuCommand(identifier: "openTerminal.bogus") == nil)
        #expect(MenuCommand(identifier: "") == nil)
    }

    @Test func itemsForFinderSendTheirOwnActionAndHaveNoTarget() {
        let entries: [MenuEntry] = [
            .action(.newFile),
            .submenu(key: "menu.openWithOther", fallback: "Open with Another Terminal", entries: [.terminal(.ghostty)]),
            .separator,
            .settings,
        ]
        var asked: [MenuCommand] = []
        let menu = MenuEntryConverter.menu(from: entries) { command in
            asked.append(command)
            return #selector(MenuHost.clicked)
        }
        #expect(asked == [.action(.newFile, terminal: nil), .action(.openTerminal, terminal: .ghostty), .settings])
        let commandItems = [menu.items[0], menu.items[3]] + (menu.items[1].submenu?.items ?? [])
        #expect(commandItems.allSatisfy { $0.target == nil && $0.action == #selector(MenuHost.clicked) })
    }

    @Test func settingsTitleHasNoEllipsis() {
        #expect(!MenuEntry.settings.title.hasSuffix("…"))
        #expect(!MenuEntry.settings.title.hasSuffix("..."))
    }
}

private final class MenuHost: NSObject {
    @objc func clicked() {}
}
