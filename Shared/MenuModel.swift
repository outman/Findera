//
//  MenuModel.swift
//  Findera
//

import Foundation

/// Where a menu appears.
nonisolated enum MenuPlacement: Sendable {
    case toolbar
    case contextMenu
    case statusBar
}

/// One line of a menu.
nonisolated indirect enum MenuEntry: Equatable {
    case action(AppAction)
    case terminal(TerminalID)
    case submenu(key: String, fallback: String, entries: [MenuEntry])
    case separator
    case settings
    case quit

    var title: String {
        switch self {
        case .action(let action): action.title
        case .terminal(let terminal): terminal.displayName
        case .submenu(let key, let fallback, _): L10n.text(key, fallback)
        case .settings: L10n.text("menu.settings", "Settings")
        case .quit: L10n.text("menu.quit", "Quit Findera")
        case .separator: ""
        }
    }

    /// The command behind the entries that are commands, nil for the others.
    var command: MenuCommand? {
        switch self {
        case .action(let action): .action(action, terminal: nil)
        case .terminal(let terminal): .action(.openTerminal, terminal: terminal)
        case .settings: .settings
        case .submenu, .separator, .quit: nil
        }
    }
}

/// What a menu item asks for when clicked.
/// Inside the app it travels on the item's identifier. Finder passes a click back to a Sync
/// extension as the item's action alone, so a menu for the extension gives each command an
/// action of its own.
nonisolated enum MenuCommand: Equatable {
    case settings
    case action(AppAction, terminal: TerminalID?)

    var identifier: String {
        switch self {
        case .settings: "settings"
        case .action(.newFile, nil): "newFile"
        case .action(.copyPath, nil): "copyPath"
        case .action(.openTerminal, nil): "openTerminal"
        case .action(.openTerminal, .some(let terminal)): "openTerminal.\(terminal.rawValue)"
        case .action: "unknown"
        }
    }

    init?(identifier: String) {
        switch identifier {
        case "settings": self = .settings
        case "newFile": self = .action(.newFile, terminal: nil)
        case "copyPath": self = .action(.copyPath, terminal: nil)
        case "openTerminal": self = .action(.openTerminal, terminal: nil)
        default:
            guard identifier.hasPrefix("openTerminal."),
                  let terminal = TerminalID(rawValue: String(identifier.dropFirst("openTerminal.".count))) else {
                return nil
            }
            self = .action(.openTerminal, terminal: terminal)
        }
    }
}

/// Decides what each menu shows.
nonisolated enum MenuModel {
    /// Which targets the current Finder state can provide.
    struct Availability: Equatable, Sendable {
        var directory: Bool
        var paths: Bool
    }

    static func entries(
        for placement: MenuPlacement,
        settings: SharedSettings.Snapshot,
        availability: Availability = Availability(directory: true, paths: true)
    ) -> [MenuEntry] {
        let shown: [AppAction]
        switch placement {
        case .contextMenu where !settings.contextMenuEnabled:
            shown = []
        case .contextMenu:
            shown = AppAction.displayOrder.filter(settings.contextMenuActions.contains)
        default:
            shown = AppAction.displayOrder
        }

        var functions: [MenuEntry] = []
        for action in shown {
            switch action {
            case .newFile, .openTerminal:
                guard availability.directory else { continue }
            case .copyPath:
                guard availability.paths else { continue }
            }
            functions.append(.action(action))
            if action == .openTerminal {
                let others = settings.menuTerminals.filter { $0 != settings.defaultTerminal }
                if !others.isEmpty {
                    functions.append(.submenu(
                        key: "menu.openWithOther",
                        fallback: "Open with Another Terminal",
                        entries: others.map { MenuEntry.terminal($0) }
                    ))
                }
            }
        }

        switch placement {
        case .contextMenu:
            guard !functions.isEmpty else { return [] }
            if settings.contextMenuUseSubmenu {
                return [.submenu(key: "menu.findera", fallback: "Findera", entries: functions)]
            }
            return functions
        case .toolbar:
            return functions + [.separator, .settings]
        case .statusBar:
            return functions + [.separator, .settings, .quit]
        }
    }
}
