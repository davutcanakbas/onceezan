import AppKit
import CoreAudio

/// Which programs are making sound or listening to the microphone right now.
///
/// macOS answers this without any permission. One limit matters: a browser keeps its
/// output open for about ten seconds after its page pauses, so "output running" lags.
nonisolated enum SoundActivity {
    private static let system = AudioObjectID(kAudioObjectSystemObject)
    private static let ownPID = ProcessInfo.processInfo.processIdentifier

    /// Process IDs of other programs with sound output running.
    static func outputClients() -> Set<pid_t> {
        Set(clients(running: kAudioProcessPropertyIsRunningOutput).map(\.pid))
    }

    /// The name of an app that has the microphone open, which the app takes to be a call.
    static func callApp() -> String? {
        guard let client = clients(running: kAudioProcessPropertyIsRunningInput).first(where: isCallCandidate) else {
            return nil
        }
        if let name = NSRunningApplication(processIdentifier: client.pid)?.localizedName {
            return name
        }
        return client.bundleID.isEmpty ? "bir uygulama" : client.bundleID
    }

    /// Every sound client with its state, for `--sound-report`.
    static func report() -> [String] {
        let output = Set(clients(running: kAudioProcessPropertyIsRunningOutput))
        let input = Set(clients(running: kAudioProcessPropertyIsRunningInput))
        return allClients().map { client in
            let name = client.bundleID.isEmpty ? "pid \(client.pid)" : client.bundleID
            let flags = [output.contains(client) ? "output" : nil, input.contains(client) ? "input" : nil]
                .compactMap(\.self).joined(separator: "+")
            return flags.isEmpty ? name : "\(name) [\(flags)]"
        }
    }

    /// Apple's own background listeners (Siri, dictation, sound recognition) are not calls. FaceTime is.
    private static func isCallCandidate(_ client: AudioClient) -> Bool {
        let id = client.bundleID.lowercased()
        guard id.hasPrefix("com.apple.") else { return true }
        return id.contains("facetime") || id.contains("avconference")
    }

    private static func clients(running selector: AudioObjectPropertySelector) -> [AudioClient] {
        allObjects().compactMap { object in
            guard read(object, selector, UInt32(0)) == 1 else { return nil }
            return client(object)
        }
    }

    private static func allClients() -> [AudioClient] {
        allObjects().compactMap(client)
    }

    private static func client(_ object: AudioObjectID) -> AudioClient? {
        guard let pid = read(object, kAudioProcessPropertyPID, pid_t(0)), pid != ownPID else { return nil }
        return AudioClient(pid: pid, bundleID: bundleID(object))
    }

    private static func allObjects() -> [AudioObjectID] {
        var address = address(kAudioHardwarePropertyProcessObjectList)
        var size = UInt32(0)
        guard AudioObjectGetPropertyDataSize(system, &address, 0, nil, &size) == noErr, size > 0 else { return [] }
        var objects = [AudioObjectID](repeating: 0, count: Int(size) / MemoryLayout<AudioObjectID>.size)
        guard AudioObjectGetPropertyData(system, &address, 0, nil, &size, &objects) == noErr else { return [] }
        return Array(objects.prefix(Int(size) / MemoryLayout<AudioObjectID>.size))
    }

    private static func bundleID(_ object: AudioObjectID) -> String {
        var address = address(kAudioProcessPropertyBundleID)
        var text: Unmanaged<CFString>?
        var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
        guard AudioObjectGetPropertyData(object, &address, 0, nil, &size, &text) == noErr, let text else { return "" }
        return text.takeRetainedValue() as String
    }

    private static func read<Value: BitwiseCopyable>(_ object: AudioObjectID, _ selector: AudioObjectPropertySelector, _ empty: Value) -> Value? {
        var address = address(selector)
        var value = empty
        var size = UInt32(MemoryLayout<Value>.size)
        guard AudioObjectGetPropertyData(object, &address, 0, nil, &size, &value) == noErr else { return nil }
        return value
    }

    private static func address(_ selector: AudioObjectPropertySelector) -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(
            mSelector: selector,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
    }
}
