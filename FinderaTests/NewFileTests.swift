//
//  NewFileTests.swift
//  FinderaTests
//

import Foundation
import Testing
@testable import Findera

struct NewFileNameTests {
    @Test func theFirstNameIsTheDefaultWithoutCreatingAFile() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        #expect(NewFileName.uniqueName(in: temp.root) == "Undefined.txt")
        #expect(try FileManager.default.contentsOfDirectory(atPath: temp.root.path).isEmpty)
    }

    @Test func namesIncreaseUntilOneIsFree() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        try Data().write(to: temp.root.appendingPathComponent("Undefined.txt"))
        try Data().write(to: temp.root.appendingPathComponent("Undefined 2.txt"))
        #expect(NewFileName.uniqueName(in: temp.root) == "Undefined 3.txt")
    }

    @Test func whitespaceAroundTheNameIsTrimmed() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        #expect(try NewFileName.validate("  Notes.md \n", in: temp.root) == "Notes.md")
    }

    @Test func emptyNamesAreRejected() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        #expect(throws: NewFileName.ValidationError.empty) {
            try NewFileName.validate("   ", in: temp.root)
        }
    }

    @Test func colonsAndSlashesAreRejected() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        #expect(throws: NewFileName.ValidationError.colon) {
            try NewFileName.validate("a:b.txt", in: temp.root)
        }
        #expect(throws: NewFileName.ValidationError.slash) {
            try NewFileName.validate("a/b.txt", in: temp.root)
        }
    }

    @Test func anExistingNameIsRejected() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        _ = try temp.file("Taken.txt")
        _ = try temp.file("Undefined.txt")
        #expect(throws: NewFileName.ValidationError.exists) {
            try NewFileName.validate("Taken.txt", in: temp.root)
        }
        #expect(throws: NewFileName.ValidationError.exists) {
            try NewFileName.validate("Undefined.txt", in: temp.root)
        }
    }
}

struct NewFileServiceTests {
    @Test func createsAnEmptyFileWithTheSpecifiedName() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        let file = try NewFileService.createFile(named: "Notes.md", in: temp.root)
        #expect(file.lastPathComponent == "Notes.md")
        #expect(try Data(contentsOf: file).isEmpty)
        #expect(try FileManager.default.contentsOfDirectory(atPath: temp.root.path) == ["Notes.md"])
    }

    @Test func trimsWhitespaceWhenCreating() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        let file = try NewFileService.createFile(named: "  Notes.md \n", in: temp.root)
        #expect(file.lastPathComponent == "Notes.md")
        #expect(FileManager.default.fileExists(atPath: file.path))
    }

    @Test func neverOverwritesAnExistingFile() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        let existing = try temp.file("Taken.md")
        try Data("keep".utf8).write(to: existing)
        #expect(throws: NewFileName.ValidationError.exists) {
            try NewFileService.createFile(named: "Taken.md", in: temp.root)
        }
        #expect(try Data(contentsOf: existing) == Data("keep".utf8))
        #expect(try FileManager.default.contentsOfDirectory(atPath: temp.root.path) == ["Taken.md"])
    }

    @Test func invalidNameDoesNotCreateAFile() throws {
        let temp = try TempFolder()
        defer { temp.remove() }
        #expect(throws: NewFileName.ValidationError.empty) {
            try NewFileService.createFile(named: "   ", in: temp.root)
        }
        #expect(throws: NewFileName.ValidationError.colon) {
            try NewFileService.createFile(named: "a:b.txt", in: temp.root)
        }
        #expect(throws: NewFileName.ValidationError.slash) {
            try NewFileService.createFile(named: "a/b.txt", in: temp.root)
        }
        #expect(try FileManager.default.contentsOfDirectory(atPath: temp.root.path).isEmpty)
    }
}
