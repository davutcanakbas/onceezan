import SwiftUI

/// Owns the main window. While it is open the app has a Dock icon like any other app;
/// closing it leaves the app running in the menu bar.
final class MainWindowController: NSObject, NSWindowDelegate {
    private let model: AppModel
    private var window: NSWindow?

    init(model: AppModel) {
        self.model = model
    }

    func show(_ pane: Pane) {
        model.windowPane = pane
        let window = window ?? makeWindow()
        self.window = window
        WindowPresenter.present(window)
    }

    var contentView: NSView? { window?.contentView }

    private func makeWindow() -> NSWindow {
        let content = NSHostingController(rootView: MainWindow().languageScope().environment(model))
        content.sceneBridgingOptions = [.toolbars, .title]
        let window = NSWindow(contentViewController: content)
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView]
        window.title = "Önce Ezan"
        window.setContentSize(NSSize(width: 840, height: model.debug.snapshotHeight ?? 640))
        window.contentMinSize = NSSize(width: 700, height: 460)
        window.isReleasedWhenClosed = false
        window.delegate = self
        window.center()
        return window
    }

    func windowWillClose(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
    }
}
