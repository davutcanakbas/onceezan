import Foundation

/// A running program that has a sound stream open.
nonisolated struct AudioClient: Hashable, Sendable {
    let pid: pid_t
    let bundleID: String
}
