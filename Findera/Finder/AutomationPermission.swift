//
//  AutomationPermission.swift
//  Findera
//

import AppKit
import CoreServices

/// The "control Finder" automation permission, which only the menu bar menu needs.
enum AutomationPermission {
    /// Finder reports only a denial; "not asked yet" reads as not denied.
    static var isDenied: Bool {
        let descriptor = NSAppleEventDescriptor(bundleIdentifier: "com.apple.finder")
        var target: AEDesc = descriptor.aeDesc!.pointee
        return AEDeterminePermissionToAutomateTarget(&target, typeWildCard, typeWildCard, false) == errAEEventNotPermitted
    }

    static func showSettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Automation") {
            NSWorkspace.shared.open(url)
        }
    }
}
