//
//  SharedSettings.swift
//  Findera
//

import Foundation

/// The settings the extension reads. The app writes them; the extension only reads.
nonisolated enum SharedSettings {
    enum Key {
        static let contextMenuEnabled = "contextMenu.enabled"
        static let contextMenuActions = "contextMenu.actions"
        static let contextMenuUseSubmenu = "contextMenu.useSubmenu"
        static let menuTerminals = "menu.terminals"
        static let defaultTerminal = "menu.defaultTerminal"
    }

    struct Snapshot: Equatable, Sendable {
        var contextMenuEnabled = true
        var contextMenuActions: Set<AppAction> = Set(AppAction.allCases)
        var contextMenuUseSubmenu = false
        var menuTerminals: [TerminalID] = [.terminal]
        var defaultTerminal: TerminalID = .terminal
    }

    static func read(from defaults: UserDefaults?) -> Snapshot {
        var snapshot = Snapshot()
        guard let defaults else { return snapshot }

        if defaults.object(forKey: Key.contextMenuEnabled) != nil {
            snapshot.contextMenuEnabled = defaults.bool(forKey: Key.contextMenuEnabled)
        }
        if let raw = defaults.stringArray(forKey: Key.contextMenuActions) {
            snapshot.contextMenuActions = Set(raw.compactMap(AppAction.init(rawValue:)))
        }
        if defaults.object(forKey: Key.contextMenuUseSubmenu) != nil {
            snapshot.contextMenuUseSubmenu = defaults.bool(forKey: Key.contextMenuUseSubmenu)
        }
        if let terminals = defaults.stringArray(forKey: Key.menuTerminals)?.compactMap(TerminalID.init(rawValue:)),
           !terminals.isEmpty {
            snapshot.menuTerminals = terminals
        }
        // The list is never empty here, so the default terminal is always one of the listed ones.
        if let terminal = defaults.string(forKey: Key.defaultTerminal).flatMap(TerminalID.init(rawValue:)),
           snapshot.menuTerminals.contains(terminal) {
            snapshot.defaultTerminal = terminal
        } else {
            snapshot.defaultTerminal = snapshot.menuTerminals[0]
        }
        return snapshot
    }

    static func write(_ snapshot: Snapshot, to defaults: UserDefaults?) {
        guard let defaults else { return }
        defaults.set(snapshot.contextMenuEnabled, forKey: Key.contextMenuEnabled)
        defaults.set(snapshot.contextMenuActions.map(\.rawValue).sorted(), forKey: Key.contextMenuActions)
        defaults.set(snapshot.contextMenuUseSubmenu, forKey: Key.contextMenuUseSubmenu)
        defaults.set(snapshot.menuTerminals.map(\.rawValue), forKey: Key.menuTerminals)
        defaults.set(snapshot.defaultTerminal.rawValue, forKey: Key.defaultTerminal)
    }
}
