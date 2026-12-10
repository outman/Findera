//
//  FinderScriptQuery.swift
//  Findera
//

import AppKit

/// Reads the Finder context with AppleScript.
/// The menu bar menu needs this, because it has no extension to ask.
struct FinderScriptQuery {
    private static let source = """
        tell application "Finder"
            set out to {}
            if (count of Finder windows) is 0 then
                set end of out to POSIX path of (path to desktop)
            else
                set end of out to POSIX path of ((target of front Finder window) as alias)
            end if
            repeat with itm in (get selection)
                set end of out to POSIX path of (itm as alias)
            end repeat
            return out
        end tell
        """

    func context() throws -> FinderContext {
        guard let script = NSAppleScript(source: Self.source) else {
            throw ActionError.finderQuery("")
        }
        var errorInfo: NSDictionary?
        let result = script.executeAndReturnError(&errorInfo)
        if let errorInfo = errorInfo {
            // -1743 is "the user denied the Apple Event".
            if errorInfo[NSAppleScript.errorNumber] as? Int == -1743 {
                throw ActionError.automationDenied
            }
            throw ActionError.finderQuery(errorInfo[NSAppleScript.errorMessage] as? String ?? "")
        }
        let paths = (1...max(result.numberOfItems, 0)).compactMap { result.atIndex($0)?.stringValue }
        return FinderQueryParser.context(from: paths)
    }
}

/// Turns the query's answer into a context.
nonisolated enum FinderQueryParser {
    /// `paths[0]` is the current directory; the rest are the selected items.
    /// A POSIX path that ends with a slash is a folder.
    static func context(from paths: [String]) -> FinderContext {
        func url(_ path: String) -> URL {
            URL(fileURLWithPath: path, isDirectory: path.hasSuffix("/"))
        }
        return FinderContext(targeted: paths.first.map(url), items: paths.dropFirst().map(url))
    }
}
