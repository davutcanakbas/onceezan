import SwiftUI

/// What opens under the menu-bar symbol: the whole app in a small panel.
struct PanelView: View {
    /// One size for every page and every state. macOS resizes the panel around its middle when
    /// its content changes height, and the panel then hangs away from the menu bar; so nothing
    /// in it may change its size while it is open.
    static let size = CGSize(width: 340, height: 560)

    @Environment(AppModel.self) private var model
    @Environment(\.dismiss) private var dismiss
    @State private var showsSettings: Bool
    @State private var settingsPane: Pane

    init(showsSettings: Bool = false, pane: Pane = .location) {
        _showsSettings = State(initialValue: showsSettings)
        _settingsPane = State(initialValue: Pane.settings.contains(pane) ? pane : .location)
    }

    var body: some View {
        VStack(spacing: 0) {
            Group {
                if showsSettings {
                    PanelSettings(pane: $settingsPane, back: showToday)
                } else {
                    PanelToday(openSettings: openSettings)
                }
            }
            .frame(maxHeight: .infinity, alignment: .top)
            PanelFooter(showsSettings: showsSettings, openSettings: openSettings, openWindow: openWindow)
        }
        .frame(width: Self.size.width, height: Self.size.height)
        .onAppear(perform: model.refresh)
    }

    private func openSettings(_ pane: Pane) {
        settingsPane = pane
        showsSettings = true
    }

    private func showToday() {
        showsSettings = false
    }

    /// Moves to the window, on the page the panel was showing.
    private func openWindow() {
        let pane = showsSettings ? settingsPane : Pane.today
        dismiss()
        model.showWindow(pane)
    }
}
