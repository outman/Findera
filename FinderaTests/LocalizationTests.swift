//
//  LocalizationTests.swift
//  FinderaTests
//

import Foundation
import Testing
@testable import Findera

struct LocalizationTests {
    @Test(arguments: ["en", "zh-Hans", "zh-Hant", "ja", "ko", "de", "fr", "es", "pt-BR", "it", "ru"])
    func localizedResourcesAreComplete(language: String) throws {
        let app = Bundle.main
        let plugins = try #require(app.builtInPlugInsURL)
        let finder = try #require(Bundle(url: plugins.appendingPathComponent("FinderaExtension.appex")))
        let source = try strings(in: app, language: "en")
        let localized = try strings(in: app, language: language)
        let extensionStrings = try strings(in: finder, language: language)

        #expect(!source.isEmpty)
        #expect(localized.keys == source.keys)
        #expect(extensionStrings == localized)
        for (key, original) in source {
            let value = try #require(localized[key])
            #expect(!value.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, "Empty: \(key)")
            let expected = try #require(formatArguments(original), "Invalid English format: \(key)")
            #expect(formatArguments(value) == expected, "Format: \(language), \(key)")
        }

        let info = try strings(in: app, language: language, table: "InfoPlist")
        let prompt = try #require(info["NSAppleEventsUsageDescription"])
        #expect(!prompt.isEmpty)
    }

    // Read each compiled file directly so Bundle fallback cannot mask a missing translation.
    private func strings(in bundle: Bundle, language: String, table: String = "Localizable") throws -> [String: String] {
        let resources = try #require(bundle.resourceURL)
        let file = resources.appendingPathComponent("\(language).lproj/\(table).strings")
        return try PropertyListDecoder().decode([String: String].self, from: Data(contentsOf: file))
    }
}

/// Index each argument by its one-based position. A localized format can reorder
/// arguments or refer to one more than once, but it must keep each conversion type.
private func formatArguments(_ format: String) -> [Int: String]? {
    let directive = #/
        %
        (?:(?<position>[1-9][0-9]*)\$)?
        [-+\x20\#0]*
        (?:(?<width>\*(?:[1-9][0-9]*\$)?)|[0-9]+)?
        (?:\.(?:(?<precision>\*(?:[1-9][0-9]*\$)?)|[0-9]*))?
        (?<conversion>(?:hh|ll|[hljztq])?[diouxX]|[lL]?[aAeEfFgG]|l?[cs]|[@CSUDOp])
        /#
    var arguments: [Int: String] = [:]
    var positional: Bool?
    var remaining = format[...]

    func record(_ conversion: String, at position: Substring?) -> Bool {
        let explicit = position != nil
        if let positional, positional != explicit { return false }
        positional = explicit
        let index: Int
        if let position {
            guard let number = Int(position) else { return false }
            index = number
        } else {
            index = arguments.count + 1
        }
        if let previous = arguments[index] { return previous == conversion }
        arguments[index] = conversion
        return true
    }

    while let start = remaining.firstIndex(of: "%") {
        remaining = remaining[start...]
        if remaining.hasPrefix("%%") {
            remaining = remaining.dropFirst(2)
            continue
        }
        guard let match = remaining.prefixMatch(of: directive) else { return nil }
        // Dynamic width and precision consume int arguments before the value.
        for star in [match.width, match.precision].compactMap({ $0 }) {
            let position = star == "*" ? nil : star.dropFirst().dropLast()
            guard record("d", at: position) else { return nil }
        }
        guard record(String(match.conversion), at: match.position) else { return nil }
        remaining = remaining[match.range.upperBound...]
    }
    // Explicit positions must cover 1...N without gaps.
    guard (arguments.keys.max() ?? 0) == arguments.count else { return nil }
    return arguments
}

struct FormatArgumentTests {
    @Test func escapedPercentsAreNotArguments() {
        #expect(formatArguments("100%%") == [:])
        #expect(formatArguments("%%@") == [:])
        #expect(formatArguments("%%%@") == [1: "@"])
        #expect(formatArguments("Error: %@") != formatArguments("Error: %%@"))
    }

    @Test func positionalArgumentsCanBeReorderedAndReused() {
        #expect(formatArguments("%@") == formatArguments("%1$@"))
        #expect(formatArguments("%@ %lld") == formatArguments("%2$lld %1$@"))
        #expect(formatArguments("%2$@ %1$d %2$@") == [1: "d", 2: "@"])
    }

    @Test func formattingOptionsAndDynamicArguments() {
        #expect(formatArguments("%+08.2f %% %#llx") == [1: "f", 2: "llx"])
        #expect(formatArguments("%*.*f") == [1: "d", 2: "d", 3: "f"])
        #expect(formatArguments("%3$*1$.*2$f") == formatArguments("%*.*f"))
        #expect(formatArguments("%.*f") != formatArguments("%.2f"))
    }

    @Test func addedMissingOrChangedArgumentsAreRejected() {
        #expect(formatArguments("%@") != formatArguments("%@ %.2f"))
        #expect(formatArguments("%@ %@") != formatArguments("%1$@ %1$@"))
        #expect(formatArguments("%@ %d") != formatArguments("%d %@"))
        #expect(formatArguments("%d") != formatArguments("%lld"))
        #expect(formatArguments("%@") != formatArguments("%s"))
    }

    @Test(arguments: [
        "%", "%@ %", "%Q", "%1$", "%0$@", "%2$@", "%1$@ %3$d",
        "%1$@ %d", "%@ %2$d", "%1$@ %1$d", "%2$*f", "%*1$f",
        "%999999999999999999999999999999999$@",
    ])
    func invalidDirectivesOrPositionsFail(_ format: String) {
        #expect(formatArguments(format) == nil)
    }
}
