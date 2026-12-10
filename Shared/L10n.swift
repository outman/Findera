//
//  L10n.swift
//  Findera
//

import Foundation

/// Looks up a string in the shared catalog and falls back to English.
nonisolated enum L10n {
    static func text(_ key: String, _ fallback: String) -> String {
        Bundle.main.localizedString(forKey: key, value: fallback, table: nil)
    }

    static func format(_ key: String, _ fallback: String, _ arguments: CVarArg...) -> String {
        String(format: text(key, fallback), locale: Locale.current, arguments: arguments)
    }
}
