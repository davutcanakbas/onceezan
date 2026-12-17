import CoreAudio
import Foundation

/// One sound output (speakers, headphones, a Bluetooth speaker) and its volume, through Core Audio.
nonisolated struct VolumeDevice: Hashable, Sendable {
    let id: AudioObjectID

    /// The output the Mac is playing through right now.
    static var defaultOutput: VolumeDevice? {
        var id = AudioObjectID(kAudioObjectUnknown)
        var size = UInt32(MemoryLayout<AudioObjectID>.size)
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        let status = AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &size, &id)
        guard status == noErr, id != AudioObjectID(kAudioObjectUnknown) else { return nil }
        return VolumeDevice(id: id)
    }

    /// 'vmvc': the one volume the menu-bar slider moves, whatever the device's channels are.
    private static let mainVolume: AudioObjectPropertySelector = 0x766D_7663

    /// False for outputs with no software volume, such as many HDMI monitors.
    var canSetVolume: Bool { isSettable(Self.mainVolume) }

    var canMute: Bool { isSettable(kAudioDevicePropertyMute) }

    /// 0...1, or nil when the output has no volume to read.
    var volume: Float? {
        read(Self.mainVolume, Float32(0))
    }

    @discardableResult
    func setVolume(_ value: Float) -> Bool {
        write(Self.mainVolume, Float32(min(1, max(0, value))))
    }

    var isMuted: Bool? {
        read(kAudioDevicePropertyMute, UInt32(0)).map { $0 != 0 }
    }

    @discardableResult
    func setMuted(_ muted: Bool) -> Bool {
        write(kAudioDevicePropertyMute, UInt32(muted ? 1 : 0))
    }

    var name: String {
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioObjectPropertyName,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )
        var text: Unmanaged<CFString>?
        var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
        guard AudioObjectGetPropertyData(id, &address, 0, nil, &size, &text) == noErr, let text else {
            return "Output"
        }
        return text.takeRetainedValue() as String
    }

    // MARK: - Core Audio plumbing

    private func address(_ selector: AudioObjectPropertySelector) -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(
            mSelector: selector,
            mScope: kAudioDevicePropertyScopeOutput,
            mElement: kAudioObjectPropertyElementMain
        )
    }

    private func isSettable(_ selector: AudioObjectPropertySelector) -> Bool {
        var address = address(selector)
        guard AudioObjectHasProperty(id, &address) else { return false }
        var settable = DarwinBoolean(false)
        return AudioObjectIsPropertySettable(id, &address, &settable) == noErr && settable.boolValue
    }

    private func read<Value: BitwiseCopyable>(_ selector: AudioObjectPropertySelector, _ empty: Value) -> Value? {
        var address = address(selector)
        var value = empty
        var size = UInt32(MemoryLayout<Value>.size)
        guard AudioObjectGetPropertyData(id, &address, 0, nil, &size, &value) == noErr else { return nil }
        return value
    }

    private func write<Value: BitwiseCopyable>(_ selector: AudioObjectPropertySelector, _ value: Value) -> Bool {
        var address = address(selector)
        var value = value
        return AudioObjectSetPropertyData(id, &address, 0, nil, UInt32(MemoryLayout<Value>.size), &value) == noErr
    }
}
