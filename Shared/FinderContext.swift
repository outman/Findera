//
//  FinderContext.swift
//  Findera
//

import Foundation

/// The Finder state a function works on.
nonisolated struct FinderContext: Codable, Equatable, Sendable {
    /// The current directory. nil when Finder reports none.
    var targeted: URL?
    /// The selected items, in the order Finder reports them.
    var items: [URL]

    init(targeted: URL? = nil, items: [URL] = []) {
        self.targeted = targeted
        self.items = items
    }
}

/// Works out what a function acts on.
nonisolated enum TargetResolver {
    /// The folder for New File and Open Terminal:
    /// the first selected item, or the current directory when nothing is selected.
    static func directory(for context: FinderContext) -> URL? {
        if let first = context.items.first {
            return isDirectory(first) ? first : first.deletingLastPathComponent()
        }
        return context.targeted
    }

    /// The items for Copy Path: every selected item, or the current directory.
    static func paths(for context: FinderContext) -> [URL] {
        if !context.items.isEmpty {
            return context.items
        }
        return context.targeted.map { [$0] } ?? []
    }

    /// Finder reports folders with a trailing slash, which is the only hint for a missing item.
    static func isDirectory(_ url: URL) -> Bool {
        var isDirectory: ObjCBool = false
        if FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory) {
            return isDirectory.boolValue
        }
        return url.hasDirectoryPath
    }
}
