import Foundation

/// Where the app keeps its files: `~/Library/Application Support/OnceEzan`.
nonisolated enum AppPaths {
    /// Set `ONCEEZAN_HOME` to keep a test run away from the real settings.
    static let testHome = ProcessInfo.processInfo.environment["ONCEEZAN_HOME"].flatMap { $0.isEmpty ? nil : $0 }

    static let directory: URL =
        if let testHome {
            URL(filePath: testHome, directoryHint: .isDirectory)
        } else {
            URL.applicationSupportDirectory.appending(path: "OnceEzan", directoryHint: .isDirectory)
        }

    static let settings = directory.appending(path: "ayarlar.json")
    static let cache = directory.appending(path: "vakitler.json")
    static let log = directory.appending(path: "onceezan.log")

    /// The district list shipped inside the app.
    static var places: URL? {
        Bundle.main.url(forResource: "places", withExtension: "json")
    }
}
