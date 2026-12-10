//
//  ExtensionStatus.swift
//  Findera
//

import AppKit
import FinderSync

/// Whether the user turned on the Finder Sync extension.
enum ExtensionStatus {
    static var isEnabled: Bool {
        FIFinderSyncController.isExtensionEnabled
    }

    /// Lets the system show its interface for managing extensions.
    static func showManagementInterface() {
        FIFinderSyncController.showExtensionManagementInterface()
    }

    /// Best effort: turns the extension on without System Settings.
    /// macOS 15 lacks the Finder switch in System Settings, so this is the way in there.
    static func enable() throws {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/pluginkit")
        process.arguments = ["-e", "use", "-i", "cn.basecrypto.Findera.FinderaExtension"]
        let errors = Pipe()
        process.standardError = errors
        try process.run()
        process.waitUntilExit()
        if process.terminationStatus != 0 {
            throw NSError(domain: NSCocoaErrorDomain, code: NSFileWriteUnknownError, userInfo: [
                NSLocalizedDescriptionKey: String(decoding: errors.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self),
            ])
        }
    }

    static func restartFinder() {
        NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.finder").first?.terminate()
    }
}
