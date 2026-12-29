//
//  CopyPath.swift
//  Findera
//

import AppKit

/// Puts POSIX paths on the clipboard.
enum CopyPath {
    /// One path per line. Like Finder's "Copy as Pathname", a folder has no trailing slash.
    nonisolated static func text(for paths: [URL]) -> String {
        paths.map(posixPath).joined(separator: "\n")
    }

    /// `URL.path` keeps a folder's trailing slash on some systems and drops it on others,
    /// so make the result the same everywhere.
    nonisolated static func posixPath(for url: URL) -> String {
        let path = url.path
        return path.count > 1 && path.hasSuffix("/") ? String(path.dropLast()) : path
    }

    @discardableResult
    static func copy(_ text: String, to pasteboard: NSPasteboard = .general) -> Bool {
        pasteboard.clearContents()
        return pasteboard.setString(text, forType: .string)
    }
}
