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
        let built = MenuEntryConverter.menu(
            from: MenuModel.entries(for: .statusBar, settings: settings.snapshot),
            target: coordinator,
            action: #selector(ActionCoordinator.performMenuCommand(_:))
        )
        built.items.forEach(menu.addItem)
    }
}
