//
//  Support.swift
//  FinderaTests
//

import Foundation

/// A temporary folder for one test, removed with `remove()`.
nonisolated struct TempFolder {
    let root: URL

    init() throws {
        root = FileManager.default.temporaryDirectory
            .appending(path: "FinderaTests-\(UUID().uuidString)", directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    }

    func folder(_ name: String) -> URL {
        let url = root.appending(path: name, directoryHint: .isDirectory)
        try? FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
        return url
    }

    /// `path` may contain slashes, as in `"Notes/a.txt"`.
    func file(_ path: String) throws -> URL {
        let url = root.appending(path: path, directoryHint: .notDirectory)
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data().write(to: url)
        return url
    }

    func remove() {
        try? FileManager.default.removeItem(at: root)
    }
}

/// A defaults object for one test. It keeps its values in memory, because a real suite leaves a
/// file in ~/Library/Preferences on every run: emptying the domain keeps the file, and the system
/// writes it back after a manual delete.
nonisolated func makeDefaults() -> UserDefaults {
    MemoryDefaults()
}

nonisolated final class MemoryDefaults: UserDefaults, @unchecked Sendable {
    private var values: [String: Any] = [:]

    init() {
        super.init(suiteName: nil)!
    }

    override func object(forKey defaultName: String) -> Any? { values[defaultName] }
    override func set(_ value: Any?, forKey defaultName: String) { values[defaultName] = value }
    override func removeObject(forKey defaultName: String) { values[defaultName] = nil }

    // The typed accessors don't go through object(forKey:), so each one needs its own override.
    override func string(forKey defaultName: String) -> String? { values[defaultName] as? String }
    override func stringArray(forKey defaultName: String) -> [String]? { values[defaultName] as? [String] }
    override func array(forKey defaultName: String) -> [Any]? { values[defaultName] as? [Any] }
    override func dictionary(forKey defaultName: String) -> [String: Any]? { values[defaultName] as? [String: Any] }
    override func data(forKey defaultName: String) -> Data? { values[defaultName] as? Data }
    override func bool(forKey defaultName: String) -> Bool { (values[defaultName] as? NSNumber)?.boolValue ?? false }
    override func integer(forKey defaultName: String) -> Int { (values[defaultName] as? NSNumber)?.intValue ?? 0 }
    override func double(forKey defaultName: String) -> Double { (values[defaultName] as? NSNumber)?.doubleValue ?? 0 }
    override func float(forKey defaultName: String) -> Float { (values[defaultName] as? NSNumber)?.floatValue ?? 0 }

    override func set(_ value: Bool, forKey defaultName: String) { values[defaultName] = value }
    override func set(_ value: Int, forKey defaultName: String) { values[defaultName] = value }
    override func set(_ value: Double, forKey defaultName: String) { values[defaultName] = value }
    override func set(_ value: Float, forKey defaultName: String) { values[defaultName] = value }
    override func set(_ url: URL?, forKey defaultName: String) { values[defaultName] = url }

    override func dictionaryRepresentation() -> [String: Any] { values }
}
