//
//  generate-glyph.swift
//  Findera
//
//  Draws the Findera glyph — a sculpted folder silhouette with a knocked-out
//  terminal prompt (>_) — as black-and-clear template images. Run from the
//  repository root:
//
//      swift Scripts/generate-glyph.swift \
//          Shared/Resources/SharedAssets.xcassets/ToolbarGlyph.imageset \
//          Findera/Assets.xcassets/StatusBarGlyph.imageset
//

import AppKit
import CoreGraphics

let arguments = CommandLine.arguments
guard arguments.count == 3 else {
    fatalError("usage: generate-glyph.swift <toolbar imageset> <status bar imageset>")
}

struct GlyphMetrics {
    /// Canvas size in points (square).
    let canvas: CGFloat
    /// Folder inset from left/right edges.
    let insetX: CGFloat
    /// Folder top (top of tab) and bottom.
    let topY: CGFloat
    let bottomY: CGFloat
    /// Step down from tab top to right back ridge.
    let tabDrop: CGFloat
    /// Horizontal tab width before the slope begins.
    let tabFlatWidth: CGFloat
    /// Horizontal width of the organic tab slope.
    let tabSlopeWidth: CGFloat
    /// Corner radii.
    let topCornerRadius: CGFloat
    let bottomCornerRadius: CGFloat
    /// Knocked-out >_ prompt stroke width.
    let promptLineWidth: CGFloat
}

func makeFolderPath(in m: GlyphMetrics) -> CGPath {
    let left = m.insetX
    let right = m.canvas - m.insetX
    let top = m.topY
    let ridge = m.topY + m.tabDrop
    let bottom = m.bottomY
    let rTop = m.topCornerRadius
    let rBot = m.bottomCornerRadius

    let tabEnd = left + m.tabFlatWidth
    let slopeEnd = tabEnd + m.tabSlopeWidth

    let path = CGMutablePath()
    // Start at top-left after corner radius
    path.move(to: CGPoint(x: left + rTop, y: top))
    // Tab top flat edge
    path.addLine(to: CGPoint(x: tabEnd, y: top))
    // Smooth S-curve shoulder down to the right back ridge
    path.addCurve(
        to: CGPoint(x: slopeEnd, y: ridge),
        control1: CGPoint(x: tabEnd + m.tabSlopeWidth * 0.48, y: top),
        control2: CGPoint(x: slopeEnd - m.tabSlopeWidth * 0.48, y: ridge)
    )
    // Right ridge to top-right corner
    path.addLine(to: CGPoint(x: right - rTop, y: ridge))
    path.addQuadCurve(
        to: CGPoint(x: right, y: ridge + rTop),
        control: CGPoint(x: right, y: ridge)
    )
    // Right edge down to bottom-right corner
    path.addLine(to: CGPoint(x: right, y: bottom - rBot))
    path.addQuadCurve(
        to: CGPoint(x: right - rBot, y: bottom),
        control: CGPoint(x: right, y: bottom)
    )
    // Bottom edge to bottom-left corner
    path.addLine(to: CGPoint(x: left + rBot, y: bottom))
    path.addQuadCurve(
        to: CGPoint(x: left, y: bottom - rBot),
        control: CGPoint(x: left, y: bottom)
    )
    // Left edge up to top-left corner
    path.addLine(to: CGPoint(x: left, y: top + rTop))
    path.addQuadCurve(
        to: CGPoint(x: left + rTop, y: top),
        control: CGPoint(x: left, y: top)
    )
    path.closeSubpath()
    return path
}

func render(metrics m: GlyphMetrics, scale: Int) -> Data {
    let pixels = Int(m.canvas * CGFloat(scale))
    guard let representation = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: pixels,
        pixelsHigh: pixels,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else {
        fatalError("can't create a bitmap")
    }

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: representation)
    let cg = NSGraphicsContext.current!.cgContext

    // Flip to top-down point coordinate system
    cg.scaleBy(x: CGFloat(scale), y: CGFloat(scale))
    cg.translateBy(x: 0, y: m.canvas)
    cg.scaleBy(x: 1, y: -1)
    cg.setShouldAntialias(true)
    cg.setAllowsAntialiasing(true)

    // Draw solid black folder silhouette
    cg.setFillColor(CGColor(gray: 0, alpha: 1))
    cg.addPath(makeFolderPath(in: m))
    cg.fillPath()

    // Knock out the >_ prompt cleanly to transparent alpha
    let bodyTop = m.topY + m.tabDrop
    let bodyBottom = m.bottomY
    let bodyHeight = bodyBottom - bodyTop
    let bodyWidth = m.canvas - m.insetX * 2
    let centerY = bodyTop + bodyHeight * 0.51

    let chevronLeft = m.insetX + bodyWidth * 0.23
    let chevronTip = m.insetX + bodyWidth * 0.43
    let chevronHalfH = bodyHeight * 0.22

    let barLeft = m.insetX + bodyWidth * 0.54
    let barRight = m.insetX + bodyWidth * 0.77
    let barY = centerY + chevronHalfH

    cg.setBlendMode(.clear)
    cg.setStrokeColor(CGColor(gray: 0, alpha: 1))
    cg.setLineWidth(m.promptLineWidth)
    cg.setLineCap(.round)
    cg.setLineJoin(.round)

    // Chevron >
    cg.beginPath()
    cg.move(to: CGPoint(x: chevronLeft, y: centerY - chevronHalfH))
    cg.addLine(to: CGPoint(x: chevronTip, y: centerY))
    cg.addLine(to: CGPoint(x: chevronLeft, y: centerY + chevronHalfH))
    cg.strokePath()

    // Cursor bar _
    cg.beginPath()
    cg.move(to: CGPoint(x: barLeft, y: barY))
    cg.addLine(to: CGPoint(x: barRight, y: barY))
    cg.strokePath()

    NSGraphicsContext.current!.flushGraphics()
    NSGraphicsContext.restoreGraphicsState()

    guard let data = representation.representation(using: .png, properties: [:]) else {
        fatalError("can't encode a PNG")
    }
    return data
}

func write(into directory: String, metrics: GlyphMetrics) throws {
    for scale in [1, 2] {
        let data = render(metrics: metrics, scale: scale)
        let name = scale == 1 ? "glyph.png" : "glyph@2x.png"
        try data.write(to: URL(fileURLWithPath: directory).appendingPathComponent(name))
    }
}

let toolbarMetrics = GlyphMetrics(
    canvas: 18,
    insetX: 1.0,
    topY: 2.5,
    bottomY: 15.5,
    tabDrop: 2.0,
    tabFlatWidth: 5.5,
    tabSlopeWidth: 2.4,
    topCornerRadius: 1.8,
    bottomCornerRadius: 2.2,
    promptLineWidth: 1.65
)

let statusBarMetrics = GlyphMetrics(
    canvas: 18,
    insetX: 1.0,
    topY: 3.0,
    bottomY: 15.0,
    tabDrop: 2.0,
    tabFlatWidth: 5.4,
    tabSlopeWidth: 2.3,
    topCornerRadius: 1.75,
    bottomCornerRadius: 2.1,
    promptLineWidth: 1.55
)

try write(into: arguments[1], metrics: toolbarMetrics)
try write(into: arguments[2], metrics: statusBarMetrics)
