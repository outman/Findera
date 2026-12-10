//
//  TargetResolverTests.swift
//  FinderaTests
//

import Foundation
import Testing
@testable import Findera

struct TargetResolverTests {
    @Test func selectedFolderIsTheDirectory() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        let folder = temp.folder("Notes")
        #expect(TargetResolver.directory(for: FinderContext(targeted: temp.root, items: [folder])) == folder)
    }

    @Test func selectedFileUsesItsFolder() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        let file = try temp.file("Notes/a.txt")
        #expect(
            TargetResolver.directory(for: FinderContext(targeted: temp.root, items: [file]))
                == temp.folder("Notes")
        )
    }

    @Test func onlyTheFirstSelectedItemCounts() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        let first = temp.folder("First")
        #expect(
            TargetResolver.directory(for: FinderContext(targeted: temp.root, items: [first, temp.folder("Second")]))
                == first
        )
    }

    @Test func noSelectionUsesTheCurrentDirectory() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        #expect(TargetResolver.directory(for: FinderContext(targeted: temp.root)) == temp.root)
    }

    @Test func nothingToWorkWithYieldsNoDirectory() {
        #expect(TargetResolver.directory(for: FinderContext()) == nil)
    }

    @Test func copyPathTakesEverySelectedItem() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        let file = try temp.file("a.txt")
        let folder = temp.folder("Notes")
        #expect(TargetResolver.paths(for: FinderContext(targeted: temp.root, items: [file, folder])) == [file, folder])
    }

    @Test func copyPathFallsBackToTheCurrentDirectory() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        #expect(TargetResolver.paths(for: FinderContext(targeted: temp.root)) == [temp.root])
    }

    @Test func copyPathWithNothingYieldsNoPaths() {
        #expect(TargetResolver.paths(for: FinderContext()).isEmpty)
    }

    @Test func aMissingItemIsAFolderWhenItsPathEndsWithASlash() {
        #expect(TargetResolver.isDirectory(URL(fileURLWithPath: "/no/such/folder/", isDirectory: true)))
        #expect(!TargetResolver.isDirectory(URL(fileURLWithPath: "/no/such/file.txt")))
    }
}
