import Foundation
import OnceEzanCore

/// Turns the sound down, holds it at zero, pauses the music, and puts everything back.
///
/// Every command takes a ticket. A newer command changes the ticket, and an older
/// command that is still fading notices and stops, so the newest command always wins.
actor AudioEngine {
    private enum Target {
        case silence, saved
    }

    private let events: AudioEngineEvents
    private var ticket = 0
    private var isHolding = false
    private var held: [VolumeDevice: HeldLevel] = [:]
    private var remembered: Float?
    private var media = MediaPause()
    private var pausesMedia: Bool
    private var previewTicket: Int?
    private var activeFades = 0

    /// Seconds to wait for a paused program to close its sound output. Browsers take about ten.
    private let pauseVerdictSeconds = 14.0

    init(rememberedVolume: Double?, pausesMedia: Bool, events: AudioEngineEvents) {
        if let rememberedVolume, rememberedVolume > 0.02 {
            remembered = Float(rememberedVolume)
        }
        self.pausesMedia = pausesMedia
        self.events = events
    }

    var isPreviewing: Bool { previewTicket != nil }

    func setPausesMedia(_ value: Bool) {
        pausesMedia = value
    }

    // MARK: - Commands

    /// Before the ezan: bring the sound down to zero, then pause the music.
    func fadeDown(over seconds: Double) async {
        let ticket = begin()
        capture()
        guard await fade(ticket, to: .silence, over: seconds) else { return }
        silenceCurrentOutput()
        await pausePlayingMedia()
    }

    /// During the ezan: keep the sound at zero and settle whether the music really paused.
    func holdQuiet() async {
        _ = begin()
        capture()
        silenceCurrentOutput()
        if media.outcome == .idle {
            await pausePlayingMedia()
        } else {
            await reviewPause()
        }
    }

    /// After the ezan: resume the music and bring the sound back.
    func fadeUp(over seconds: Double) async {
        let ticket = begin()
        capture()
        await resumeMedia()
        if await fade(ticket, to: .saved, over: seconds) {
            release()
        }
    }

    /// The ezan was skipped or the app was switched off: give the sound back now.
    func restore() async {
        await finish(begin(), over: 2.0)
    }

    /// The app is quitting.
    func shutdown() async {
        await finish(begin(), over: 1.2)
    }

    /// "Şimdi dene": the whole sequence in about fifteen seconds.
    func preview() async {
        let ticket = begin()
        previewTicket = ticket
        defer {
            if previewTicket == ticket { previewTicket = nil }
        }
        AppLog.write("test started")
        capture()
        guard await fade(ticket, to: .silence, over: 5) else { return }
        silenceCurrentOutput()
        await pausePlayingMedia()
        guard await pause(ticket, for: 4) else { return }
        await resumeMedia()
        if await fade(ticket, to: .saved, over: 5) {
            release()
            AppLog.write("test finished")
        }
    }

    /// No ezan is near. A sound that is somehow still held is given back, so a slip
    /// elsewhere can never leave the Mac silent; otherwise the user's volume is remembered.
    func settleWhenIdle() async {
        guard previewTicket == nil, activeFades == 0 else { return }
        if isHolding {
            AppLog.write("no adhan is near but the sound was still held: giving it back")
            await finish(begin(), over: 2.0)
        } else {
            noteUserVolume()
        }
    }

    /// While idle: remember the volume the user has chosen.
    private func noteUserVolume() {
        guard !isHolding, previewTicket == nil,
              let device = VolumeDevice.defaultOutput, device.isMuted != true,
              let current = device.volume, current >= 0.02
        else { return }
        if let remembered, abs(remembered - current) < 0.03 { return }
        remember(current)
    }

    /// The last run ended while the sound was held down. Bring it back if it is still at zero.
    func recoverAfterUncleanExit() async {
        guard !isHolding else { return }
        guard let device = VolumeDevice.defaultOutput, device.canSetVolume,
              let current = device.volume, current < 0.02, let remembered
        else {
            events.holdingChanged(false)
            return
        }
        AppLog.write("the last run ended during an adhan: bringing the sound back")
        let ticket = begin()
        isHolding = true
        held[device] = HeldLevel(volume: remembered, wasMuted: false, canMute: device.canMute)
        if await fade(ticket, to: .saved, over: 1.2) {
            release()
        }
    }

    // MARK: - Volume

    private func begin() -> Int {
        ticket += 1
        return ticket
    }

    /// Remembers the current output's level the first time the app touches it.
    private func capture() {
        if !isHolding {
            isHolding = true
            events.holdingChanged(true)
        }
        guard let device = VolumeDevice.defaultOutput, held[device] == nil else { return }
        var volume = device.canSetVolume ? device.volume : nil
        if let current = volume {
            if current < 0.02, let remembered {
                // Already at zero: that is ours from an earlier run, not the user's choice.
                volume = remembered
            } else if current >= 0.02 {
                remember(current)
            }
        }
        held[device] = HeldLevel(volume: volume, wasMuted: device.isMuted ?? false, canMute: device.canMute)
    }

    private func remember(_ volume: Float) {
        remembered = volume
        events.rememberVolume(Double(volume))
    }

    private func silenceCurrentOutput() {
        guard let device = VolumeDevice.defaultOutput, let level = held[device], !level.wasMuted else { return }
        if level.volume != nil {
            device.setVolume(0)
        } else if level.canMute {
            device.setMuted(true)
        }
    }

    /// Moves the current output's volume along the fade curve. False when a newer command took over.
    private func fade(_ ticket: Int, to target: Target, over seconds: Double) async -> Bool {
        guard let device = VolumeDevice.defaultOutput, let level = held[device], !level.wasMuted,
              let saved = level.volume, let start = device.volume
        else {
            // Nothing to fade here: the output was muted already, or it has no volume control.
            return ticket == self.ticket
        }
        let end: Float = target == .silence ? 0 : saved
        activeFades += 1
        defer { activeFades -= 1 }
        if seconds > 0.05 {
            let clock = ContinuousClock()
            let began = clock.now
            while true {
                guard ticket == self.ticket else { return false }
                let elapsed = (clock.now - began) / .seconds(1)
                let progress = min(1.0, elapsed / seconds)
                let value = FadeCurve.scalar(start: Double(start), end: Double(end), progress: progress)
                device.setVolume(Float(value))
                if progress >= 1.0 { break }
                try? await Task.sleep(for: .seconds(min(0.08, max(0.01, seconds - elapsed))))
            }
        }
        device.setVolume(end)
        return ticket == self.ticket
    }

    private func pause(_ ticket: Int, for seconds: Double) async -> Bool {
        let clock = ContinuousClock()
        let end = clock.now + .seconds(seconds)
        while ticket == self.ticket {
            if clock.now >= end { return true }
            try? await Task.sleep(for: .milliseconds(50))
        }
        return false
    }

    private func finish(_ ticket: Int, over seconds: Double) async {
        guard isHolding else { return }
        await resumeMedia()
        if await fade(ticket, to: .saved, over: seconds) {
            release()
        }
    }

    /// Puts every output the app touched back, and forgets them.
    private func release() {
        for (device, level) in held where !level.wasMuted {
            if let saved = level.volume {
                device.setVolume(saved)
            } else if level.canMute {
                device.setMuted(false)
            }
        }
        held = [:]
        media = MediaPause()
        if isHolding {
            isHolding = false
            events.holdingChanged(false)
        }
    }

    // MARK: - Music

    /// Presses play/pause once, if some program is making sound and macOS lets the app press keys.
    private func pausePlayingMedia() async {
        guard pausesMedia, media.outcome == .idle, MediaKey.isAllowed else { return }
        let playing = SoundActivity.outputClients()
        guard !playing.isEmpty else { return }
        media = MediaPause(outcome: .pending, pressedAt: .now, playingBefore: playing)
        await MediaKey.pressPlayPause()
        AppLog.write("pressed play/pause (\(playing.count) apps were playing)")
    }

    /// Decides what the press did, once the sound outputs have had time to settle.
    private func reviewPause() async {
        guard media.outcome == .pending, let pressedAt = media.pressedAt else { return }
        let playing = SoundActivity.outputClients()
        let stopped = media.playingBefore.subtracting(playing)
        if !stopped.isEmpty {
            media.outcome = .confirmed
            media.stopped = stopped
            AppLog.write("the music stopped")
            return
        }
        let elapsed = (ContinuousClock.now - pressedAt) / .seconds(1)
        let startedSomething = elapsed > 2 && !playing.subtracting(media.playingBefore).isEmpty
        if startedSomething || elapsed > pauseVerdictSeconds {
            // The press paused nothing, or it started a player that was waiting. Press it back.
            media.outcome = .undone
            await MediaKey.pressPlayPause()
            AppLog.write("the key did not stop the music: pressed again to undo")
        }
    }

    /// Presses play/pause again when the app's own press is still in effect.
    private func resumeMedia() async {
        let state = media
        media = MediaPause()
        switch state.outcome {
        case .idle, .undone:
            break
        case .pending:
            // Too early to know what the press did. A second press puts it back either way.
            await MediaKey.pressPlayPause()
            AppLog.write("pressed play/pause to resume")
        case .confirmed:
            // If the paused program is playing again, the user resumed it. Leave it.
            if state.stopped.isDisjoint(with: SoundActivity.outputClients()) {
                await MediaKey.pressPlayPause()
                AppLog.write("pressed play/pause to resume")
            }
        }
    }
}
