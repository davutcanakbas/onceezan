import AppKit

/// Saves a picture of a view, for the `--snapshot` launch arguments.
enum ViewSnapshot {
    static func save(_ view: NSView?, to path: String) {
        guard let view, let image = view.bitmapImageRepForCachingDisplay(in: view.bounds) else { return }
        // The window's own background is not part of the view, so paint it first:
        // without it, light text in Dark Mode lands on nothing.
        if let context = NSGraphicsContext(bitmapImageRep: image) {
            NSGraphicsContext.saveGraphicsState()
            NSGraphicsContext.current = context
            view.effectiveAppearance.performAsCurrentDrawingAppearance {
                NSColor.windowBackgroundColor.setFill()
                NSRect(origin: .zero, size: view.bounds.size).fill()
            }
            NSGraphicsContext.restoreGraphicsState()
        }
        view.cacheDisplay(in: view.bounds, to: image)
        try? image.representation(using: .png, properties: [:])?.write(to: URL(filePath: path))
    }
}
