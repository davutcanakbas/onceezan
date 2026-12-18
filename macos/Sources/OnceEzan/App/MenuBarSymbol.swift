import AppKit
import Combine

/// "Show in menu bar", in the form the menu-bar scene listens to.
/// A scene does not notice a change of the settings themselves, so the setting is mirrored here.
final class MenuBarSymbol: ObservableObject {
    static let shared = MenuBarSymbol()

    /// For the checks. While the symbol shows, macOS keeps a window for it per display and
    /// desktop; once it is hidden a single leftover stays (macOS 27.2: eleven, then one).
    var report: String {
        let windows = NSApp.windows.count { $0.className.contains("StatusBar") }
        return "menu bar symbol: switched \(isShown ? "on" : "off"), its windows: \(windows)"
    }

    /// Told when the value really changes, also when macOS changes it (the symbol dragged out).
    var onChange: (Bool) -> Void = { _ in }

    /// Not `@Published`, on purpose. The menu-bar scene writes the value back through its
    /// binding, and `@Published` announces every write, also of the same value: the scene then
    /// updated without end and the app froze the moment the symbol was switched off.
    var isShown = true {
        willSet {
            if newValue != isShown {
                objectWillChange.send()
            }
        }
        didSet {
            if oldValue != isShown {
                onChange(isShown)
            }
        }
    }
}
