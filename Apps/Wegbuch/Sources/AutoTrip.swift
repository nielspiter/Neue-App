import Foundation

// Automatische Fahrterkennung: reine Regeln ohne CoreLocation/CoreMotion, damit sie in den Tests laufen.
// Der Dienst `AutoTracker` übersetzt Standort- und Bewegungsmeldungen in diese Proben.
// Gespeichert wird nur, was eine Fahrt braucht (Start, Ziel, km); die einzelnen Standortpunkte nie.

/// Ein Standortpunkt (Grad, Meter, Meter pro Sekunde; Zeit in Sekunden seit 1970).
struct GeoPoint: Codable, Equatable, Sendable {
    var latitude: Double
    var longitude: Double
    var time: Double
    /// Genauigkeit in Metern (negativ = ungültig).
    var accuracy: Double
    /// Geschwindigkeit in m/s (negativ = unbekannt).
    var speed: Double = -1

    /// Abstand in Metern (Großkreis, Erdradius 6 371 km).
    func meters(to other: GeoPoint) -> Double {
        let r = 6_371_000.0
        let p1 = latitude * .pi / 180
        let p2 = other.latitude * .pi / 180
        let dp = (other.latitude - latitude) * .pi / 180
        let dl = (other.longitude - longitude) * .pi / 180
        let a = sin(dp / 2) * sin(dp / 2) + cos(p1) * cos(p2) * sin(dl / 2) * sin(dl / 2)
        return 2 * r * atan2(sqrt(a), sqrt(max(0, 1 - a)))
    }
}

/// Eine Probe für die Erkennung.
enum DriveSample: Equatable, Sendable {
    /// Bewegungsart laut Bewegungssensor: im Auto oder nicht (gehen, Rad, stehen ohne Auto).
    case motion(time: Double, automotive: Bool)
    case location(GeoPoint)

    var time: Double {
        switch self {
        case .motion(let time, _): return time
        case .location(let point): return point.time
        }
    }
}

/// Eine erkannte Fahrt: nur Anfang, Ende und Kilometer.
struct DetectedDrive: Codable, Equatable, Sendable {
    var start: GeoPoint
    var end: GeoPoint
    var meters: Double
    // Später dazugekommen, dürfen in gespeicherten Zuständen fehlen.
    /// Davon ohne Empfang: Luftlinie zwischen den Punkten vor und nach der Lücke (z. B. Tunnel), schon in `meters` enthalten.
    var bridgedMeters: Double?
    /// Luftlinie vom Ende der Fahrt davor bis zum Beginn dieser; nicht in `meters` enthalten.
    var unseenMeters: Double?

    var km: Double { meters / 1000 }
    var startTime: Double { start.time }
    var endTime: Double { end.time }
}

/// Erkennung von Fahrtbeginn und Fahrtende aus einer Folge von Proben. Wertetyp, damit er gespeichert
/// und nach einem Neustart der App fortgesetzt werden kann.
struct DriveDetector: Codable, Equatable, Sendable {
    struct Settings: Codable, Equatable, Sendable {
        /// Ab dieser Geschwindigkeit beginnt eine Fahrt (15 km/h).
        var startSpeed: Double = 15 / 3.6
        /// Darunter gilt das Auto als stehend (6 km/h).
        var movingSpeed: Double = 6 / 3.6
        /// So lange Stillstand oder „nicht im Auto“ beendet die Fahrt (3 Minuten).
        var stopAfter: Double = 180
        /// Punkte mit schlechterer Genauigkeit zählen nicht (Meter).
        var maxAccuracy: Double = 65
        /// Sprünge schneller als das sind Messfehler (250 km/h).
        var maxSpeed: Double = 250 / 3.6
        /// Kürzere Fahrten werden verworfen (Meter).
        var minMeters: Double = 500
        /// Ohne Bewegungssensor (verweigert oder nicht vorhanden) reicht die Geschwindigkeit.
        var motionAvailable = true
        /// So lange wartet eine laufende Fahrt, solange das Auto nicht verlassen wurde (Stau) oder mitten in schneller Fahrt
        /// der Empfang abreißt (Tunnel). `nil` = nur `stopAfter` (Zustände von vor dieser Regel).
        var waitInCar: Double?
    }

    /// Wartezeit im Auto, mit der die App arbeitet (15 Minuten).
    static let waitInCar: Double = 15 * 60
    /// Ab dieser Geschwindigkeit gilt „kein Punkt mehr“ als fehlender Empfang und nicht als Parken (30 km/h).
    static let fastSpeed: Double = 30 / 3.6
    /// Ab hier gilt ein Stück zwischen zwei Punkten als „ohne Empfang“ (Sekunden, Meter).
    static let bridgeSeconds: Double = 60
    static let bridgeMeters: Double = 1_000

    var settings = Settings()

    /// Letzte bekannte Bewegungsart (`nil` = noch keine Meldung).
    private(set) var automotive: Bool?
    /// Zuletzt „im Auto“ (letzte solche Meldung oder der Wechsel weg davon).
    private(set) var lastAutomotiveTime: Double?
    /// Letzter guter Punkt vor einer Fahrt (für Startort und Geschwindigkeit ohne Messwert).
    private(set) var idlePoint: GeoPoint?
    /// Laufende Fahrt.
    private(set) var current: DetectedDrive?
    /// Letzter Punkt, an dem sich das Auto noch bewegt hat.
    private(set) var lastMoving: GeoPoint?
    /// Strecke bis zu diesem Punkt (was danach kommt, zählt nicht zur Fahrt).
    private(set) var movingMeters: Double = 0
    /// Ende der letzten Fahrt, nur im Arbeitsspeicher der laufenden App (für `DetectedDrive.unseenMeters`).
    private(set) var lastEnd: GeoPoint?

    init(settings: Settings = Settings()) {
        self.settings = settings
    }

    var isDriving: Bool { current != nil }

    /// Probe verarbeiten. Gibt eine beendete Fahrt zurück, wenn diese Probe sie abschließt.
    mutating func feed(_ sample: DriveSample) -> DetectedDrive? {
        let ended = check(now: sample.time)
        switch sample {
        case .motion(let time, let isAutomotive):
            // Der Sensor meldet nur Wechsel: „im Auto“ gilt bis zur ersten anderen Meldung, ab da läuft der Nachlauf.
            if isAutomotive || automotive == true { lastAutomotiveTime = time }
            automotive = isAutomotive
        case .location(let point):
            handle(point)
        }
        return ended
    }

    /// Ende prüfen ohne neue Probe (Zeitgeber, Aufwachen der App).
    mutating func check(now: Double) -> DetectedDrive? {
        guard let moving = lastMoving else { return nil }
        // Stillstand oder „nicht im Auto“: in beiden Fällen gibt es keinen neuen Bewegungspunkt mehr
        // (Bewegung zählt nur „im Auto“), also endet die Fahrt drei Minuten nach dem letzten; im Stau und im Tunnel später.
        guard let drive = current, now - moving.time >= patience(moving, latest: drive.end) else { return nil }
        return finish()
    }

    /// Wie lange nach dem letzten Bewegungspunkt die Fahrt noch weitergehen darf.
    private func patience(_ moving: GeoPoint, latest: GeoPoint) -> Double {
        guard let wait = settings.waitInCar, wait > settings.stopAfter else { return settings.stopAfter }
        if settings.motionAvailable { return automotive == true ? wait : settings.stopAfter }
        // Ohne Sensor: Riss der Empfang in schneller Fahrt ab, ist das ein Tunnel und kein Parkplatz.
        return latest.time <= moving.time && moving.speed >= Self.fastSpeed ? wait : settings.stopAfter
    }

    /// Fahrt sofort beenden (z. B. Erkennung ausgeschaltet). Zu kurze Fahrten ergeben `nil`.
    mutating func finish() -> DetectedDrive? {
        guard var drive = current else { return nil }
        if let moving = lastMoving {
            drive.end = moving
            drive.meters = movingMeters
        }
        current = nil
        lastMoving = nil
        movingMeters = 0
        idlePoint = nil
        guard drive.meters >= settings.minMeters else { return nil }
        lastEnd = drive.end
        return drive
    }

    /// Gilt die Bewegungsart als „im Auto“ (mit Nachlauf, weil der Sensor kurz aussetzen kann)?
    private func inCar(at time: Double) -> Bool {
        if !settings.motionAvailable { return true }
        if automotive == true { return true }
        guard let last = lastAutomotiveTime else { return false }
        return time - last < settings.stopAfter
    }

    private mutating func handle(_ point: GeoPoint) {
        guard point.accuracy >= 0, point.accuracy <= settings.maxAccuracy else { return }
        if var drive = current {
            let previous = drive.end
            let dt = point.time - previous.time
            guard dt > 0 else { return }
            let step = previous.meters(to: point)
            // Ausreißer (Sprung schneller als erlaubt) verwerfen.
            guard step / dt <= settings.maxSpeed else { return }
            let speed = point.speed >= 0 ? point.speed : step / dt
            // Im Stand springt der Punkt im Rahmen der Genauigkeit hin und her: das sind keine Kilometer.
            if speed < settings.movingSpeed && step < max(point.accuracy, 10) { return }
            drive.meters += step
            // Tunnel oder Funkloch: Die Luftlinie ist das Wenigste, was gefahren wurde. Sie zählt mit und wird vermerkt.
            if dt > Self.bridgeSeconds && step >= Self.bridgeMeters { drive.bridgedMeters = (drive.bridgedMeters ?? 0) + step }
            drive.end = point
            current = drive
            // Meldet der Sensor in voller Fahrt kurz etwas anderes, zählt das Tempo: Mit über 30 km/h geht niemand zu Fuß.
            if speed >= settings.movingSpeed && (inCar(at: point.time) || speed >= Self.fastSpeed) {
                lastMoving = point
                movingMeters = drive.meters
            }
            return
        }
        // Noch keine Fahrt: Beginn bei „im Auto“ und mehr als 15 km/h.
        var speed = point.speed
        if speed < 0, let before = idlePoint, point.time > before.time {
            speed = before.meters(to: point) / (point.time - before.time)
        }
        if speed >= settings.startSpeed && speed <= settings.maxSpeed && inCar(at: point.time) {
            // Startort: der letzte gute Punkt davor, wenn er höchstens zwei Minuten zurückliegt.
            var start = point
            var meters = 0.0
            if let before = idlePoint, point.time - before.time <= 120, point.time > before.time {
                let step = before.meters(to: point)
                if step / (point.time - before.time) <= settings.maxSpeed {
                    start = before
                    meters = step
                }
            }
            var drive = DetectedDrive(start: start, end: point, meters: meters)
            if let last = lastEnd {
                let apart = last.meters(to: start)
                if apart >= Self.bridgeMeters { drive.unseenMeters = apart }
            }
            lastEnd = nil
            current = drive
            lastMoving = point
            movingMeters = meters
            idlePoint = nil
        } else {
            idlePoint = point
        }
    }
}

/// Regeln rund um erkannte Fahrten (Eingang, Orte, Doppelte).
enum AutoTripRules {
    /// Steht diese erkannte Fahrt schon im Buch (App nach dem Schreiben beendet)? Auch gelöschte zählen, sonst käme sie wieder.
    static func isSaved(_ drive: DetectedDrive, trips: [Trip]) -> Bool {
        trips.contains { $0.origin == .automatic && abs($0.startTime - drive.startTime) <= 1 }
    }

    /// Überschneidet sich die erkannte Fahrt mit einer schon eingetragenen Fahrt desselben Fahrzeugs?
    static func overlaps(_ drive: DetectedDrive, trips: [Trip], vehicleID: String) -> Bool {
        trips.contains { trip in
            !trip.deleted && trip.vehicleID == vehicleID
                && trip.startTime < drive.endTime && drive.startTime < trip.endTime
        }
    }

    /// Gespeicherter Ort, der zur gefundenen Adresse passt (dann gilt der Name des Orts als Ziel, und die bestehenden
    /// Vorschlagsregeln greifen). Straße und Hausnummer müssen übereinstimmen, nicht nur ähnlich beginnen; nennen beide
    /// Seiten eine Stadt, muss auch sie passen. Ein Ort, zu dem nur eine Stadt gespeichert ist, trifft keine Straße.
    static func matchPlace(address: String, places: [Place]) -> Place? {
        let target = address.trimmed
        guard !target.isEmpty else { return nil }
        if let byName = places.first(where: { $0.name.trimmed.lowercased() == target.lowercased() }) { return byName }
        let found = parts(target)
        guard !found.street.isEmpty else { return nil }
        return places.first { place in
            let saved = parts(place.address)
            guard !saved.street.isEmpty else { return false }
            if saved.city.isEmpty {
                // Ohne Komma gespeichert („Industriestr. 5 Bielefeld“): Straße vorn, dahinter höchstens die Stadt.
                guard saved.street.starts(with: found.street) else { return false }
                let rest = Array(saved.street.dropFirst(found.street.count))
                return rest.isEmpty || found.city.isEmpty || !Set(rest).isDisjoint(with: found.city)
            }
            guard Set(saved.street) == Set(found.street) else { return false }
            return found.city.isEmpty || !Set(saved.city).isDisjoint(with: found.city)
        }
    }

    /// Adresse in Wörter zerlegt: Straße mit Hausnummer (vor dem ersten Komma) und Stadt (dahinter, ohne Postleitzahl).
    private static func parts(_ address: String) -> (street: [String], city: [String]) {
        let pieces = address.lowercased().split(separator: ",", maxSplits: 1).map(String.init)
        func words(_ text: String) -> [String] {
            text.replacingOccurrences(of: "straße", with: "str ")
                .replacingOccurrences(of: "strasse", with: "str ")
                .replacingOccurrences(of: "str.", with: "str ")
                .split(whereSeparator: { !$0.isLetter && !$0.isNumber })
                .map(String.init)
        }
        let street = pieces.first.map { words($0) } ?? []
        let city = pieces.count > 1 ? words(pieces[1]).filter { Int($0) == nil } : []
        return (street, city)
    }

    /// Ersatz, wenn keine Adresse gefunden wurde: Koordinaten mit vier Stellen (etwa 10 m).
    static func coordinateText(_ point: GeoPoint) -> String {
        String(format: "%.4f, %.4f", locale: Locale(identifier: "en_US_POSIX"), point.latitude, point.longitude)
    }

    /// Offene Fahrt für den Eingang (Herkunft „automatisch“, km laut Standort, Tachostände bleiben leer).
    static func trip(for drive: DetectedDrive, vehicleID: String, from: String, to: String) -> Trip {
        var trip = Trip(vehicleID: vehicleID, startTime: drive.startTime, endTime: drive.endTime, from: from, to: to)
        trip.origin = .automatic
        trip.gpsKm = (drive.km * 10).rounded() / 10
        trip.bridgedKm = drive.bridgedMeters.map { ($0 / 100).rounded() / 10 }
        trip.unseenKm = drive.unseenMeters.map { ($0 / 100).rounded() / 10 }
        return trip
    }
}
