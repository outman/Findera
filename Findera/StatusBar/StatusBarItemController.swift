//
//  StatusBarItemController.swift
//  Findera
//

import AppKit

/// The menu bar status item. Its menu is rebuilt from the model every time it opens.
final class StatusBarItemController: NSObject, NSMenuDelegate {
    private let settings: AppSettings
    private let coordinator: ActionCoordinator
    private var statusItem: NSStatusItem?

    init(settings: AppSettings, coordinator: ActionCoordinator) {
        self.settings = settings
        self.coordinator = coordinator
        super.init()
    }

    func start() {
        guard statusItem == nil else { return }
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        let image = NSImage(named: "StatusBarGlyph")
        image?.isTemplate = true
        item.button?.image = image
        item.button?.imageScaling = .scaleProportionallyDown
        item.button?.toolTip = "Findera"
        let menu = NSMenu(title: "")
        menu.delegate = self
        item.menu = menu
        statusItem = item
    }

    func stop() {
        guard let statusItem else { return }
        NSStatusBar.system.removeStatusItem(statusItem)
        self.statusItem = nil
    }

    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.items.forEach(menu.removeItem)
        let registry = settings.registry
        let items = MenuEntryConverter.items(
            for: MenuModel.entries(for: .statusBar, settings: settings.snapshot),
            target: coordinator,
            action: #selector(ActionCoordinator.performMenuCommand(_:)),
            iconFor: { Self.menuIcon(for: $0, registry: registry) }
        )
        for item in items {
            menu.addItem(item)
        }
    }

    static func menuIcon(for entry: MenuEntry, registry: TerminalRegistry) -> NSImage? {
        switch entry {
        case .action(.newFile):
            symbol("doc.badge.plus")
        case .action(.copyPath):
            symbol("clipboard")
        case .action(.openTerminal):
            symbol("terminal")
        case .submenu:
            symbol("arrow.up.forward.app")
        case .terminal(let terminal):
            terminalIcon(for: terminal, registry: registry) ?? symbol("terminal")
        case .settings:
            symbol("gearshape")
        case .quit:
            symbol("power")
        case .separator:
            nil
        }
    }

    private static func symbol(_ name: String) -> NSImage? {
        NSImage(systemSymbolName: name, accessibilityDescription: nil)
    }

    private static func terminalIcon(for terminal: TerminalID, registry: TerminalRegistry) -> NSImage? {
        guard let url = registry.appURL(for: terminal) else { return nil }
        let icon = (NSWorkspace.shared.icon(forFile: url.path).copy() as? NSImage)
            ?? NSWorkspace.shared.icon(forFile: url.path)
        icon.size = NSSize(width: 16, height: 16)
        return icon
    }
}
