//
//  MenuEntryConverter.swift
//  Findera
//

import AppKit

/// Builds menu items from menu entries.
enum MenuEntryConverter {
    /// A new menu for use inside the app. Every command item sends `action` to `target`, which
    /// must stay alive while the menu is shown, and carries its command on its identifier.
    static func menu(from entries: [MenuEntry], target: AnyObject?, action: Selector?) -> NSMenu {
        menu(from: entries, click: .shared(target: target, action: action))
    }

    /// New items for the entries, not in any menu yet. AppKit refuses to move an item out of a
    /// menu it already belongs to, so build them for the menu that will hold them.
    static func items(
        for entries: [MenuEntry],
        target: AnyObject?,
        action: Selector?,
        iconFor: ((MenuEntry) -> NSImage?)? = nil
    ) -> [NSMenuItem] {
        entries.map { item(for: $0, click: .shared(target: target, action: action), iconFor: iconFor) }
    }

    /// A new menu for a Finder Sync extension. Each command item sends an action of its own and
    /// has no target. Finder passes a click back to the extension as the item's action alone,
    /// delivered to the extension's principal object, so nothing else can be counted on to come
    /// back. Apple's own Finder Sync template builds its menu this way.
    static func menu(from entries: [MenuEntry], actionFor: @escaping (MenuCommand) -> Selector) -> NSMenu {
        menu(from: entries, click: .own(actionFor))
    }

    /// How a command item reports that it was clicked.
    private enum Click {
        case shared(target: AnyObject?, action: Selector?)
        case own((MenuCommand) -> Selector)
    }

    private static func menu(
        from entries: [MenuEntry],
        click: Click,
        iconFor: ((MenuEntry) -> NSImage?)? = nil
    ) -> NSMenu {
        let menu = NSMenu(title: "")
        for entry in entries {
            menu.addItem(item(for: entry, click: click, iconFor: iconFor))
        }
        return menu
    }

    private static func item(
        for entry: MenuEntry,
        click: Click,
        iconFor: ((MenuEntry) -> NSImage?)? = nil
    ) -> NSMenuItem {
        let menuItem: NSMenuItem
        switch entry {
        case .separator:
            return NSMenuItem.separator()
        case .submenu(_, _, let entries):
            menuItem = NSMenuItem(title: entry.title, action: nil, keyEquivalent: "")
            menuItem.submenu = menu(from: entries, click: click, iconFor: iconFor)
        case .quit:
            menuItem = NSMenuItem(title: entry.title, action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        case .settings, .action, .terminal:
            menuItem = commandItem(entry, click: click)
        }
        if let image = iconFor?(entry) {
            menuItem.image = image
            if #available(macOS 27.0, *) {
                menuItem.preferredImageVisibility = .visible
            }
        }
        return menuItem
    }

    private static func commandItem(_ entry: MenuEntry, click: Click) -> NSMenuItem {
        let item = NSMenuItem(title: entry.title, action: nil, keyEquivalent: "")
        if let command = entry.command {
            item.identifier = NSUserInterfaceItemIdentifier(command.identifier)
            switch click {
            case .shared(let target, let action):
                item.target = target
                item.action = action
            case .own(let actionFor):
                item.action = actionFor(command)
            }
        }
        return item
    }
}

extension MenuCommand {
    /// Reads the command back from an item that was clicked inside the app.
    init?(menuItem: NSMenuItem) {
        guard let identifier = menuItem.identifier?.rawValue else { return nil }
        self.init(identifier: identifier)
    }
}
