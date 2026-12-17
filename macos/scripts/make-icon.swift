// Draws the app icon: a gold crescent and a dot on deep green, the colours of the original Önce Ezan.
//
//   swift scripts/make-icon.swift <folder.iconset>
//   iconutil -c icns <folder.iconset> -o Resources/AppIcon.icns
//
// scripts/make-icon.sh runs both.
import AppKit

func drawIcon(pixels: Int) -> NSBitmapImageRep? {
    guard let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels,
        bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
        colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0
    ), let context = NSGraphicsContext(bitmapImageRep: bitmap) else { return nil }

    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = context
    let canvas = context.cgContext
    let unit = Double(pixels) / 1024.0
    canvas.scaleBy(x: unit, y: unit)

    // The rounded square macOS icons sit in: 824 of 1024 points, with a soft shadow below.
    let plate = CGRect(x: 100, y: 100, width: 824, height: 824)
    let shape = CGPath(roundedRect: plate, cornerWidth: 185, cornerHeight: 185, transform: nil)
    canvas.saveGState()
    canvas.setShadow(offset: CGSize(width: 0, height: -10), blur: 24, color: CGColor(gray: 0, alpha: 0.3))
    canvas.addPath(shape)
    canvas.setFillColor(CGColor(red: 0.106, green: 0.263, blue: 0.196, alpha: 1))
    canvas.fillPath()
    canvas.restoreGState()

    // Deep green, a little lighter towards the top.
    canvas.saveGState()
    canvas.addPath(shape)
    canvas.clip()
    let greens = [
        CGColor(red: 0.176, green: 0.380, blue: 0.290, alpha: 1),
        CGColor(red: 0.082, green: 0.216, blue: 0.161, alpha: 1),
    ]
    if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: greens as CFArray, locations: [0, 1]) {
        canvas.drawLinearGradient(
            gradient, start: CGPoint(x: 512, y: plate.maxY), end: CGPoint(x: 512, y: plate.minY), options: []
        )
    }
    canvas.restoreGState()

    // The crescent: a disc with a smaller disc cut out of its right side.
    let gold = CGColor(red: 0.910, green: 0.769, blue: 0.431, alpha: 1)
    let moon = CGRect(x: 512 - 20 - 230, y: 512 - 230, width: 460, height: 460)
    let bite = CGRect(x: 512 + 85 - 190, y: 512 + 30 - 190, width: 380, height: 380)
    canvas.saveGState()
    canvas.addRect(CGRect(x: 0, y: 0, width: 1024, height: 1024))
    canvas.addEllipse(in: bite)
    canvas.clip(using: .evenOdd)
    canvas.addEllipse(in: moon)
    canvas.setFillColor(gold)
    canvas.fillPath()
    canvas.restoreGState()

    // The dot inside the crescent's opening.
    canvas.addEllipse(in: CGRect(x: 512 + 190 - 46, y: 512 + 40 - 46, width: 92, height: 92))
    canvas.setFillColor(gold)
    canvas.fillPath()

    NSGraphicsContext.restoreGraphicsState()
    return bitmap
}

guard CommandLine.arguments.count == 2 else {
    print("usage: swift make-icon.swift <folder.iconset>")
    exit(2)
}
let folder = URL(filePath: CommandLine.arguments[1])
try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
let sizes = [16, 32, 128, 256, 512]
for points in sizes {
    for scale in [1, 2] {
        let name = scale == 1 ? "icon_\(points)x\(points).png" : "icon_\(points)x\(points)@2x.png"
        guard let png = drawIcon(pixels: points * scale)?.representation(using: .png, properties: [:]) else {
            print("could not draw \(name)")
            exit(1)
        }
        try png.write(to: folder.appending(path: name))
    }
}
print("drew \(sizes.count * 2) pictures into \(folder.path())")
