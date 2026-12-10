//
//  AppSettings.swift
//  Findera
//

import AppKit
import Observation
import ServiceManagement

/// The app's settings. The ones the extension needs are also written to the shared defaults.
@Observable
final class AppSettings {
    static let shared = AppSettings(defaults: .standard, sharedDefaults: AppGroup.defaults, registry: .live)

    private enum Key {
        static let showStatusItem = "statusItem.visible"
        static let shownTerminals = "terminals.shown"
        static let preferredTerminal = "terminals.default"
    }

    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let sharedDefaults: UserDefaults?
    @ObservationIgnored private(set) var registry: TerminalRegistry

    /// Runs after `showStatusItem` changes, so the status item can be added or removed.
    @ObservationIgnored var onShowStatusItemChange: (@MainActor (Bool) -> Void)?

    var showStatusItem: Bool {
        didSet {
            defaults.set(showStatusItem, forKey: Key.showStatusItem)
            onShowStatusItemChange?(showStatusItem)
        }
    }
    var launchAtLogin: Bool {
        didSet { setLaunchAtLogin(launchAtLogin) }
    }
    var launchAtLoginFailure: String?
    var contextMenuEnabled: Bool {
        didSet { publish() }
    }
    var contextMenuActions: Set<AppAction> {
        didSet { publish() }
    }
    var contextMenuUseSubmenu: Bool {
        didSet { publish() }
    }
    /// nil means every installed terminal.
    var shownTerminals: Set<TerminalID>? {
        didSet {
            defaults.set(shownTerminals?.map(\.rawValue), forKey: Key.shownTerminals)
            publish()
        }
    }
    var preferredTerminal: TerminalID? {
        didSet {
            defaults.set(preferredTerminal?.rawValue, forKey: Key.preferredTerminal)
            publish()
        }
    }

    /// What the menus show, worked out from the choices above.
    private(set) var installed: [TerminalID] = []
    private(set) var menuTerminals: [TerminalID] = [.terminal]
    private(set) var defaultTerminal: TerminalID = .terminal

    init(defaults: UserDefaults, sharedDefaults: UserDefaults?, registry: TerminalRegistry) {
        self.defaults = defaults
        self.sharedDefaults = sharedDefaults
        self.registry = registry

        if defaults.object(forKey: Key.showStatusItem) != nil {
            showStatusItem = defaults.bool(forKey: Key.showStatusItem)
        } else {
            showStatusItem = true
        }
        launchAtLogin = SMAppService.mainApp.status == .enabled

        let shared = SharedSettings.read(from: sharedDefaults)
        contextMenuEnabled = shared.contextMenuEnabled
        contextMenuActions = shared.contextMenuActions
        contextMenuUseSubmenu = shared.contextMenuUseSubmenu
        shownTerminals = defaults.stringArray(forKey: Key.shownTerminals).map { Set($0.compactMap(TerminalID.init(rawValue:))) }
        preferredTerminal = defaults.string(forKey: Key.preferredTerminal).flatMap(TerminalID.init(rawValue:))

        publish()
    }

    var launchAtLoginNeedsApproval: Bool {
        SMAppService.mainApp.status == .requiresApproval
    }

    /// The settings the extension reads.
    var snapshot: SharedSettings.Snapshot {
        SharedSettings.Snapshot(
            contextMenuEnabled: contextMenuEnabled,
            contextMenuActions: contextMenuActions,
            contextMenuUseSubmenu: contextMenuUseSubmenu,
            menuTerminals: menuTerminals,
            defaultTerminal: defaultTerminal
        )
    }

    func refreshTerminals() {
        registry = .live
        publish()
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
            launchAtLoginFailure = nil
        } catch {
            launchAtLoginFailure = L10n.format("settings.launchAtLogin.failed", "Can't change launch at login: %@", error.localizedDescription)
        }
    }

    /// Works out what the menus show and tells the extension.
    private func publish() {
        installed = registry.installed
        let selection = TerminalSelection.resolve(installed: installed, enabled: shownTerminals, defaultTerminal: preferredTerminal)
        menuTerminals = selection.menu
        defaultTerminal = selection.default
        SharedSettings.write(snapshot, to: sharedDefaults)
    }
}
