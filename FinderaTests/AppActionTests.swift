//
//  AppActionTests.swift
//  FinderaTests
//

import Testing
@testable import Findera

struct AppActionTests {
    @Test func displayOrderListsEveryFunction() {
        #expect(AppAction.displayOrder == [.newFile, .copyPath, .openTerminal])
        #expect(Set(AppAction.displayOrder) == Set(AppAction.allCases))
    }

    @Test func newFileTitleHasNoEllipsis() {
        #expect(!AppAction.newFile.title.hasSuffix("…"))
        #expect(!AppAction.newFile.title.hasSuffix("..."))
    }
}
