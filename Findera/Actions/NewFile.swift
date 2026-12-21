//
//  NewFile.swift
//  Findera
//

import Foundation

/// Names and validates new files.
nonisolated enum NewFileName {
    static let `default` = "Undefined.txt"

    enum ValidationError: LocalizedError, Equatable {
        case empty
        case colon
        case slash
        case exists

        var errorDescription: String? {
            switch self {
            case .empty: L10n.text("error.name.empty", "The name can't be empty.")
            case .colon: L10n.text("error.name.colon", "The name can't contain a colon.")
            case .slash: L10n.text("error.name.slash", "The name can't contain a slash.")
            case .exists: L10n.text("error.name.exists", "An item with this name already exists.")
            }
        }
    }

    /// `Undefined.txt`, then `Undefined 2.txt`, `Undefined 3.txt`, and so on.
    static func uniqueName(in directory: URL) -> String {
        let base = (`default` as NSString).deletingPathExtension
        let suffix = (`default` as NSString).pathExtension
        var name = `default`
        var number = 2
        while FileManager.default.fileExists(atPath: directory.appendingPathComponent(name).path) {
            name = "\(base) \(number).\(suffix)"
            number += 1
        }
        return name
    }

    /// Returns the trimmed name if it is valid and doesn't already exist in `directory`.
    static func validate(_ proposed: String, in directory: URL) throws -> String {
        let name = proposed.trimmingCharacters(in: .whitespacesAndNewlines)
        if name.isEmpty {
            throw ValidationError.empty
        }
        if name.contains(":") {
            throw ValidationError.colon
        }
        if name.contains("/") {
            throw ValidationError.slash
        }
        if FileManager.default.fileExists(atPath: directory.appendingPathComponent(name).path) {
            throw ValidationError.exists
        }
        return name
    }
}

/// Creates new files.
nonisolated enum NewFileService {
    /// Validates the name, then creates an empty file without overwriting an existing one.
    static func createFile(named proposed: String, in directory: URL) throws -> URL {
        let name = try NewFileName.validate(proposed, in: directory)
        let url = directory.appendingPathComponent(name)
        try Data().write(to: url, options: [.withoutOverwriting])
        return url
    }
}
