import CoreLocation

/// Asks macOS for the Mac's location once. Used only to pick the nearest district.
final class LocationFinder: NSObject, CLLocationManagerDelegate {
    private let manager = CLLocationManager()
    private var waiting: CheckedContinuation<LocationAnswer, Never>?
    private var timeout: Task<Void, Never>?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    /// Waits up to twenty seconds, including the time the user takes to answer the permission dialog.
    func locate() async -> LocationAnswer {
        finish(.unavailable)
        return await withCheckedContinuation { continuation in
            waiting = continuation
            timeout = Task { [weak self] in
                try? await Task.sleep(for: .seconds(20))
                if !Task.isCancelled {
                    self?.finish(.unavailable)
                }
            }
            proceed(with: manager.authorizationStatus)
        }
    }

    private func proceed(with status: CLAuthorizationStatus) {
        guard waiting != nil else { return }
        switch status {
        case .notDetermined:
            manager.requestWhenInUseAuthorization()
        case .denied, .restricted:
            finish(.denied)
        default:
            manager.requestLocation()
        }
    }

    private func finish(_ answer: LocationAnswer) {
        timeout?.cancel()
        timeout = nil
        waiting?.resume(returning: answer)
        waiting = nil
    }

    // Core Location calls these from its own context; each hops back to the main actor.

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            if status != .notDetermined {
                self.proceed(with: status)
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let coordinate = locations.last?.coordinate else { return }
        let answer = LocationAnswer.found(latitude: coordinate.latitude, longitude: coordinate.longitude)
        Task { @MainActor in
            self.finish(answer)
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        let isDenied = (error as? CLError)?.code == .denied
        Task { @MainActor in
            self.finish(isDenied ? .denied : .unavailable)
        }
    }
}
