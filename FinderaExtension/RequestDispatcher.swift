//
//  RequestDispatcher.swift
//  FinderaExtension
//

import Cocoa
import OSLog

/// Hands a findera:// URL to the system, which starts the app or gives the URL to the running app.
protocol RequestDispatching: AnyObject {
    func dispatch(_ url: URL)
}

final class WorkspaceRequestDispatcher: RequestDispatching {
    private let log = Logger(subsystem: "cn.basecrypto.Findera", category: "extension")

    func dispatch(_ url: URL) {
        // NSWorkspace.open returns false instead of throwing when it can't open the URL.
        if NSWorkspace.shared.open(url) {
            log.info("Dispatched \(url.absoluteString, privacy: .public)")
        } else {
            log.error("Dispatch failed: NSWorkspace.open returned false for \(url.absoluteString, privacy: .public)")
        }
    }
}
