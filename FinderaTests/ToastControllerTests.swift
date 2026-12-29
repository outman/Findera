//
//  ToastControllerTests.swift
//  FinderaTests
//

import AppKit
import Testing
@testable import Findera

@MainActor
struct ToastControllerTests {
    @Test func detailsOnlyAppearForOverflow() {
        let toast = ToastController()
        let threeLines = "Can't create the file\nsecond\nthird"
        let normalSize = toast.prepare(threeLines)
        #expect(toast.makeDetailsAlert() == nil)

        let fourLines = threeLines + "\npermission denied"
        let expandedSize = toast.prepare(fourLines)
        #expect(toast.makeDetailsAlert() != nil)
        #expect(expandedSize.height == normalSize.height)
        #expect(expandedSize.width > normalSize.width)

        _ = toast.prepare("无法拷贝路径。")
        #expect(toast.makeDetailsAlert() == nil)
    }

    @Test func longErrorIsScrollableAndCanBeCopiedInFull() throws {
        let toast = ToastController()
        let longPath = String(repeating: "超长文件夹/", count: 200)
        let error = ActionError.createFile(longPath + "permission denied").localizedDescription
        _ = toast.prepare(error)
        let alert = try #require(toast.makeDetailsAlert())
        alert.layout()
        let scroll = try #require(alert.accessoryView as? NSScrollView)
        let text = try #require(scroll.documentView as? NSTextView)
        text.layoutManager?.ensureLayout(for: try #require(text.textContainer))
        #expect(scroll.hasVerticalScroller)
        #expect(scroll.borderType == .bezelBorder)
        #expect(text.frame.height > scroll.contentSize.height)
        #expect(text.isSelectable && !text.isEditable)
        #expect(text.textContainerInset == NSSize(width: 4, height: 6))
        #expect(text.string == error)
    }

    @Test func panelStaysVisibleWhenAppHidesToResignFocus() {
        let toast = ToastController()
        #expect(!toast.canHide)
    }

    @Test func cancellingToastDoesNotRunItsFocusCallback() async throws {
        let toast = ToastController()
        var dismissed = false
        toast.show("Test", duration: .zero) { dismissed = true }
        toast.dismiss()
        try await Task.sleep(for: .milliseconds(30))
        #expect(!dismissed)
    }
}
