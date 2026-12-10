//
//  AppSettingsTests.swift
//  FinderaTests
//

import Foundation
import Testing
@testable import Findera

@MainActor
struct AppSettingsTests {
    private let app = URL(fileURLWithPath: "/System/Applications/Utilities/Terminal.app")
    private var registry: TerminalRegistry { TerminalRegistry(appURLs: [.terminal: app, .iterm2: app]) }

    @Test func defaultsShowTheStatusItemAndEveryInstalledTerminal() {
        let settings = makeSettings()
        #expect(settings.showStatusItem)
        #expect(settings.installed == [.terminal, .iterm2])
        #expect(settings.menuTerminals == [.terminal, .iterm2])
        #expect(settings.defaultTerminal == .terminal)
        #expect(settings.contextMenuEnabled)
        #expect(settings.contextMenuActions == Set(AppAction.allCases))
        #expect(!settings.contextMenuUseSubmenu)
    }

    @Test func hiddenTerminalsLeaveTheMenus() {
        let settings = makeSettings()
        settings.shownTerminals = [.iterm2]
        #expect(settings.menuTerminals == [.iterm2])
        #expect(settings.defaultTerminal == .iterm2)
    }

    @Test func theChosenDefaultTerminalIsUsed() {
        let settings = makeSettings()
        settings.preferredTerminal = .iterm2
        #expect(settings.defaultTerminal == .iterm2)
    }

    @Test func contextMenuChoicesReachTheExtension() {
        let shared = makeDefaults()
        let settings = AppSettings(defaults: makeDefaults(), sharedDefaults: shared, registry: registry)
        settings.contextMenuEnabled = false
        settings.contextMenuActions = [.copyPath]
        settings.contextMenuUseSubmenu = true
        let snapshot = SharedSettings.read(from: shared)
        #expect(!snapshot.contextMenuEnabled)
        #expect(snapshot.contextMenuActions == [.copyPath])
        #expect(snapshot.contextMenuUseSubmenu)
        #expect(snapshot.menuTerminals == [.terminal, .iterm2])
    }

    @Test func choicesAreRemembered() {
        let defaults = makeDefaults()
        let settings = AppSettings(defaults: defaults, sharedDefaults: nil, registry: registry)
        settings.showStatusItem = false
        settings.shownTerminals = [.iterm2]
        let reopened = AppSettings(defaults: defaults, sharedDefaults: nil, registry: registry)
        #expect(!reopened.showStatusItem)
        #expect(reopened.menuTerminals == [.iterm2])
    }

    @Test func changingTheStatusItemNotifiesTheObserver() {
        let settings = makeSettings()
        var seen: [Bool] = []
        settings.onShowStatusItemChange = { seen.append($0) }
        settings.showStatusItem = false
        settings.showStatusItem = true
        #expect(seen == [false, true])
    }

    /// Settings on throwaway defaults, one object for the app's own and one for the shared ones.
    private func makeSettings(shared: UserDefaults? = nil) -> AppSettings {
        AppSettings(defaults: makeDefaults(), sharedDefaults: shared ?? makeDefaults(), registry: registry)
    }
}
