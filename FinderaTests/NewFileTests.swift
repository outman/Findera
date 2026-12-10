//
//  NewFileTests.swift
//  FinderaTests
//

import Foundation
import Testing
@testable import Findera

struct NewFileNameTests {
    @Test func theFirstNameIsTheDefault() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        #expect(NewFileName.uniqueName(in: temp.root) == "Undefined.txt")
    }

    @Test func namesIncreaseUntilOneIsFree() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        try Data().write(to: temp.root.appendingPathComponent("Undefined.txt"))
        try Data().write(to: temp.root.appendingPathComponent("Undefined 2.txt"))
        #expect(NewFileName.uniqueName(in: temp.root) == "Undefined 3.txt")
    }

    @Test func whitespaceAroundTheNameIsTrimmed() throws {
        #expect(try NewFileName.validate("  Notes.md \n", current: "Undefined.txt", in: URL(fileURLWithPath: "/tmp")) == "Notes.md")
    }

    @Test func emptyNamesAreRejected() {
        #expect(throws: NewFileName.ValidationError.empty) {
            try NewFileName.validate("   ", current: "Undefined.txt", in: URL(fileURLWithPath: "/tmp"))
        }
    }

    @Test func colonsAndSlashesAreRejected() {
        #expect(throws: NewFileName.ValidationError.colon) {
            try NewFileName.validate("a:b.txt", current: "Undefined.txt", in: URL(fileURLWithPath: "/tmp"))
        }
        #expect(throws: NewFileName.ValidationError.slash) {
            try NewFileName.validate("a/b.txt", current: "Undefined.txt", in: URL(fileURLWithPath: "/tmp"))
        }
    }

    @Test func anExistingNameIsRejected() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        _ = try temp.file("Taken.txt")
        #expect(throws: NewFileName.ValidationError.exists) {
            try NewFileName.validate("Taken.txt", current: "Undefined.txt", in: temp.root)
        }
    }

    @Test func theUnchangedNameIsAlwaysAccepted() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        let file = try temp.file("Undefined.txt")
        #expect(try NewFileName.validate("Undefined.txt", current: "Undefined.txt", in: temp.root) == "Undefined.txt")
        _ = file
    }
}

struct NewFileServiceTests {
    @Test func createsAnEmptyFileWithTheDefaultName() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        let file = try NewFileService.createFile(in: temp.root)
        #expect(file.lastPathComponent == "Undefined.txt")
        #expect(try Data(contentsOf: file).isEmpty)
    }

    @Test func neverOverwritesAnExistingFile() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        let existing = try temp.file("Undefined.txt")
        try Data("keep".utf8).write(to: existing)
        let created = try NewFileService.createFile(in: temp.root)
        #expect(created.lastPathComponent == "Undefined 2.txt")
        #expect(try Data(contentsOf: existing) == Data("keep".utf8))
    }

    @Test func renameMovesTheFile() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        let file = try NewFileService.createFile(in: temp.root)
        let renamed = try NewFileService.rename(file, to: "Notes.md")
        #expect(renamed.lastPathComponent == "Notes.md")
        #expect(!FileManager.default.fileExists(atPath: file.path))
        #expect(FileManager.default.fileExists(atPath: renamed.path))
    }

    @Test func renameRefusesAnExistingName() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        _ = try temp.file("Taken.md")
        let file = try NewFileService.createFile(in: temp.root)
        #expect(throws: NewFileName.ValidationError.exists) {
            try NewFileService.rename(file, to: "Taken.md")
        }
        #expect(FileManager.default.fileExists(atPath: file.path))
    }
}
