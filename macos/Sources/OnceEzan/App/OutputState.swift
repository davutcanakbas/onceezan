import OnceEzanCore

/// What the app can do with the sound output in use.
nonisolated enum OutputState: Equatable, Sendable {
    /// The volume can be faded.
    case ready
    /// No volume to fade, but it can be switched off.
    case muteOnly(String)
    /// Neither volume nor mute can be set from here.
    case fixed(String)
    case missing

    static var current: OutputState {
        guard let device = VolumeDevice.defaultOutput else { return .missing }
        if device.canSetVolume { return .ready }
        return device.canMute ? .muteOnly(device.name) : .fixed(device.name)
    }

    /// A remark for the user, or nil when all is well.
    func remark(_ texts: any Texts) -> String? {
        switch self {
        case .ready: nil
        case .muteOnly(let name): texts.outputCannotFade(name)
        case .fixed(let name): texts.outputFixed(name)
        case .missing: texts.noOutput
        }
    }
}
