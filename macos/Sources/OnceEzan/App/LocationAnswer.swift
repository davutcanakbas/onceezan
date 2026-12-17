/// What came back from asking the Mac where it is.
nonisolated enum LocationAnswer: Sendable {
    case found(latitude: Double, longitude: Double)
    case denied
    case unavailable
}
