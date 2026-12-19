import Foundation
import CoreLocation
import Observation

/// Eine Hausrunde als Ziel während der Aufzeichnung (Bestzeit-Ich).
struct RouteTarget: Equatable {
    var id: UUID
    var name: String
    var sport: Sport
    var length: Double
    var shape: [GeoPoint]
    /// Spur der Bestzeit (Zeiten = Bewegungszeit).
    var best: [GeoPoint]
    var bestTime: TimeInterval
}

/// Ergebnis einer Aufzeichnung, bevor sie gespeichert wird.
struct Recording: Equatable {
    var sport: Sport
    var start: Date
    var points: [GeoPoint]
    var moving: TimeInterval
    var distance: Double
    var target: RouteTarget?
}

/// GPS-Aufzeichnung mit Auto-Pause. Standort nur während einer laufenden Einheit (auch im Hintergrund), nichts verlässt das Gerät.
@MainActor
@Observable
final class Recorder: NSObject, CLLocationManagerDelegate {
    enum Phase: Equatable { case idle, running, paused, autoPaused }

    private(set) var phase: Phase = .idle
    private(set) var sport: Sport = .run
    private(set) var points: [GeoPoint] = []
    private(set) var distance: Double = 0
    private(set) var startDate: Date?
    /// Ziel-Runde (vorgewählt oder unterwegs erkannt).
    private(set) var target: RouteTarget?
    private(set) var recognizedLive = false
    /// 0 = kein Signal … 3 = gut.
    private(set) var gpsQuality = 0
    private(set) var authorization: CLAuthorizationStatus = .notDetermined
    /// Sekundentakt für die Anzeige.
    private(set) var tick = Date()
    /// Abstand zum Bestzeit-Ich auch auf dem Sperrbildschirm zeigen (nur mit Plus, wie in der App).
    var liveShowsGap = false
    /// Erfundener Zwischenstand für Bildschirmfotos (keine Sperrbildschirm-Anzeige).
    private(set) var isDemo = false

    private var candidates: [RouteTarget] = []
    private var movingBefore: TimeInterval = 0
    private var resumedAt: Date?
    private var slowSince: Date?
    private var lastMatchCheck: Double = 0
    private var timer: Timer?
    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = 3
        manager.activityType = .fitness
        manager.pausesLocationUpdatesAutomatically = false
        authorization = manager.authorizationStatus
    }

    var isActive: Bool { phase != .idle }

    /// Bewegungszeit in Sekunden (ohne Pausen).
    var moving: TimeInterval {
        _ = tick
        if phase == .running, let resumedAt { return movingBefore + Date().timeIntervalSince(resumedAt) }
        return movingBefore
    }

    /// Abstand zur Bestzeit an der aktuellen Stelle (positiv = langsamer).
    var gap: TimeInterval? {
        guard let target, distance > 50 else { return nil }
        return RouteMatcher.gap(elapsed: moving, meters: distance, best: target.best)
    }

    func requestPermission() {
        if manager.authorizationStatus == .notDetermined { manager.requestWhenInUseAuthorization() }
    }

    /// Startet eine Einheit. `target` = auf einer Hausrunde gestartet; `candidates` = Runden zur Live-Erkennung.
    func start(sport: Sport, target: RouteTarget?, candidates: [RouteTarget]) {
        self.sport = sport
        self.target = target
        self.recognizedLive = false
        self.candidates = candidates.filter { $0.best.count > 1 }
        points = []
        distance = 0
        movingBefore = 0
        lastMatchCheck = 0
        startDate = Date()
        resumedAt = Date()
        slowSince = nil
        phase = .running
        requestPermission()
        if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
            manager.allowsBackgroundLocationUpdates = true
            manager.showsBackgroundLocationIndicator = true
        }
        manager.startUpdatingLocation()
        startTimer()
        isDemo = false
        LiveRun.sync(self)
    }

    func pause() {
        guard phase == .running || phase == .autoPaused else { return }
        if phase == .running, let resumedAt { movingBefore += Date().timeIntervalSince(resumedAt) }
        resumedAt = nil
        phase = .paused
        LiveRun.sync(self)
    }

    func resume() {
        guard phase == .paused || phase == .autoPaused else { return }
        resumedAt = Date()
        slowSince = nil
        phase = .running
        LiveRun.sync(self)
    }

    /// Beendet die Einheit und gibt sie zum Speichern zurück (nil, wenn zu kurz).
    func finish() -> Recording? {
        if phase == .running, let resumedAt { movingBefore += Date().timeIntervalSince(resumedAt) }
        let result = Recording(sport: sport, start: startDate ?? Date(), points: points, moving: movingBefore,
                               distance: distance, target: target)
        stopAll()
        return result.distance >= 50 && result.points.count > 1 ? result : nil
    }

    func discard() { stopAll() }

    private func stopAll() {
        manager.stopUpdatingLocation()
        if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
            manager.allowsBackgroundLocationUpdates = false
        }
        timer?.invalidate()
        timer = nil
        phase = .idle
        resumedAt = nil
        target = nil
        candidates = []
        points = []
        distance = 0
        movingBefore = 0
        isDemo = false
        LiveRun.end()
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.tick = Date() }
        }
    }

    // MARK: Standort

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            self.authorization = status
            if self.isActive, status == .authorizedWhenInUse || status == .authorizedAlways {
                self.manager.allowsBackgroundLocationUpdates = true
                self.manager.showsBackgroundLocationIndicator = true
                self.manager.startUpdatingLocation()
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let fixes = locations.map { Fix(lat: $0.coordinate.latitude, lon: $0.coordinate.longitude, alt: $0.verticalAccuracy >= 0 ? $0.altitude : nil,
                                        accuracy: $0.horizontalAccuracy, speed: $0.speed, time: $0.timestamp) }
        Task { @MainActor in self.handle(fixes) }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in self.gpsQuality = 0 }
    }

    struct Fix {
        var lat: Double
        var lon: Double
        var alt: Double?
        var accuracy: Double
        var speed: Double
        var time: Date
    }

    func handle(_ fixes: [Fix]) {
        for fix in fixes {
            gpsQuality = fix.accuracy < 0 ? 0 : (fix.accuracy <= 10 ? 3 : (fix.accuracy <= 25 ? 2 : 1))
            guard fix.accuracy >= 0, fix.accuracy <= 40 else { continue }
            autoPause(speed: fix.speed, at: fix.time)
            guard phase == .running else { continue }
            let p = GeoPoint(lat: fix.lat, lon: fix.lon, time: moving, altitude: fix.alt)
            if let last = points.last {
                let d = last.distance(to: p)
                guard d >= 3 else { continue }
                // Sprünge (> 60 m/s) verwerfen.
                if p.time > last.time, d / (p.time - last.time) > 60 { continue }
                distance += d
            }
            points.append(p)
        }
        detectRoute()
        if isActive { LiveRun.sync(self) }
    }

    private func autoPause(speed: Double, at time: Date) {
        guard speed >= 0 else { return }
        let slow = speed < sport.autoPauseSpeed
        switch phase {
        case .running:
            if slow {
                if slowSince == nil { slowSince = time }
                if let since = slowSince, time.timeIntervalSince(since) >= 6 {
                    if let resumedAt { movingBefore += max(0, since.timeIntervalSince(resumedAt)) }
                    resumedAt = nil
                    phase = .autoPaused
                }
            } else {
                slowSince = nil
            }
        case .autoPaused:
            if !slow {
                resumedAt = Date()
                slowSince = nil
                phase = .running
            }
        default:
            break
        }
    }

    /// Live-Erkennung: höchstens alle 200 m prüfen, nur bis eine Runde passt.
    private func detectRoute() {
        guard target == nil, !candidates.isEmpty, distance >= 400, distance - lastMatchCheck >= 200 else { return }
        lastMatchCheck = distance
        if let hit = candidates.first(where: { $0.sport == sport && RouteBook.liveMatch(sofar: points, shape: $0.shape) }) {
            target = hit
            recognizedLive = true
        }
    }

    // MARK: Beispiel für Bildschirmfotos

    /// Zeigt einen erfundenen Zwischenstand (nur `-shotOpen record` in der CI).
    func showDemo(target: RouteTarget, sofar: [GeoPoint]) {
        sport = .run
        self.target = target
        recognizedLive = true
        points = sofar
        distance = RouteMath.length(sofar)
        movingBefore = (sofar.last?.time ?? 0)
        startDate = Date().addingTimeInterval(-movingBefore - 60)
        // Läuft scheinbar, steht aber still (ohne Takt und ohne GPS).
        resumedAt = nil
        gpsQuality = 3
        isDemo = true
        phase = .running
    }
}
