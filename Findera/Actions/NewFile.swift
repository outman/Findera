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

    /// Returns the trimmed name. The current name is always accepted.
    static func validate(_ proposed: String, current: String, in directory: URL) throws -> String {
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
        if name != current, FileManager.default.fileExists(atPath: directory.appendingPathComponent(name).path) {
            throw ValidationError.exists
        }
        return name
    }
}

/// Creates and renames the file.
nonisolated enum NewFileService {
    /// Creates an empty file with a unique default name.
    static func createFile(in directory: URL) throws -> URL {
        let url = directory.appendingPathComponent(NewFileName.uniqueName(in: directory))
        try Data().write(to: url, options: [.withoutOverwriting])
        return url
    }

    /// Validates the name, then renames. Returns the renamed file.
    static func rename(_ file: URL, to proposed: String) throws -> URL {
        let name = try NewFileName.validate(proposed, current: file.lastPathComponent, in: file.deletingLastPathComponent())
        let destination = file.deletingLastPathComponent().appendingPathComponent(name)
        if FileManager.default.fileExists(atPath: destination.path) {
            throw NewFileName.ValidationError.exists
        }
        try FileManager.default.moveItem(at: file, to: destination)
        return destination
    }
}
