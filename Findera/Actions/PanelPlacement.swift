//
//  PanelPlacement.swift
//  Findera
//

import AppKit
import CoreGraphics

/// Computes the screen origin for transient panels (new-file prompt and toast),
/// centered over the active Finder window or falling back to the center of the screen.
enum PanelPlacement {
    nonisolated struct ScreenInfo: Equatable, Sendable {
        let frame: NSRect
        let visibleFrame: NSRect
    }

    nonisolated private static let minimumFinderWindowSize = NSSize(width: 200, height: 120)
    nonisolated private static let screenMargin: CGFloat = 12
    nonisolated private static let fallbackScreen = ScreenInfo(
        frame: NSRect(x: 0, y: 0, width: 1440, height: 900),
        visibleFrame: NSRect(x: 0, y: 0, width: 1440, height: 900)
    )

    /// Returns the origin for a panel of `panelSize`, centered over the active Finder window
    /// or over the center of the pointer's screen if no Finder window is visible.
    static func origin(for panelSize: NSSize, avoiding obstacle: NSRect? = nil) -> NSPoint {
        let screens = NSScreen.screens.map { ScreenInfo(frame: $0.frame, visibleFrame: $0.visibleFrame) }
        let mainScreen = NSScreen.main.map { ScreenInfo(frame: $0.frame, visibleFrame: $0.visibleFrame) }
        let primaryHeight = screens.first { $0.frame.origin == .zero }?.frame.height
            ?? screens.first?.frame.height
            ?? CGDisplayBounds(CGMainDisplayID()).height
        let finderWindows = visibleFinderWindows(primaryScreenHeight: primaryHeight)
        return origin(
            for: panelSize,
            finderWindows: finderWindows,
            screens: screens,
            mainScreen: mainScreen,
            mouseLocation: NSEvent.mouseLocation,
            avoiding: obstacle
        )
    }

    /// Converts a Quartz window rectangle (top-left origin on the primary display)
    /// into AppKit global screen coordinates (bottom-left origin on the primary display).
    nonisolated static func appKitRect(fromQuartz rect: CGRect, primaryScreenHeight: CGFloat) -> NSRect {
        NSRect(
            x: rect.origin.x,
            y: primaryScreenHeight - rect.origin.y - rect.height,
            width: rect.width,
            height: rect.height
        )
    }

    /// Pure placement calculation for testing and reuse.
    /// `finderWindows` must be ordered front-to-back in AppKit screen coordinates.
    nonisolated static func origin(
        for panelSize: NSSize,
        finderWindows: [NSRect],
        screens: [ScreenInfo],
        mainScreen: ScreenInfo?,
        mouseLocation: NSPoint,
        avoiding obstacle: NSRect? = nil
    ) -> NSPoint {
        let pointerScreen = screens.first { $0.frame.contains(mouseLocation) }
            ?? mainScreen
            ?? screens.first
            ?? fallbackScreen

        let targetWindow = selectFinderWindow(
            from: finderWindows,
            mouseLocation: mouseLocation,
            pointerScreen: pointerScreen
        )

        let anchorRect: NSRect
        let clampScreen: ScreenInfo
        if let targetWindow {
            anchorRect = targetWindow
            clampScreen = screenContaining(targetWindow, in: screens) ?? pointerScreen
        } else {
            anchorRect = pointerScreen.visibleFrame
            clampScreen = pointerScreen
        }

        let centered = NSPoint(
            x: anchorRect.midX - panelSize.width / 2,
            y: anchorRect.midY - panelSize.height / 2
        )
        let visible = clampScreen.visibleFrame
        var origin = clamp(centered, size: panelSize, to: visible)
        // A terminal launch may fail after the new-file prompt is already open.
        if let obstacle, obstacle.intersects(NSRect(origin: origin, size: panelSize)) {
            let below = obstacle.minY - screenMargin - panelSize.height
            origin.y = below >= visible.minY + screenMargin ? below : obstacle.maxY + screenMargin
            return clamp(origin, size: panelSize, to: visible)
        }
        return origin
    }

    /// Picks the best Finder window from a front-to-back list:
    /// 1. Frontmost window containing the pointer.
    /// 2. Frontmost window on the pointer's screen.
    /// 3. Frontmost Finder window on any screen.
    nonisolated private static func selectFinderWindow(
        from windows: [NSRect],
        mouseLocation: NSPoint,
        pointerScreen: ScreenInfo
    ) -> NSRect? {
        if let underPointer = windows.first(where: { $0.contains(mouseLocation) }) {
            return underPointer
        }
        if let onPointerScreen = windows.first(where: { $0.intersects(pointerScreen.frame) }) {
            return onPointerScreen
        }
        return windows.first
    }

    nonisolated private static func screenContaining(_ rect: NSRect, in screens: [ScreenInfo]) -> ScreenInfo? {
        let center = NSPoint(x: rect.midX, y: rect.midY)
        if let containingCenter = screens.first(where: { $0.frame.contains(center) }) {
            return containingCenter
        }
        return screens
            .map { screen -> (ScreenInfo, CGFloat) in
                let overlap = rect.intersection(screen.frame)
                let area = overlap.isNull ? 0 : overlap.width * overlap.height
                return (screen, area)
            }
            .filter { $0.1 > 0 }
            .max { $0.1 < $1.1 }?
            .0
    }

    nonisolated private static func clamp(_ origin: NSPoint, size: NSSize, to visible: NSRect) -> NSPoint {
        let minX = visible.minX + screenMargin
        let maxX = visible.maxX - size.width - screenMargin
        let x: CGFloat
        if maxX < minX {
            x = visible.midX - size.width / 2
        } else {
            x = min(max(origin.x, minX), maxX)
        }

        let minY = visible.minY + screenMargin
        let maxY = visible.maxY - size.height - screenMargin
        let y: CGFloat
        if maxY < minY {
            y = visible.midY - size.height / 2
        } else {
            y = min(max(origin.y, minY), maxY)
        }

        return NSPoint(x: x.rounded(), y: y.rounded())
    }

    /// On-screen standard Finder windows, ordered front-to-back in AppKit screen coordinates.
    private static func visibleFinderWindows(primaryScreenHeight: CGFloat) -> [NSRect] {
        let finderPIDs = Set(
            NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.finder")
                .map(\.processIdentifier)
        )
        guard !finderPIDs.isEmpty else { return [] }
        guard let list = CGWindowListCopyWindowInfo(
            [.optionOnScreenOnly, .excludeDesktopElements],
            kCGNullWindowID
        ) as? [[String: Any]] else {
            return []
        }

        return list.compactMap { info -> NSRect? in
            guard let pid = info[kCGWindowOwnerPID as String] as? pid_t,
                  finderPIDs.contains(pid),
                  (info[kCGWindowLayer as String] as? Int) == 0,
                  (info[kCGWindowAlpha as String] as? Double ?? 1) > 0,
                  let boundsDict = info[kCGWindowBounds as String] as? NSDictionary,
                  let quartzRect = CGRect(dictionaryRepresentation: boundsDict),
                  quartzRect.width >= minimumFinderWindowSize.width,
                  quartzRect.height >= minimumFinderWindowSize.height
            else {
                return nil
            }
            return appKitRect(fromQuartz: quartzRect, primaryScreenHeight: primaryScreenHeight)
        }
    }
}
