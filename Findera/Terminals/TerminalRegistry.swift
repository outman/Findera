//
//  TerminalRegistry.swift
//  Findera
//

import AppKit

/// The installed terminal apps.
nonisolated struct TerminalRegistry: Sendable {
    private let appURLs: [TerminalID: URL]

    init(appURLs: [TerminalID: URL]) {
        self.appURLs = appURLs
    }

    /// Finds every installed terminal by its bundle identifier.
    @MainActor static var live: TerminalRegistry {
        var appURLs: [TerminalID: URL] = [:]
        for terminal in TerminalID.allCases {
            if let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: terminal.bundleIdentifier) {
                appURLs[terminal] = url
            }
        }
        return TerminalRegistry(appURLs: appURLs)
    }

    func appURL(for terminal: TerminalID) -> URL? {
        appURLs[terminal]
    }

    /// In display order.
    var installed: [TerminalID] {
        TerminalID.allCases.filter { appURLs[$0] != nil }
    }
}
