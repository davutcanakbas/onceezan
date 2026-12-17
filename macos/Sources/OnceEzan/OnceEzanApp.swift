import SwiftUI

/// Önce Ezan for the Mac: turns the sound down and pauses the music at each ezan.
/// The whole app is in the menu-bar panel; the same pages are also a window.
@main
struct OnceEzanApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var delegate
    @ObservedObject private var symbol = MenuBarSymbol.shared

    var body: some Scene {
        MenuBarExtra(isInserted: $symbol.isShown) {
            PanelView()
                .languageScope()
                .environment(delegate.model)
        } label: {
            MenuBarIcon()
                .environment(delegate.model)
        }
        .menuBarExtraStyle(.window)
    }
}
