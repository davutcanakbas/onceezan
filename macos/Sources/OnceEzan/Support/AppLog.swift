import Foundation
import OnceEzanCore
import os

/// A small log file beside the settings, for answering "what happened at the last ezan?".
nonisolated enum AppLog {
    private static let lock = OSAllocatedUnfairLock()
    private static let maximumBytes = 200_000

    static func write(_ message: String) {
        let now = Date.now
        // The Mac's own clock, so the lines can be compared with what the user saw.
        let clock = PlaceTime(zone: .current)
        let line = "\(clock.day(of: now).iso) \(clock.clock(now, seconds: true)) \(message)\n"
        lock.withLock {
            let url = AppPaths.log
            let files = FileManager.default
            try? files.createDirectory(at: AppPaths.directory, withIntermediateDirectories: true)
            if let size = try? files.attributesOfItem(atPath: url.path())[.size] as? Int, size > maximumBytes {
                // Keep one older file, like a rotating log.
                let older = url.appendingPathExtension("1")
                try? files.removeItem(at: older)
                try? files.moveItem(at: url, to: older)
            }
            if let handle = try? FileHandle(forWritingTo: url) {
                _ = try? handle.seekToEnd()
                try? handle.write(contentsOf: Data(line.utf8))
                try? handle.close()
            } else {
                try? Data(line.utf8).write(to: url)
            }
        }
    }
}
