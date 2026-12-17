// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "OnceEzan",
    platforms: [.macOS("14.2")],
    targets: [
        // Prayer times, places, the quiet-window schedule and settings. No user interface.
        .target(name: "OnceEzanCore"),
        // The menu-bar app: sound control, music pause, settings window.
        .executableTarget(
            name: "OnceEzan",
            dependencies: ["OnceEzanCore"],
            swiftSettings: [.defaultIsolation(MainActor.self)]
        ),
        .testTarget(name: "OnceEzanCoreTests", dependencies: ["OnceEzanCore"]),
    ]
)
