//
//  PanelPlacementTests.swift
//  FinderaTests
//

import CoreGraphics
import Foundation
import Testing
@testable import Findera

struct PanelPlacementTests {
    private let primary = PanelPlacement.ScreenInfo(
        frame: NSRect(x: 0, y: 0, width: 2560, height: 1440),
        visibleFrame: NSRect(x: 0, y: 40, width: 2560, height: 1370)
    )

    @Test func lateErrorAvoidsNewFilePanelEvenNearScreenEdge() {
        let size = NSSize(width: 480, height: 72)
        for y: CGFloat in [52, 620, 1262] {
            let prompt = NSRect(x: 1100, y: y, width: 280, height: 136)
            let origin = PanelPlacement.origin(
                for: size, finderWindows: [prompt], screens: [primary], mainScreen: primary,
                mouseLocation: NSPoint(x: prompt.midX, y: prompt.midY), avoiding: prompt
            )
            let toast = NSRect(origin: origin, size: size)
            #expect(!toast.intersects(prompt))
            #expect(primary.visibleFrame.contains(toast))
        }
    }

    @Test func quartzRectConvertsToAppKitOnPrimaryAndSecondaryScreens() {
        let onPrimary = PanelPlacement.appKitRect(
            fromQuartz: CGRect(x: 410, y: 378, width: 1302, height: 696),
            primaryScreenHeight: 1440
        )
        #expect(onPrimary == NSRect(x: 410, y: 366, width: 1302, height: 696))

        let onRightDisplay = PanelPlacement.appKitRect(
            fromQuartz: CGRect(x: 2560, y: 360, width: 1920, height: 1080),
            primaryScreenHeight: 1440
        )
        #expect(onRightDisplay == NSRect(x: 2560, y: 0, width: 1920, height: 1080))

        let onDisplayAbove = PanelPlacement.appKitRect(
            fromQuartz: CGRect(x: 100, y: -600, width: 800, height: 500),
            primaryScreenHeight: 1440
        )
        #expect(onDisplayAbove == NSRect(x: 100, y: 1540, width: 800, height: 500))
    }

    @Test func centersInsideASmallFinderWindowNearTheBottom() {
        let smallBottomWindow = NSRect(x: 100, y: 80, width: 400, height: 300)
        let panelSize = NSSize(width: 280, height: 136)

        let origin = PanelPlacement.origin(
            for: panelSize,
            finderWindows: [smallBottomWindow],
            screens: [primary],
            mainScreen: primary,
            mouseLocation: NSPoint(x: 250, y: 200)
        )

        #expect(origin == NSPoint(x: 160, y: 162))
    }

    @Test func fallsBackToScreenCenterWhenNoFinderWindowIsVisible() {
        let panelSize = NSSize(width: 200, height: 44)

        let origin = PanelPlacement.origin(
            for: panelSize,
            finderWindows: [],
            screens: [primary],
            mainScreen: primary,
            mouseLocation: NSPoint(x: 1200, y: 700)
        )

        // visibleFrame center is (1280, 725) -> origin (1180, 703)
        #expect(origin == NSPoint(x: 1180, y: 703))
    }

    @Test func prefersTheFinderWindowContainingThePointer() {
        let frontWindow = NSRect(x: 100, y: 800, width: 500, height: 400)
        let backWindow = NSRect(x: 900, y: 100, width: 500, height: 400)
        let panelSize = NSSize(width: 200, height: 100)

        let origin = PanelPlacement.origin(
            for: panelSize,
            finderWindows: [frontWindow, backWindow],
            screens: [primary],
            mainScreen: primary,
            mouseLocation: NSPoint(x: 1100, y: 250)
        )

        // Centered in backWindow: mid (1150, 300) -> origin (1050, 250)
        #expect(origin == NSPoint(x: 1050, y: 250))
    }

    @Test func usesFrontmostWindowOnPointerScreenWhenPointerIsOutsideWindow() {
        let secondary = PanelPlacement.ScreenInfo(
            frame: NSRect(x: 2560, y: 0, width: 1920, height: 1080),
            visibleFrame: NSRect(x: 2560, y: 0, width: 1920, height: 1050)
        )
        let windowOnPrimary = NSRect(x: 200, y: 200, width: 600, height: 400)
        let windowOnSecondary = NSRect(x: 2800, y: 200, width: 600, height: 400)
        let panelSize = NSSize(width: 200, height: 44)

        // Pointer is on secondary screen (e.g. context menu extended outside windowOnSecondary).
        let origin = PanelPlacement.origin(
            for: panelSize,
            finderWindows: [windowOnPrimary, windowOnSecondary],
            screens: [primary, secondary],
            mainScreen: primary,
            mouseLocation: NSPoint(x: 3500, y: 150)
        )

        // Centered in windowOnSecondary: mid (3100, 400) -> origin (3000, 378)
        #expect(origin == NSPoint(x: 3000, y: 378))
    }

    @Test func clampsOriginInsideVisibleFrameWhenWindowIsPartiallyOffScreen() {
        let offBottomLeft = NSRect(x: -100, y: -100, width: 300, height: 220)
        let panelSize = NSSize(width: 280, height: 136)

        let origin = PanelPlacement.origin(
            for: panelSize,
            finderWindows: [offBottomLeft],
            screens: [primary],
            mainScreen: primary,
            mouseLocation: NSPoint(x: 50, y: 60)
        )

        // Clamped to primary.visibleFrame with 12pt margin: minX = 12, minY = 52
        #expect(origin == NSPoint(x: 12, y: 52))
    }
}
