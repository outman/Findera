//
//  FinderQueryParserTests.swift
//  FinderaTests
//

import Foundation
import Testing
@testable import Findera

struct FinderQueryParserTests {
    @Test func theFirstPathIsTheCurrentDirectoryAndTheRestAreSelected() {
        let context = FinderQueryParser.context(from: ["/Users/me/Notes/", "/Users/me/Notes/a.txt", "/Users/me/Notes/Sub/"])
        #expect(context.targeted == URL(fileURLWithPath: "/Users/me/Notes/", isDirectory: true))
        #expect(context.items == [
            URL(fileURLWithPath: "/Users/me/Notes/a.txt"),
            URL(fileURLWithPath: "/Users/me/Notes/Sub/", isDirectory: true),
        ])
    }

    @Test func anEmptyAnswerMeansThereIsNothingToWorkWith() {
        #expect(FinderQueryParser.context(from: []) == FinderContext())
    }

    @Test func theAnswerResolvesToTheSameTargetsTheResolverUses() {
        let context = FinderQueryParser.context(from: ["/Users/me/Desktop/"])
        #expect(TargetResolver.directory(for: context) == URL(fileURLWithPath: "/Users/me/Desktop/", isDirectory: true))
        #expect(TargetResolver.paths(for: context) == [URL(fileURLWithPath: "/Users/me/Desktop/", isDirectory: true)])
    }
}
