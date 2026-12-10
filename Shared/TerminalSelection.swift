//
//  TerminalSelection.swift
//  Findera
//

import Foundation

/// Works out which terminals the menus list and which one "Open Terminal" uses.
nonisolated enum TerminalSelection {
    /// `enabled` nil means every installed terminal.
    static func resolve(
        installed: [TerminalID],
        enabled: Set<TerminalID>?,
        defaultTerminal: TerminalID?
    ) -> (menu: [TerminalID], default: TerminalID) {
        let shown = installed.filter { enabled?.contains($0) ?? true }
        let menu = shown.isEmpty ? [.terminal] : shown
        let chosen = defaultTerminal.flatMap { menu.contains($0) ? $0 : nil } ?? menu[0]
        return (menu, chosen)
    }
}
