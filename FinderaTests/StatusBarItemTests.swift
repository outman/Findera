//
//  StatusBarItemTests.swift
//  FinderaTests
//

import AppKit
import Testing
@testable import Findera

@MainActor
struct StatusBarItemTests {
    @Test func menuNeedsUpdateRebuildsTheMenuInPlace() {
        let settings = AppSettings(defaults: makeDefaults(), sharedDefaults: nil, registry: TerminalRegistry(appURLs: [:]))
        let coordinator = ActionCoordinator(settings: settings, finderQuery: FinderScriptQuery())
        let controller = StatusBarItemController(settings: settings, coordinator: coordinator)
        let menu = NSMenu(title: "")
        menu.delegate = controller
        menu.addItem(NSMenuItem(title: "placeholder", action: nil, keyEquivalent: ""))

        controller.menuNeedsUpdate(menu)

        // No terminal is installed, so "Open with Another Terminal" is left out.
        // The system tags the Quit item with an identifier of its own, so it is checked by its action.
        #expect(menu.items.map(\.identifier?.rawValue).prefix(5) == ["newFile", "copyPath", "openTerminal", nil, "settings"])
        #expect(menu.items[5].action == #selector(NSApplication.terminate(_:)))
        #expect(menu.items.allSatisfy { $0.menu === menu })
        #expect(menu.items.filter { !$0.isSeparatorItem }.allSatisfy { $0.image != nil })
        #expect(menu.items[3].image == nil)
        if #available(macOS 27.0, *) {
            #expect(menu.items.filter { !$0.isSeparatorItem }.allSatisfy { $0.preferredImageVisibility == .visible })
        }
    }

    @Test func submenuItemsAlsoCarryIcons() {
        let registry = TerminalRegistry(appURLs: [
            .terminal: URL(fileURLWithPath: "/System/Applications/Utilities/Terminal.app"),
            .iterm2: URL(fileURLWithPath: "/Applications/iTerm.app"),
        ])
        let settings = AppSettings(defaults: makeDefaults(), sharedDefaults: nil, registry: registry)
        let coordinator = ActionCoordinator(settings: settings, finderQuery: FinderScriptQuery())
        let controller = StatusBarItemController(settings: settings, coordinator: coordinator)
        let menu = NSMenu(title: "")
        menu.delegate = controller

        controller.menuNeedsUpdate(menu)

        let submenuItem = menu.items.first { $0.submenu != nil }
        #expect(submenuItem?.image != nil)
        let childItems = submenuItem?.submenu?.items ?? []
        #expect(!childItems.isEmpty)
        #expect(childItems.allSatisfy { $0.image != nil })
        if #available(macOS 27.0, *) {
            #expect(submenuItem?.preferredImageVisibility == .visible)
            #expect(childItems.allSatisfy { $0.preferredImageVisibility == .visible })
        }
    }
}
