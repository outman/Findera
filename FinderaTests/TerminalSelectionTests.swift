//
//  TerminalSelectionTests.swift
//  FinderaTests
//

import Testing
@testable import Findera

struct TerminalSelectionTests {
    @Test func everyInstalledTerminalShowsWhenNothingIsChosen() {
        let selection = TerminalSelection.resolve(installed: [.terminal, .iterm2, .ghostty], enabled: nil, defaultTerminal: nil)
        #expect(selection.menu == [.terminal, .iterm2, .ghostty])
        #expect(selection.default == .terminal)
    }

    @Test func hiddenTerminalsLeaveTheMenu() {
        let selection = TerminalSelection.resolve(installed: [.terminal, .iterm2, .ghostty], enabled: [.ghostty, .terminal], defaultTerminal: nil)
        #expect(selection.menu == [.terminal, .ghostty])
    }

    @Test func theDefaultTerminalStaysWhenItIsStillShown() {
        let selection = TerminalSelection.resolve(installed: [.terminal, .iterm2], enabled: nil, defaultTerminal: .iterm2)
        #expect(selection.default == .iterm2)
    }

    @Test func anUninstalledOrDefaultHiddenTerminalFallsBack() {
        let selection = TerminalSelection.resolve(installed: [.terminal, .iterm2], enabled: [.terminal], defaultTerminal: .iterm2)
        #expect(selection.menu == [.terminal])
        #expect(selection.default == .terminal)
    }

    @Test func noInstalledTerminalStillOffersTerminal() {
        let selection = TerminalSelection.resolve(installed: [], enabled: nil, defaultTerminal: nil)
        #expect(selection.menu == [.terminal])
        #expect(selection.default == .terminal)
    }
}
