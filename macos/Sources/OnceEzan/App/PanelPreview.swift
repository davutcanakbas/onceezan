import SwiftUI

/// Shows the menu-bar panel in an ordinary window, for `--snapshot-panel`.
final class PanelPreview {
    private let model: AppModel
    private var window: NSWindow?

    init(model: AppModel) {
        self.model = model
    }

    var contentView: NSView? { window?.contentView }

    func show() {
        let panel = PanelView(showsSettings: model.debug.panelShowsSettings, pane: model.debug.pane ?? .location)
        let content = NSHostingController(rootView: panel.languageScope().environment(model))
        let window = NSWindow(contentViewController: content)
        window.styleMask = [.titled]
        window.title = "Önce Ezan"
        window.isReleasedWhenClosed = false
        window.center()
        WindowPresenter.present(window)
        self.window = window
    }
}
