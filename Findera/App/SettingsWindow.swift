//
//  SettingsWindow.swift
//  Findera
//

import AppKit
import SwiftUI

/// Opens the window the `Settings` scene provides.
///
/// SwiftUI only opens that scene through the action it hands to its views. The older
/// `showSettingsWindow:` action can be accepted without opening anything, as seen on macOS 27,
/// and the scene's own views don't exist until it has opened once. So a window that is never
/// shown keeps a view around whose only job is to pass the action on.
enum SettingsWindow {
    @available(macOS 15.0, *) private static var openSettings: OpenSettingsAction?
    private static var hostWindow: NSWindow?

    /// Runs once at launch, before the first call to `show()`.
    static func prepare() {
        guard #available(macOS 15.0, *) else { return }
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 1, height: 1), styleMask: .borderless, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = NSHostingView(rootView: SettingsOpener())
        window.contentView?.layoutSubtreeIfNeeded()
        hostWindow = window
    }

    static func show() {
        AppActivation.bringToFront()
        if #available(macOS 15.0, *), let openSettings {
            openSettings()
        } else {
            NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
        }
    }

    @available(macOS 15.0, *)
    static func capture(_ action: OpenSettingsAction) {
        openSettings = action
    }
}

/// Passes the action that opens the Settings scene on to `SettingsWindow`.
@available(macOS 15.0, *)
private struct SettingsOpener: View {
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        Color.clear
            .frame(width: 1, height: 1)
            .onAppear { SettingsWindow.capture(openSettings) }
    }
}

/// Brings the app to the front, so a window can take keyboard focus.
/// `NSApp.activate` is refused when the app has no right to activate, as after a URL was
/// opened in the background. The call through `NSRunningApplication` still works then, a moment
/// later. The app is unhidden first because it hides itself after copying a path.
enum AppActivation {
    static func bringToFront() {
        NSApp.unhide(nil)
        NSApp.activate(ignoringOtherApps: true)
        NSRunningApplication.current.activate(options: [])
    }
}
