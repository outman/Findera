//
//  MenuEntryConverter.swift
//  Findera
//

import AppKit

/// Builds an `NSMenu` from menu entries. The target must stay alive while the menu is shown.
enum MenuEntryConverter {
    static func menu(from entries: [MenuEntry], target: AnyObject?, action: Selector?) -> NSMenu {
        let menu = NSMenu(title: "")
        for entry in entries {
            menu.addItem(item(for: entry, target: target, action: action))
        }
        return menu
    }

    private static func item(for entry: MenuEntry, target: AnyObject?, action: Selector?) -> NSMenuItem {
        switch entry {
        case .separator:
            return NSMenuItem.separator()
        case .submenu(_, _, let entries):
            let item = NSMenuItem(title: entry.title, action: nil, keyEquivalent: "")
            item.submenu = menu(from: entries, target: target, action: action)
            return item
        case .quit:
            return NSMenuItem(title: entry.title, action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        case .settings:
            return commandItem(entry.title, .settings, target: target, action: action)
        case .action(let appAction):
            return commandItem(entry.title, .action(appAction, terminal: nil), target: target, action: action)
        case .terminal(let terminal):
            return commandItem(entry.title, .action(.openTerminal, terminal: terminal), target: target, action: action)
        }
    }

    private static func commandItem(
        _ title: String, _ command: MenuCommand, target: AnyObject?, action: Selector?
    ) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: "")
        item.target = target
        item.identifier = NSUserInterfaceItemIdentifier(command.identifier)
        return item
    }
}

extension MenuCommand {
    /// Reads the command back from a clicked item.
    init?(menuItem: NSMenuItem) {
        guard let identifier = menuItem.identifier?.rawValue else { return nil }
        self.init(identifier: identifier)
    }
}
