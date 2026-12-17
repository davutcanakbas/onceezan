import Foundation
import OnceEzanCore

/// Sleeps until the next boundary of a quiet window, then tells the audio engine what to do.
///
/// It rereads the clock and the plan at least every five seconds, so sleep, wake and a
/// changed clock need no special handling: the next look simply finds the right phase.
final class Scheduler {
    private struct Step: Equatable {
        let key: String
        let phase: QuietPhase
    }

    private let audio: AudioEngine
    private let plan: (Date) -> Plan
    private let respectsCalls: () -> Bool
    private let onStatus: (StatusLine) -> Void

    private var loop: Task<Void, Never>?
    private var sleeper: Task<Void, Never>?
    private var wakeRequested = false
    private var step: Step?
    private var lastReport: StatusLine?
    /// An ezan left alone because a call was running when it began.
    private var callSkip: (key: String, app: String)?
    private var recoversWhenIdle: Bool

    private(set) var currentKey: String?

    /// True while an ezan window is being acted on.
    var isBusy: Bool { step != nil }

    init(
        audio: AudioEngine,
        recoversWhenIdle: Bool,
        plan: @escaping (Date) -> Plan,
        respectsCalls: @escaping () -> Bool,
        onStatus: @escaping (StatusLine) -> Void
    ) {
        self.audio = audio
        self.recoversWhenIdle = recoversWhenIdle
        self.plan = plan
        self.respectsCalls = respectsCalls
        self.onStatus = onStatus
    }

    func start() {
        guard loop == nil else { return }
        loop = Task { [weak self] in
            while !Task.isCancelled {
                guard let self else { return }
                let wait = await self.tick()
                await self.sleep(for: wait)
            }
        }
    }

    func stop() {
        loop?.cancel()
        loop = nil
        sleeper?.cancel()
    }

    /// Look again now: the settings, the times or the skip changed.
    func wake() {
        wakeRequested = true
        sleeper?.cancel()
    }

    private func sleep(for seconds: Double) async {
        if wakeRequested {
            wakeRequested = false
            return
        }
        let nap = Task<Void, Never> {
            try? await Task.sleep(for: .seconds(max(0.2, seconds)))
        }
        sleeper = nap
        await nap.value
        sleeper = nil
        wakeRequested = false
    }

    /// Acts on the present moment and returns how long to sleep.
    private func tick() async -> Double {
        let now = Date.now
        let plan = plan(now)
        guard plan.located else {
            clearAudio()
            report(.needsPlace)
            return 5
        }
        guard plan.enabled else {
            clearAudio()
            report(.off)
            return 5
        }

        var active = Schedule.active(in: plan.windows, at: now)
        if let current = active {
            if callSkip?.key != current.window.key {
                callSkip = nil
            }
            if callSkip == nil, step?.key != current.window.key, respectsCalls(), let app = SoundActivity.callApp() {
                callSkip = (current.window.key, app)
                AppLog.write("\(current.window.prayer.rawValue): a call is running (\(app)), sound left alone")
            }
            if callSkip != nil {
                active = nil
            }
        } else {
            callSkip = nil
        }

        if active == nil, await audio.isPreviewing {
            return 1
        }

        let next = active.map { Step(key: $0.window.key, phase: $0.phase) }
        if next != step {
            if let active {
                enter(active.phase, active.window, now)
            } else if step?.phase == .down || step?.phase == .quiet {
                Task { await audio.restore() }
                report(.restoring)
            }
            step = next
            currentKey = active?.window.key
        } else if active?.phase == .quiet {
            Task { await audio.holdQuiet() }
        }

        guard let active else {
            return idle(plan, now)
        }
        return switch active.phase {
        case .down: wait(until: active.window.quietStart, now)
        case .quiet: min(4, max(0.5, active.window.quietEnd.timeIntervalSince(now)))
        case .up: wait(until: active.window.fadeEnd, now)
        }
    }

    private func enter(_ phase: QuietPhase, _ window: QuietWindow, _ now: Date) {
        let name = window.prayer.rawValue
        recoversWhenIdle = false
        switch phase {
        case .down:
            let remaining = window.quietStart.timeIntervalSince(now)
            Task { await audio.fadeDown(over: remaining) }
            AppLog.write("\(name): sound going down")
            report(.fadingDown(window.prayer))
        case .quiet:
            Task { await audio.holdQuiet() }
            AppLog.write("\(name): adhan time, sound off")
            report(.quiet(window.prayer))
        case .up:
            let remaining = window.fadeEnd.timeIntervalSince(now)
            Task { await audio.fadeUp(over: remaining) }
            AppLog.write("\(name): sound coming back")
            report(.restoring)
        }
    }

    private func idle(_ plan: Plan, _ now: Date) -> Double {
        if recoversWhenIdle {
            recoversWhenIdle = false
            Task { await audio.recoverAfterUncleanExit() }
        } else {
            Task { await audio.settleWhenIdle() }
        }
        if let callSkip {
            report(.call(app: callSkip.app))
            return 5
        }
        guard let upcoming = Schedule.next(in: plan.windows, after: now) else {
            report(.noneLeft)
            return 5
        }
        let isToday = plan.time.day(of: upcoming.quietStart) == plan.time.day(of: now)
        report(.next(upcoming.prayer, at: upcoming.quietStart, isToday: isToday))
        return wait(until: upcoming.fadeStart, now)
    }

    private func clearAudio() {
        if step != nil {
            Task { await audio.restore() }
        }
        step = nil
        currentKey = nil
        callSkip = nil
    }

    private func report(_ status: StatusLine) {
        guard status != lastReport else { return }
        lastReport = status
        onStatus(status)
    }

    private func wait(until moment: Date, _ now: Date) -> Double {
        min(5, max(0.4, moment.timeIntervalSince(now)))
    }
}
