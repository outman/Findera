//
//  AppDelegate.swift
//  Findera
//

import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let settings = AppSettings.shared
    private let coordinator = ActionCoordinator()
    private var statusItemController: StatusBarItemController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard !isRunningTests else { return }
        SettingsWindow.prepare()
        settings.refreshTerminals()
        settings.onShowStatusItemChange = { [weak self] shown in
            if shown {
                self?.statusItemController?.start()
            } else {
                self?.statusItemController?.stop()
            }
        }
        statusItemController = StatusBarItemController(settings: settings, coordinator: coordinator)
        if settings.showStatusItem {
            statusItemController?.start()
        }
    }

    func application(_ application: NSApplication, open urls: [URL]) {
        guard !isRunningTests else { return }
        for url in urls {
            coordinator.handle(url)
        }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !isRunningTests && !flag {
            coordinator.showSettings()
        }
        return true
    }

    private var isRunningTests: Bool {
        ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
    }
}
