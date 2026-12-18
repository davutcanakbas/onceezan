import Foundation

/// The shape of a volume fade: straight in decibels, soft at both ends, like a mixer's fader.
public enum FadeCurve {
    /// The volume (0...1) at `progress` (0...1) of a fade from `start` to `end`.
    public static func scalar(start: Double, end: Double, progress: Double) -> Double {
        let start = min(1.0, max(0.0, start))
        let end = min(1.0, max(0.0, end))
        let progress = min(1.0, max(0.0, progress))
        if progress <= 0.0 { return start }
        if progress >= 1.0 { return end }
        let eased = progress * progress * (3.0 - 2.0 * progress)
        let startDecibels = start <= 1e-4 ? -60.0 : 20.0 * log10(start)
        let endDecibels = end <= 1e-4 ? -60.0 : 20.0 * log10(end)
        let level = pow(10.0, (startDecibels + (endDecibels - startDecibels) * eased) / 20.0)
        return min(1.0, max(0.0, level))
    }
}
