import Foundation

/// Builds the quiet windows from prayer times and answers "what is happening now".
public enum Schedule {
    /// One window per enabled prayer, in time order, with overlaps cut so that windows never share a moment.
    public static func windows(
        days: [CivilDay: [Prayer: ClockTime]],
        enabled: Set<Prayer>,
        fadeDownSeconds: Int,
        quietMinutes: Int,
        fadeUpSeconds: Int,
        skip: String? = nil,
        time: PlaceTime
    ) -> [QuietWindow] {
        var windows: [QuietWindow] = []
        for (day, times) in days {
            for (prayer, clock) in times where enabled.contains(prayer) {
                let key = QuietWindow.key(day: day, prayer: prayer)
                let realDay = day.adding(days: dayShift(of: prayer, at: clock, among: times))
                guard key != skip, let start = time.date(realDay, hour: clock.hour, minute: clock.minute)
                else { continue }
                let quietEnd = start.addingTimeInterval(Double(quietMinutes) * 60)
                windows.append(
                    QuietWindow(
                        prayer: prayer,
                        day: day,
                        fadeStart: start.addingTimeInterval(-Double(fadeDownSeconds)),
                        quietStart: start,
                        quietEnd: quietEnd,
                        fadeEnd: quietEnd.addingTimeInterval(Double(fadeUpSeconds))
                    )
                )
            }
        }
        windows.sort { $0.fadeStart < $1.fadeStart }
        return resolveOverlaps(windows)
    }

    /// Far north in summer the night prayers cross midnight. A day's isha that reads earlier than
    /// its maghrib happens after midnight, and a fajr that reads later than its dhuhr happened before it.
    static func dayShift(of prayer: Prayer, at clock: ClockTime, among times: [Prayer: ClockTime]) -> Int {
        func minutes(_ clock: ClockTime) -> Int { clock.hour * 60 + clock.minute }
        switch prayer {
        case .isha:
            if let maghrib = times[.maghrib], minutes(clock) < minutes(maghrib) { return 1 }
        case .fajr:
            if let dhuhr = times[.dhuhr], minutes(clock) > minutes(dhuhr) { return -1 }
        case .dhuhr, .asr, .maghrib:
            break
        }
        return 0
    }

    /// The window that contains this moment, with its phase.
    public static func active(in windows: [QuietWindow], at moment: Date) -> (phase: QuietPhase, window: QuietWindow)? {
        for window in windows {
            if let phase = window.phase(at: moment) {
                return (phase, window)
            }
        }
        return nil
    }

    /// The first ezan after this moment.
    public static func next(in windows: [QuietWindow], after moment: Date) -> QuietWindow? {
        windows.first { $0.quietStart > moment }
    }

    /// When the next window starts before the previous one has finished, the previous one ends early.
    static func resolveOverlaps(_ windows: [QuietWindow]) -> [QuietWindow] {
        var resolved: [QuietWindow] = []
        for window in windows {
            guard var previous = resolved.last, window.fadeStart < previous.fadeEnd else {
                resolved.append(window)
                continue
            }
            if window.fadeStart <= previous.quietEnd {
                previous.quietEnd = window.fadeStart
            }
            previous.fadeEnd = window.fadeStart
            resolved[resolved.count - 1] = previous
            resolved.append(window)
        }
        return resolved
    }
}
