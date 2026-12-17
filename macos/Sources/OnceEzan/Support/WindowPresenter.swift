import AppKit

/// Puts a window on screen.
///
/// A test run (one with its own data folder) must not get in the way of whoever is working on
/// the Mac. Its windows open on the second display, never on the main one, behind the other
/// apps' windows, and they take neither the keyboard nor the front; the app gets no Dock icon.
enum WindowPresenter {
    static var isTestRun: Bool { AppPaths.testHome != nil }

    static func present(_ window: NSWindow) {
        guard isTestRun else {
            NSApp.setActivationPolicy(.regular)
            NSApp.activate()
            window.makeKeyAndOrderFront(nil)
            return
        }
        let screens = NSScreen.screens
        guard screens.count > 1 else {
            // One display only: the window is laid out and drawn for pictures, but never shown.
            AppLog.write("test run: one display only, the window stays off screen")
            return
        }
        let area = screens[1].visibleFrame
        window.setFrameOrigin(NSPoint(x: area.midX - window.frame.width / 2, y: area.midY - window.frame.height / 2))
        window.orderBack(nil)
        let landed = window.screen.flatMap { screens.firstIndex(of: $0) }.map { String($0 + 1) } ?? "none"
        AppLog.write("test run: window on display \(landed) of \(screens.count), behind the other apps; app active: \(NSApp.isActive)")
    }
}
