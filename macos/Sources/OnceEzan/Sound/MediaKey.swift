import AppKit

/// The keyboard's play/pause key, pressed by the app.
///
/// This is how the music is paused and resumed: the same key works for a browser tab,
/// Music, Spotify and most players. macOS only lets an app press keys after the user
/// allows it under Privacy & Security → Accessibility.
enum MediaKey {
    /// True when macOS lets this app press keys. The second check notices the user's yes without a relaunch.
    nonisolated static var isAllowed: Bool {
        CGPreflightPostEventAccess() || AXIsProcessTrusted()
    }

    /// Makes macOS show its permission dialog the first time. The answer is given in System Settings.
    static func requestAccess() {
        _ = CGRequestPostEventAccess()
    }

    static func pressPlayPause() {
        post(isDown: true)
        post(isDown: false)
    }

    private static func post(isDown: Bool) {
        let playPause = 16 // NX_KEYTYPE_PLAY
        let state = isDown ? 0xA : 0xB
        let event = NSEvent.otherEvent(
            with: .systemDefined,
            location: .zero,
            modifierFlags: NSEvent.ModifierFlags(rawValue: UInt(state << 8)),
            timestamp: 0,
            windowNumber: 0,
            context: nil,
            subtype: 8, // a media key
            data1: (playPause << 16) | (state << 8),
            data2: -1
        )
        event?.cgEvent?.post(tap: .cghidEventTap)
    }
}
