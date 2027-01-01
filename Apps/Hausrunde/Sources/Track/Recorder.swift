import Foundation
import CoreLocation
import Observation

/// Eine Hausrunde als Ziel während der Aufzeichnung (Bestzeit-Ich).
struct RouteTarget: Equatable, Codable {
    var id: UUID
    var name: String
    var sport: Sport
    var length: Double
    var shape: [GeoPoint]
    /// Spur der Bestzeit (Zeiten = Bewegungszeit).
    var best: [GeoPoint]
    var bestTime: TimeInterval
    /// Die Bestzeit ist nur nach eigener Angabe die ganze Runde (`Activity.ownWhole`): Ihre Strecke passt nicht Meter für Meter.
    var bestIsClaimed: Bool?
}

/// Ergebnis einer Aufzeichnung, bevor sie gespeichert wird.
struct Recording: Equatable, Codable {
    var sport: Sport
    var start: Date
    var points: [GeoPoint]
    var moving: TimeInterval
    var distance: Double
    var target: RouteTarget?
    /// Als die Uhr zuletzt stehen blieb oder die Einheit endete. Fehlt in Sicherungen aus älteren Fassungen.
    var ended: Date? = nil
}

/// GPS-Aufzeichnung mit Auto-Pause. Standort nur während einer laufenden Einheit (auch im Hintergrund), nichts verlässt das Gerät.
@MainActor
@Observable
final class Recorder: NSObject, CLLocationManagerDelegate {
    enum Phase: Equatable { case idle, running, paused, autoPaused }
    /// Standort-Freigabe aus Sicht der Aufzeichnung.
    enum Access: Equatable { case ready, ask, denied, reduced }

    private(set) var phase: Phase = .idle
    private(set) var sport: Sport = .run
    private(set) var points: [GeoPoint] = []
    private(set) var distance: Double = 0
    private(set) var startDate: Date?
    /// Ziel-Runde (vorgewählt oder unterwegs erkannt).
    private(set) var target: RouteTarget?
    /// Das Bestzeit-Ich auf der Ziel-Runde; nil ohne Runde oder wenn die Bestzeit nur angegeben ist.
    private var rival: Rival?
    private(set) var recognizedLive = false
    /// 0 = kein Signal … 3 = gut.
    private(set) var gpsQuality = 0
    private(set) var authorization: CLAuthorizationStatus = .notDetermined
    private(set) var reducedAccuracy = false
    /// Sekundentakt für die Anzeige.
    private(set) var tick = Date()
    /// Abstand zum Bestzeit-Ich auch auf dem Sperrbildschirm zeigen (nur mit Plus, wie in der App).
    var liveShowsGap = false
    /// Erfundener Zwischenstand für Bildschirmfotos (keine Sperrbildschirm-Anzeige).
    private(set) var isDemo = false

    private var candidates: [RouteTarget] = []
    private var movingBefore: TimeInterval = 0
    private var resumedAt: Date?
    /// Seit wann die Uhr steht: Wer pausiert und erst später „Beenden“ hält, war da schon fertig.
    private var stoppedAt: Date?
    private var slowSince: Date?
    private var lastMatchCheck: Double = 0
    private var timer: Timer?
    private let manager = CLLocationManager()
    /// Uhr und Freigabe lassen sich in Tests vorgeben.
    @ObservationIgnored var now: () -> Date = { Date() }
    @ObservationIgnored var forcedAccess: Access?
    /// Einheit wartet auf die Antwort zur Standort-Freigabe; erst danach läuft die Uhr.
    private var waitsForPermission = false
    /// Nach Pause oder Fortsetzen: Der nächste Punkt beginnt einen neuen Abschnitt, der Weg dorthin zählt nicht (N1).
    private var startsNewPiece = false
    /// Orte der letzten Sekunden, um das Tempo zu bestimmen, wenn iOS keins liefert (N3).
    private var recent: [Fix] = []
    private var draftAt = Date.distantPast
    private var draftMeters = 0.0

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyBest
        // Alle Punkte annehmen: Mit einem Mindestabstand meldet iOS im Stand nichts, und die Auto-Pause greift nie.
        manager.distanceFilter = kCLDistanceFilterNone
        manager.activityType = .fitness
        manager.pausesLocationUpdatesAutomatically = false
        authorization = manager.authorizationStatus
        reducedAccuracy = manager.accuracyAuthorization == .reducedAccuracy
    }

    /// Ohne genauen Standort gibt es keine Strecke: Dann startet auch keine Uhr.
    var access: Access {
        if let forcedAccess { return forcedAccess }
        switch authorization {
        case .notDetermined: return .ask
        case .denied, .restricted: return .denied
        default: return reducedAccuracy ? .reduced : .ready
        }
    }
    var isBlocked: Bool { access == .denied || access == .reduced }

    var isActive: Bool { phase != .idle }

    /// Bewegungszeit in Sekunden (ohne Pausen).
    var moving: TimeInterval {
        _ = tick
        return moving(at: now())
    }

    private func moving(at date: Date) -> TimeInterval {
        guard phase == .running, let resumedAt else { return movingBefore }
        return movingBefore + max(0, date.timeIntervalSince(resumedAt))
    }

    /// Abstand zur Bestzeit an der aktuellen Stelle (positiv = langsamer).
    var gap: TimeInterval? {
        guard let target, distance > Rival.settling else { return nil }
        if target.bestIsClaimed == true { return byPlace?.gap }
        return rival?.gap(elapsed: moving)
    }

    /// Kein Abstand möglich: Das GPS kam spät, und der Startort ist nicht sicher (wie „Ohne Vergleich“ in der Auswertung).
    var isUnsure: Bool { rival?.isUnsure == true }

    /// Vergleich nach Ort, wenn die Bestzeit nur angegeben ist.
    private var byPlace: (gap: TimeInterval, behind: Double)? {
        guard let target, let here = points.last else { return nil }
        return RouteMatcher.gapByPlace(elapsed: moving, meters: distance, at: here, best: target.best)
    }

    /// So viele Meter weit ist das Bestzeit-Ich, gezählt wie der eigene Weg.
    var bestDistance: Double {
        guard let target else { return 0 }
        guard target.bestIsClaimed == true else { return max(0, distance + (rival?.lead(elapsed: moving) ?? 0)) }
        let reached = RouteBook.distance(at: moving, in: target.best)
        guard let here = byPlace else { return reached }
        return max(0, distance + reached - here.behind)
    }

    /// Neue Ziel-Runde: Der bisherige Weg läuft noch einmal auf ihr mit.
    private func follow() {
        rival = target.flatMap { $0.bestIsClaimed == true ? nil : Rival(best: $0.best, total: $0.bestTime, points: points) }
    }

    func requestPermission() {
        if manager.authorizationStatus == .notDetermined { manager.requestWhenInUseAuthorization() }
    }

    /// Startet eine Einheit. `target` = auf einer Hausrunde gestartet; `candidates` = Runden zur Live-Erkennung.
    /// Ohne nutzbare Freigabe startet nichts (`false`); die Ansicht zeigt dann den Weg zu den Einstellungen.
    @discardableResult
    func start(sport: Sport, target: RouteTarget?, candidates: [RouteTarget]) -> Bool {
        guard !isBlocked else { return false }
        self.sport = sport
        points = []
        self.target = target
        follow()
        self.recognizedLive = false
        self.candidates = candidates.filter { $0.best.count > 1 }
        distance = 0
        movingBefore = 0
        lastMatchCheck = 0
        startsNewPiece = false
        recent = []
        startDate = now()
        slowSince = nil
        waitsForPermission = access == .ask
        resumedAt = waitsForPermission ? nil : now()
        phase = waitsForPermission ? .paused : .running
        RunDraft.clear()
        begin()
        return true
    }

    /// Setzt eine unterbrochene Einheit fort (App war beendet). Die Zeit dazwischen zählt nicht.
    @discardableResult
    func resume(from draft: Recording, candidates: [RouteTarget]) -> Bool {
        guard !isBlocked else { return false }
        sport = draft.sport
        points = draft.points
        target = draft.target
        follow()
        recognizedLive = draft.target != nil
        self.candidates = candidates.filter { $0.best.count > 1 }
        distance = draft.distance
        movingBefore = draft.moving
        lastMatchCheck = draft.distance
        startDate = draft.start
        slowSince = nil
        startsNewPiece = !draft.points.isEmpty
        recent = []
        waitsForPermission = access == .ask
        resumedAt = waitsForPermission ? nil : now()
        phase = waitsForPermission ? .paused : .running
        begin()
        return true
    }

    private func begin() {
        draftAt = now()
        draftMeters = distance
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
        if resumedAt != nil { stoppedAt = now() }
        movingBefore = moving(at: now())
        resumedAt = nil
        phase = .paused
        saveDraft()
        LiveRun.sync(self)
    }

    func resume() {
        guard phase == .paused || phase == .autoPaused, !waitsForPermission, !isBlocked else { return }
        if phase == .paused, !points.isEmpty { startsNewPiece = true }
        resumedAt = now()
        stoppedAt = nil
        slowSince = nil
        recent = []
        phase = .running
        LiveRun.sync(self)
    }

    /// Beendet die Einheit und gibt sie zum Speichern zurück (nil, wenn zu kurz).
    func finish() -> Recording? {
        let result = snapshot
        stopAll()
        guard result.distance >= 50, result.points.count > 1 else {
            RunDraft.clear()
            return nil
        }
        // Bleibt gesichert, bis in der Auswertung „Speichern“ oder „Verwerfen“ getippt wurde.
        RunDraft.save(result)
        return result
    }

    func discard() {
        stopAll()
        RunDraft.clear()
    }

    private var snapshot: Recording {
        Recording(sport: sport, start: startDate ?? now(), points: points, moving: moving(at: now()), distance: distance, target: target,
                  ended: phase == .running ? now() : stoppedAt)
    }

    /// Zwischenstand gegen Absturz, leeren Akku und Beenden durch iOS: alle 50 m oder 10 s, bei langen Einheiten seltener.
    private func saveDraft(force: Bool = true) {
        guard isActive, !isDemo, points.count > 1 else { return }
        let pause = points.count > 2000 ? 30.0 : 10.0
        let due = now().timeIntervalSince(draftAt) >= pause || (points.count <= 2000 && distance - draftMeters >= 50)
        guard force || due else { return }
        draftAt = now()
        draftMeters = distance
        RunDraft.save(snapshot)
    }

    private func stopAll() {
        manager.stopUpdatingLocation()
        if manager.authorizationStatus == .authorizedWhenInUse || manager.authorizationStatus == .authorizedAlways {
            manager.allowsBackgroundLocationUpdates = false
        }
        timer?.invalidate()
        timer = nil
        phase = .idle
        resumedAt = nil
        stoppedAt = nil
        target = nil
        rival = nil
        candidates = []
        points = []
        distance = 0
        movingBefore = 0
        isDemo = false
        waitsForPermission = false
        startsNewPiece = false
        recent = []
        LiveRun.end()
    }

    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in self?.onTick() }
        }
    }

    /// Sekundentakt: Steht die Person seit 6 s, pausiert die Uhr auch dann, wenn iOS keine neuen Punkte liefert.
    func onTick() {
        tick = now()
        guard phase == .running, let since = slowSince, now().timeIntervalSince(since) >= 6 else { return }
        stopClock(at: since)
        phase = .autoPaused
        saveDraft()
        LiveRun.sync(self)
    }

    /// Uhr bis zum Stillstand zurückrechnen.
    private func stopClock(at time: Date) {
        movingBefore = moving(at: time)
        resumedAt = nil
        stoppedAt = time
        slowSince = nil
    }

    // MARK: Standort

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        let reduced = manager.accuracyAuthorization == .reducedAccuracy
        Task { @MainActor in
            self.authorization = status
            self.reducedAccuracy = reduced
            self.accessChanged()
            if self.waitsForPermission, self.access == .ready {
                self.waitsForPermission = false
                if self.points.isEmpty { self.startDate = self.now() }
                self.resume()
            }
            if self.isActive, status == .authorizedWhenInUse || status == .authorizedAlways {
                self.manager.allowsBackgroundLocationUpdates = true
                self.manager.showsBackgroundLocationIndicator = true
                self.manager.startUpdatingLocation()
            }
        }
    }

    /// Freigabe unterwegs entzogen: Ohne Strecke darf auch die Uhr nicht weiterlaufen. Die Einheit bleibt gesichert (N2).
    func accessChanged() {
        guard isActive, isBlocked else { return }
        pause()
        saveDraft()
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
            // Alte, zwischengespeicherte Orte von vor dem Start verwerfen.
            if points.isEmpty, let startDate, fix.time < startDate.addingTimeInterval(-2) { continue }
            // Ebenso nach Pause oder Unterbrechung: Ein alter Ort begänne den neuen Abschnitt, und der Weg dazwischen zählte mit.
            if startsNewPiece, let resumedAt, fix.time < resumedAt.addingTimeInterval(-2) { continue }
            let pausedBefore = phase == .autoPaused
            autoPause(speed: speed(of: fix), at: fix.time)
            guard phase == .running else { continue }
            var p = GeoPoint(lat: fix.lat, lon: fix.lon, time: max(points.last?.time ?? 0, moving(at: fix.time)), altitude: fix.alt)
            if let last = points.last {
                let d = last.distance(to: p)
                // Während der Auto-Pause weggegangen (z. B. geschoben): Dieser Weg wurde nicht gemessen.
                if startsNewPiece || (pausedBefore && d > 30) {
                    startsNewPiece = false
                    p.gap = true
                    add(p)
                    continue
                }
                guard d >= 3 else { continue }
                // Sprünge (> 60 m/s) verwerfen.
                if p.time > last.time, d / (p.time - last.time) > 60 { continue }
                distance += d
            }
            add(p)
        }
        detectRoute()
        saveDraft(force: false)
        if isActive { LiveRun.sync(self) }
    }

    private func add(_ p: GeoPoint) {
        points.append(p)
        rival?.advance(to: p)
    }

    /// Tempo dieses Orts; liefert iOS keins (negativ), aus Weg und Zeit der letzten 6 s. `nil` = noch nicht bestimmbar.
    private func speed(of fix: Fix) -> (value: Double, since: Date)? {
        recent.append(fix)
        while recent.count > 1, fix.time.timeIntervalSince(recent[1].time) >= 6 { recent.removeFirst() }
        if fix.speed >= 0 { return (fix.speed, fix.time) }
        guard let first = recent.first, fix.time.timeIntervalSince(first.time) >= 5 else { return nil }
        let way = GeoPoint(lat: first.lat, lon: first.lon).distance(to: GeoPoint(lat: fix.lat, lon: fix.lon))
        return (way / fix.time.timeIntervalSince(first.time), first.time)
    }

    private func autoPause(speed: (value: Double, since: Date)?, at time: Date) {
        guard let speed else { return }
        let slow = speed.value < sport.autoPauseSpeed
        switch phase {
        case .running:
            if slow {
                // Nie vor dem letzten Weiterlaufen beginnen.
                if slowSince == nil { slowSince = max(speed.since, resumedAt ?? speed.since) }
                if let since = slowSince, time.timeIntervalSince(since) >= 6 {
                    stopClock(at: since)
                    phase = .autoPaused
                }
            } else {
                // Weiter nach einer Lücke ohne Punkte: Der Stillstand davor zählt nicht als Laufzeit.
                if let since = slowSince, time.timeIntervalSince(since) >= 6 {
                    stopClock(at: since)
                    resumedAt = time
                }
                slowSince = nil
            }
        case .autoPaused:
            if !slow {
                resumedAt = time
                slowSince = nil
                phase = .running
            }
        default:
            break
        }
    }

    /// Live-Erkennung: höchstens alle 200 m prüfen, nur bis eine Runde passt.
    private func detectRoute() {
        guard distance >= 400, distance - lastMatchCheck >= 200 else { return }
        lastMatchCheck = distance
        // Vorgewählte Runde nicht gelaufen: kein Abstand zu einer Strecke, auf der die Person gar nicht ist.
        if let t = target, !recognizedLive, !RouteBook.liveMatch(sofar: points, shape: t.shape) {
            target = nil
            rival = nil
        }
        guard target == nil else { return }
        if let hit = candidates.first(where: { $0.sport == sport && RouteBook.liveMatch(sofar: points, shape: $0.shape) }) {
            target = hit
            recognizedLive = true
            follow()
        }
    }

    // MARK: Beispiel für Bildschirmfotos

    /// Zeigt einen erfundenen Zwischenstand (nur `-shotOpen record` in der CI).
    func showDemo(target: RouteTarget, sofar: [GeoPoint], phase shown: Phase = .running) {
        sport = .run
        points = sofar
        self.target = target
        follow()
        recognizedLive = true
        distance = RouteMath.length(sofar)
        movingBefore = (sofar.last?.time ?? 0)
        startDate = Date().addingTimeInterval(-movingBefore - 60)
        // Läuft scheinbar, steht aber still (ohne Takt und ohne GPS).
        resumedAt = nil
        gpsQuality = 3
        isDemo = true
        phase = shown
    }
}
