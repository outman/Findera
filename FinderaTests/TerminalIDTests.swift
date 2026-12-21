//
//  TerminalIDTests.swift
//  FinderaTests
//

import Testing
@testable import Findera

struct TerminalIDTests {
    @Test func everyTerminalHasItsOwnBundleIdentifier() {
        let identifiers = TerminalID.allCases.map(\.bundleIdentifier)
        #expect(Set(identifiers).count == identifiers.count)
        #expect(identifiers.allSatisfy { !$0.isEmpty })
    }

    @Test func launchMethodsMatchWhatEachTerminalAccepts() {
        #expect(TerminalID.terminal.openMethod == .openFolder)
        #expect(TerminalID.iterm2.openMethod == .openFolder)
        #expect(TerminalID.ghostty.openMethod == .openFolder)
        #expect(TerminalID.wezterm.openMethod == .arguments(["start", "--cwd"]))
        #expect(TerminalID.alacritty.openMethod == .arguments(["--working-directory"]))
        #expect(TerminalID.kitty.openMethod == .arguments(["--single-instance", "--instance-group", "1", "--directory"]))
        #expect(TerminalID.tabby.openMethod == .arguments(["--directory"]))
    }

    @Test func aMenuTitleNamesItsTerminal() {
        #expect(TerminalID(menuTitle: TerminalID.ghostty.displayName) == .ghostty)
        #expect(TerminalID(menuTitle: TerminalID.kitty.displayName) == .kitty)
        #expect(TerminalID(menuTitle: MenuEntry.action(.openTerminal).title) == nil)
        #expect(TerminalID(menuTitle: "") == nil)
    }
}
