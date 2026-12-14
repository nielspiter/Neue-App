import Foundation
import CoreLocation
import CoreMotion
import Observation

/// Automatische Fahrterkennung (Abo, Standard aus). Ablauf:
/// 1. Ruhe: nur „wesentliche Ortswechsel“ und Besuche (stromsparend, weckt die App auch nach dem Beenden).
/// 2. Aufgeweckt: für kurze Zeit genauer Standort plus Bewegungssensor. Fährt das Auto (im Auto und über 15 km/h), beginnt die Fahrt.
/// 3. Fahrt: genauer Standort im Hintergrund, bis drei Minuten Stillstand oder „nicht im Auto“. Danach zurück in die Ruhe.
/// Gespeichert wird nur die fertige Fahrt (Start, Ziel, Zeiten, km) als offene Fahrt im Eingang; die Standortpunkte nicht.
/// Für die Adresse von Start und Ziel fragt das iPhone Apples Kartendienst (CLGeocoder) mit genau diesen zwei Punkten.
@MainActor
@Observable
final class AutoTracker {
    enum Permission: Equatable, Sendable {
        case notAsked
        case always
        case whenInUse
        case denied
    }

    private enum Mode {
        case off
        case watching
        case probing(until: Double)
        case driving
    }

    private enum Keys {
        static let enabled = "wb.auto.on"
        static let access = "wb.auto.access"
        static let detector = "wb.auto.detector"
    }

    /// Wie lange nach dem Aufwachen genau gemessen wird, ob eine Fahrt beginnt (Sekunden).
    private static let probeSeconds: Double = 240

    /// Wunsch des Nutzers (Schalter in Mehr).
    private(set) var enabled: Bool
    /// Zuletzt bekannter Abo-Zugang (gespeichert, weil die App im Hintergrund ohne Bezahlseite startet).
    private(set) var hasAccess: Bool
    private(set) var permission: Permission = .notAsked
    private(set) var isDriving = false
    /// Zuletzt erkannte Fahrt (für den Hinweis in Mehr).
    private(set) var lastDetected: Date?

    /// Erkennung läuft wirklich.
    var isOn: Bool { enabled && hasAccess && (permission == .always || permission == .whenInUse) }

    private let store: LogbookStore
    private let defaults: UserDefaults
    private let manager = CLLocationManager()
    private let relay = LocationRelay()
    private let motion = CMMotionActivityManager()
    private let geocoder = CLGeocoder()
    @ObservationIgnored private var detector = DriveDetector()
    @ObservationIgnored private var mode: Mode = .off
    @ObservationIgnored private var ticker: Task<Void, Never>?
    @ObservationIgnored private var motionRunning = false
    @ObservationIgnored private var wantsEnable = false
    @ObservationIgnored private var lastSaved: Double = 0

    init(store: LogbookStore, defaults: UserDefaults = .standard) {
        self.store = store
        self.defaults = defaults
        self.enabled = defaults.bool(forKey: Keys.enabled)
        self.hasAccess = defaults.bool(forKey: Keys.access)
        if let data = defaults.data(forKey: Keys.detector),
           let saved = try? JSONDecoder().decode(DriveDetector.self, from: data) {
            detector = saved
        }
        relay.onLocations = { [weak self] points in self?.receive(points) }
        relay.onAuthorization = { [weak self] status in self?.authorizationChanged(status) }
        relay.onWake = { [weak self] in self?.wake() }
        manager.delegate = relay
        permission = Self.mapPermission(manager.authorizationStatus)
        refresh()
    }

    // MARK: Steuerung aus der Oberfläche

    func setEnabled(_ on: Bool) {
        enabled = on
        defaults.set(on, forKey: Keys.enabled)
        if !on { wantsEnable = false }
        refresh()
    }

    func setAccess(_ access: Bool) {
        guard access != hasAccess else { return }
        hasAccess = access
        defaults.set(access, forKey: Keys.access)
        refresh()
    }

    /// Nach dem Erklärschritt: Systemabfrage „Standort“ (Ziel „Immer“), danach Bewegung.
    func requestPermission() {
        wantsEnable = true
        switch permission {
        case .notAsked:
            manager.requestAlwaysAuthorization()
        case .whenInUse:
            // Fragt einmalig nach „Immer“; bis dahin erkennt die App Fahrten, solange sie läuft.
            manager.requestAlwaysAuthorization()
            completeEnable()
        case .always:
            completeEnable()
        case .denied:
            wantsEnable = false
        }
    }

    // MARK: Ablauf

    private func completeEnable() {
        wantsEnable = false
        setEnabled(true)
        askMotion()
    }

    private func authorizationChanged(_ status: CLAuthorizationStatus) {
        permission = Self.mapPermission(status)
        if wantsEnable {
            switch permission {
            case .always, .whenInUse: completeEnable()
            case .denied: wantsEnable = false
            case .notAsked: break
            }
        }
        refresh()
    }

    /// Bringt Standort und Bewegung in den passenden Zustand.
    private func refresh() {
        detector.settings.motionAvailable = Self.motionUsable
        guard isOn else {
            stopAll()
            return
        }
        guard case .off = mode else { return }
        if CLLocationManager.significantLocationChangeMonitoringAvailable() {
            manager.startMonitoringSignificantLocationChanges()
        }
        manager.startMonitoringVisits()
        mode = .watching
        // Lief beim letzten Beenden eine Fahrt, geht sie weiter; sonst kurz nachsehen, ob gerade gefahren wird.
        if detector.isDriving { startDriving() } else { startProbe() }
    }

    private func stopAll() {
        ticker?.cancel()
        ticker = nil
        manager.stopUpdatingLocation()
        manager.stopMonitoringSignificantLocationChanges()
        manager.stopMonitoringVisits()
        stopMotion()
        mode = .off
        isDriving = false
        // Ausgeschaltet: eine halbe Fahrt wird verworfen, mit ihr alle Punkte.
        detector = DriveDetector()
        detector.settings.motionAvailable = Self.motionUsable
        defaults.removeObject(forKey: Keys.detector)
    }

    /// Aufgeweckt (Ortswechsel, Besuch): kurz genau messen.
    private func wake() {
        guard isOn else { return }
        switch mode {
        case .watching: startProbe()
        case .probing: mode = .probing(until: Date().timeIntervalSince1970 + Self.probeSeconds)
        default: break
        }
    }

    private func startProbe() {
        mode = .probing(until: Date().timeIntervalSince1970 + Self.probeSeconds)
        startPreciseUpdates(distanceFilter: 10)
        startMotion()
        // Bewegungen der letzten Minuten nachholen (der Sensor zeichnet auch auf, während die App schläft).
        queryRecentMotion()
        startTicker()
    }

    private func startDriving() {
        mode = .driving
        isDriving = true
        startPreciseUpdates(distanceFilter: 5)
        startMotion()
        startTicker()
    }

    private func backToWatching() {
        manager.stopUpdatingLocation()
        stopMotion()
        ticker?.cancel()
        ticker = nil
        isDriving = false
        mode = isOn ? .watching : .off
    }

    private func startPreciseUpdates(distanceFilter: Double) {
        manager.desiredAccuracy = kCLLocationAccuracyBest
        manager.distanceFilter = distanceFilter
        manager.activityType = .automotiveNavigation
        manager.pausesLocationUpdatesAutomatically = false
        // Erlaubt durch UIBackgroundModes „location“ in project.yml.
        manager.allowsBackgroundLocationUpdates = true
        manager.startUpdatingLocation()
    }

    /// Zeitgeber alle 20 Sekunden: Fahrtende ohne neue Punkte, Ende der Probezeit.
    private func startTicker() {
        guard ticker == nil else { return }
        ticker = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(nanoseconds: 20_000_000_000)
                guard !Task.isCancelled else { return }
                self?.tick()
            }
        }
    }

    private func tick() {
        let now = Date().timeIntervalSince1970
        let wasDriving = detector.isDriving
        let drive = detector.check(now: now)
        if wasDriving && !detector.isDriving {
            // Fahrt zu Ende (zu kurze Fahrten kommen als `nil` und werden nur verworfen).
            finished(drive)
            return
        }
        switch mode {
        case .probing(let until) where now > until && !detector.isDriving:
            backToWatching()
        case .driving:
            persist(force: false, now: now)
        default:
            break
        }
    }

    private func receive(_ points: [GeoPoint]) {
        guard isOn else { return }
        if case .watching = mode {
            // Wesentlicher Ortswechsel: aufwachen und genau messen.
            startProbe()
        }
        for point in points { feed(.location(point)) }
    }

    private func feed(_ sample: DriveSample) {
        let wasDriving = detector.isDriving
        let ended = detector.feed(sample)
        if wasDriving && (ended != nil || !detector.isDriving) { finished(ended) }
        if detector.isDriving {
            if !inDrivingMode { startDriving() }
            persist(force: !wasDriving || ended != nil, now: sample.time)
        }
    }

    private var inDrivingMode: Bool {
        if case .driving = mode { return true }
        return false
    }

    /// Zustand sichern, damit eine Fahrt einen Neustart der App übersteht (nur Start, letzter Punkt, km).
    private func persist(force: Bool, now: Double) {
        guard force || now - lastSaved >= 30 else { return }
        lastSaved = now
        if let data = try? JSONEncoder().encode(detector) { defaults.set(data, forKey: Keys.detector) }
    }

    private func finished(_ drive: DetectedDrive?) {
        defaults.removeObject(forKey: Keys.detector)
        if !detector.isDriving { backToWatching() }
        guard let drive else { return }
        Task { await self.save(drive) }
    }

    /// Erkannte Fahrt als offene Fahrt in den Eingang, danach die Mitteilung (nicht, wenn gerade von Hand aufgezeichnet wird oder schon eingetragen).
    private func save(_ drive: DetectedDrive) async {
        let vehicleID = store.activeVehicleID
        guard store.running == nil,
              !AutoTripRules.overlaps(drive, trips: store.trips, vehicleID: vehicleID) else { return }
        let from = await address(drive.start)
        let to = await address(drive.end)
        let trip = AutoTripRules.trip(for: drive, vehicleID: vehicleID, from: from, to: to)
        guard store.add(trip) else { return }
        lastDetected = trip.end
        // Mitteilung „Fahrt erkannt“ mit Knöpfen Geschäftlich / Privat (abschaltbar unter Mehr).
        let suggested: Purpose = store.suggestion(for: trip).purpose
        await TripNotice.post(trip, suggested: suggested)
    }

    /// Adresse über Apples Kartendienst; gespeicherte Orte werden mit ihrem Namen eingesetzt (für die Vorschlagsregeln).
    private func address(_ point: GeoPoint) async -> String {
        let location = CLLocation(latitude: point.latitude, longitude: point.longitude)
        var text = ""
        if let mark = (try? await geocoder.reverseGeocodeLocation(location))?.first {
            let street = [mark.thoroughfare, mark.subThoroughfare].compactMap { $0 }.joined(separator: " ")
            text = [street, mark.locality ?? ""].filter { !$0.isEmpty }.joined(separator: ", ")
            if text.isEmpty { text = mark.name ?? "" }
        }
        if text.isEmpty { return AutoTripRules.coordinateText(point) }
        if let place = AutoTripRules.matchPlace(address: text, places: store.places) { return place.name }
        return text
    }

    // MARK: Bewegungssensor

    private static var motionUsable: Bool {
        guard CMMotionActivityManager.isActivityAvailable() else { return false }
        let status = CMMotionActivityManager.authorizationStatus()
        return status != .denied && status != .restricted
    }

    /// Löst die Abfrage „Bewegung & Fitness“ aus (einmal, nach dem Standort).
    private func askMotion() {
        guard CMMotionActivityManager.isActivityAvailable(),
              CMMotionActivityManager.authorizationStatus() == .notDetermined else { return }
        let now = Date()
        motion.queryActivityStarting(from: now.addingTimeInterval(-60), to: now, to: .main) { [weak self] _, _ in
            Task { @MainActor in self?.refresh() }
        }
    }

    private func startMotion() {
        guard Self.motionUsable, !motionRunning else { return }
        motionRunning = true
        motion.startActivityUpdates(to: .main) { [weak self] activity in
            guard let sample = AutoTracker.sample(activity) else { return }
            Task { @MainActor in self?.feed(sample) }
        }
    }

    private func stopMotion() {
        guard motionRunning else { return }
        motion.stopActivityUpdates()
        motionRunning = false
    }

    private func queryRecentMotion() {
        guard Self.motionUsable else { return }
        let now = Date()
        motion.queryActivityStarting(from: now.addingTimeInterval(-Self.probeSeconds), to: now, to: .main) { [weak self] activities, _ in
            let samples = (activities ?? []).compactMap { AutoTracker.sample($0) }
            Task { @MainActor in
                guard let self else { return }
                for sample in samples where !self.detector.isDriving { self.feed(sample) }
            }
        }
    }

    /// Bewegungsart als Probe; unsichere und unbekannte Meldungen zählen nicht.
    nonisolated private static func sample(_ activity: CMMotionActivity?) -> DriveSample? {
        guard let activity, !activity.unknown, activity.confidence != .low else { return nil }
        return .motion(time: activity.startDate.timeIntervalSince1970, automotive: activity.automotive)
    }

    private static func mapPermission(_ status: CLAuthorizationStatus) -> Permission {
        switch status {
        case .authorizedAlways: return .always
        case .authorizedWhenInUse: return .whenInUse
        case .notDetermined: return .notAsked
        case .denied, .restricted: return .denied
        @unknown default: return .denied
        }
    }
}

/// Empfänger der Standort-Meldungen (NSObject für das Delegate-Protokoll). Wandelt Punkte sofort in Werte um
/// und reicht sie an den Hauptthread weiter.
final class LocationRelay: NSObject, CLLocationManagerDelegate {
    var onLocations: (@MainActor ([GeoPoint]) -> Void)?
    var onAuthorization: (@MainActor (CLAuthorizationStatus) -> Void)?
    var onWake: (@MainActor () -> Void)?

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        let handler = onAuthorization
        Task { @MainActor in handler?(status) }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let points = locations.map {
            GeoPoint(latitude: $0.coordinate.latitude, longitude: $0.coordinate.longitude,
                     time: $0.timestamp.timeIntervalSince1970, accuracy: $0.horizontalAccuracy, speed: $0.speed)
        }
        let handler = onLocations
        Task { @MainActor in handler?(points) }
    }

    func locationManager(_ manager: CLLocationManager, didVisit visit: CLVisit) {
        let handler = onWake
        Task { @MainActor in handler?() }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Kein Standort (z. B. im Tunnel): die Erkennung wartet auf den nächsten Punkt.
    }
}
