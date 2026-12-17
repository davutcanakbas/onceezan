import Foundation
import ServiceManagement

/// "Open at login", through macOS's own login-item list.
enum LoginItem {
    /// Only a real app bundle can be a login item, and test runs leave the list alone.
    static var isAvailable: Bool {
        Bundle.main.bundleURL.pathExtension == "app" && AppPaths.testHome == nil
    }

    /// Returns a message when macOS refused.
    static func apply(_ enabled: Bool) -> String? {
        guard isAvailable else { return nil }
        let service = SMAppService.mainApp
        do {
            if enabled, service.status != .enabled {
                try service.register()
            } else if !enabled, service.status == .enabled {
                try service.unregister()
            }
            return nil
        } catch {
            return error.localizedDescription
        }
    }
}
