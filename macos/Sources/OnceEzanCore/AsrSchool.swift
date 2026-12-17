/// How the afternoon prayer is worked out: when a shadow is as long as its object, or twice as long.
public enum AsrSchool: Int, Sendable, Codable, CaseIterable, Identifiable {
    /// Shafi, Maliki, Hanbali; also what Diyanet publishes.
    case standard = 0
    case hanafi = 1

    public var id: Int { rawValue }

    var shadowFactor: Double {
        self == .hanafi ? 2.0 : 1.0
    }
}
