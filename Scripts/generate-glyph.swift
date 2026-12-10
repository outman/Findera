//
//  generate-glyph.swift
//  Findera
//
//  Draws the Findera glyph, a ring with a center dot, as black-and-clear
//  template images. Run from the repository root:
//
//      swift Scripts/generate-glyph.swift \
//          Shared/Resources/SharedAssets.xcassets/ToolbarGlyph.imageset \
//          Findera/Assets.xcassets/StatusBarGlyph.imageset
//

import AppKit

let arguments = CommandLine.arguments
guard arguments.count == 3 else {
    fatalError("usage: generate-glyph.swift <toolbar imageset> <status bar imageset>")
}

/// The radii and the line width are in points on a canvas of `size` points.
func render(size: CGFloat, scale: Int, ringRadius: CGFloat, ringWidth: CGFloat, dotRadius: CGFloat) -> Data {
    let pixels = Int(size * CGFloat(scale))
    guard let representation = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8, samplesPerPixel: 4,
        hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
    ) else {
        fatalError("can't create a bitmap")
    }

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: representation)
    let context = NSGraphicsContext.current!
    context.cgContext.scaleBy(x: CGFloat(scale), y: CGFloat(scale))

    NSColor.black.setStroke()
    NSColor.black.setFill()
    let center = NSPoint(x: size / 2, y: size / 2)
    let ring = NSBezierPath(
        ovalIn: NSRect(x: center.x - ringRadius, y: center.y - ringRadius, width: ringRadius * 2, height: ringRadius * 2)
    )
    ring.lineWidth = ringWidth
    ring.stroke()
    NSBezierPath(
        ovalIn: NSRect(x: center.x - dotRadius, y: center.y - dotRadius, width: dotRadius * 2, height: dotRadius * 2)
    ).fill()

    context.flushGraphics()
    NSGraphicsContext.restoreGraphicsState()
    guard let data = representation.representation(using: .png, properties: [:]) else {
        fatalError("can't encode a PNG")
    }
    return data
}

func write(into directory: String, size: CGFloat, ringRadius: CGFloat, ringWidth: CGFloat, dotRadius: CGFloat) throws {
    for scale in [1, 2] {
        let data = render(size: size, scale: scale, ringRadius: ringRadius, ringWidth: ringWidth, dotRadius: dotRadius)
        let name = scale == 1 ? "glyph.png" : "glyph@2x.png"
        try data.write(to: URL(fileURLWithPath: directory).appendingPathComponent(name))
    }
}

try write(into: arguments[1], size: 18, ringRadius: 6.5, ringWidth: 2, dotRadius: 1.9)
try write(into: arguments[2], size: 16, ringRadius: 5.6, ringWidth: 1.8, dotRadius: 1.6)
