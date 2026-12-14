import Foundation
import PhotoCore

/// Die zwölf Foto-Stationen des Rundgangs, im Uhrzeigersinn um das Auto, dann innen.
enum StationID: String, CaseIterable, Codable, Identifiable, Sendable {
    case front, fenderFR, sideR, rearR, rear, rearL, sideL, fenderFL, engine, interior, tires, trunk

    var id: String { rawValue }

    /// Nummer 1…12 (wie auf der Draufsicht).
    var number: Int { (StationID.allCases.firstIndex(of: self) ?? 0) + 1 }

    var titleKey: String {
        switch self {
        case .front: return "station.front"
        case .fenderFR: return "station.fenderFR"
        case .sideR: return "station.sideR"
        case .rearR: return "station.rearR"
        case .rear: return "station.rear"
        case .rearL: return "station.rearL"
        case .sideL: return "station.sideL"
        case .fenderFL: return "station.fenderFL"
        case .engine: return "station.engine"
        case .interior: return "station.interior"
        case .tires: return "station.tires"
        case .trunk: return "station.trunk"
        }
    }

    var title: String { T(titleKey) }

    /// Drei Dinge, auf die man an dieser Station achtet (Text-Schlüssel).
    var tipKeys: [String] {
        switch self {
        case .front: return ["tip.front.1", "tip.front.2", "tip.front.3"]
        case .fenderFR: return ["tip.fender.1", "tip.fender.2", "tip.fender.3"]
        case .sideR: return ["tip.side.1", "tip.side.2", "tip.side.3"]
        case .rearR: return ["tip.quarter.1", "tip.quarter.2", "tip.quarter.3"]
        case .rear: return ["tip.rear.1", "tip.rear.2", "tip.rear.3"]
        case .rearL: return ["tip.quarter.1", "tip.quarter.2", "tip.quarter.3"]
        case .sideL: return ["tip.side.1", "tip.side.2", "tip.side.3"]
        case .fenderFL: return ["tip.fender.1", "tip.fender.2", "tip.fender.3"]
        case .engine: return ["tip.engine.1", "tip.engine.2", "tip.engine.3"]
        case .interior: return ["tip.interior.1", "tip.interior.2", "tip.interior.3"]
        case .tires: return ["tip.tires.1", "tip.tires.2", "tip.tires.3"]
        case .trunk: return ["tip.trunk.1", "tip.trunk.2", "tip.trunk.3"]
        }
    }

    /// Lage auf der Draufsicht (0…1 in Breite und Höhe der Zeichenfläche). Außen = Karosserie, innen = Motor, Innenraum, Kofferraum.
    var mapPoint: (x: Double, y: Double) {
        switch self {
        case .front: return (0.5, 0.04)
        case .fenderFR: return (0.92, 0.20)
        case .sideR: return (0.92, 0.50)
        case .rearR: return (0.92, 0.76)
        case .rear: return (0.5, 0.96)
        case .rearL: return (0.08, 0.76)
        case .sideL: return (0.08, 0.50)
        case .fenderFL: return (0.08, 0.20)
        case .engine: return (0.5, 0.22)
        case .interior: return (0.5, 0.50)
        case .tires: return (0.92, 0.34)
        case .trunk: return (0.5, 0.82)
        }
    }

    /// Kennung für die Auswertung (englisch, gleich in jeder Sprache).
    var promptName: String {
        switch self {
        case .front: return "front and front bumper"
        case .fenderFR: return "front right fender and headlight"
        case .sideR: return "right side, doors and sill"
        case .rearR: return "rear right quarter panel and wheel arch"
        case .rear: return "rear, tailgate and rear bumper"
        case .rearL: return "rear left quarter panel and wheel arch"
        case .sideL: return "left side, doors and sill"
        case .fenderFL: return "front left fender and headlight"
        case .engine: return "engine bay"
        case .interior: return "interior, dashboard, warning lights and odometer"
        case .tires: return "tyres, rims and brakes"
        case .trunk: return "boot, spare wheel well and underbody edges"
        }
    }
}

/// Wie schwer wiegt ein Befund?
enum Severity: String, Codable, CaseIterable, Sendable {
    /// Nur zur Kenntnis, kein Abschlag.
    case note
    /// Kleiner Mangel, Abschlag möglich.
    case minor
    /// Deutlicher Mangel: nachverhandeln oder genauer prüfen lassen.
    case major
    /// Ernster Mangel: vor dem Kauf Fachwerkstatt.
    case critical

    init(raw: String?) {
        self = Severity(rawValue: (raw ?? "").lowercased()) ?? .minor
    }

    var rank: Int {
        switch self {
        case .note: return 0
        case .minor: return 1
        case .major: return 2
        case .critical: return 3
        }
    }

    var titleKey: String {
        switch self {
        case .note: return "severity.note"
        case .minor: return "severity.minor"
        case .major: return "severity.major"
        case .critical: return "severity.critical"
        }
    }
}

/// Ein Befund an einer Station.
struct Finding: Codable, Identifiable, Hashable, Sendable {
    var id = UUID()
    var station: StationID
    var title: String
    var kind: String
    var severity: Severity
    /// Sicherheitsstufe wie von der Auswertung („high“, „medium“, „low“).
    var confidenceRaw: String
    var reason: String
    var question: String
    var discountLow: Double
    var discountHigh: Double
    /// Vom Nutzer als „stimmt nicht“ markiert: zählt nirgends mehr.
    var dismissed = false

    var confidence: Confidence { Confidence(confidenceRaw) }

    /// Zählt der Befund für Karte, Zahl und Verhandlung?
    var counts: Bool { !dismissed && severity != .note }

    /// „auffällig“: deutlicher Mangel, mindestens mittel sicher.
    var isFlag: Bool { counts && severity.rank >= Severity.major.rank && confidence != .low }
}

/// Stand einer Station im Rundgang.
struct StationRecord: Codable, Hashable, Sendable {
    var station: StationID
    var done = false
    var skipped = false
    /// Dateinamen der Fotos (im Ordner der Besichtigung).
    var photos: [String] = []
    var summary = ""
    /// Wie oft diese Station ausgewertet wurde (Gratis-Grenze).
    var analyses = 0
    /// Kleinste sichtbare Profiltiefe in mm (nur Station Reifen).
    var treadFrontMm: Double?
    var treadRearMm: Double?
    /// Abgelesener Kilometerstand (nur Station Innenraum).
    var odometerKm: Double?
    var warningLights: [String] = []
    var analyzedAt: Date?
    var isDemo = false
}

enum StationState: Equatable, Sendable {
    /// Noch nicht fotografiert (oder übersprungen).
    case open
    /// Ohne Befund.
    case clear
    /// Nachsehen: Befund unsicher oder klein.
    case check
    /// Auffällig.
    case flag
}

/// Eine Besichtigung eines Autos: zwölf Stationen und ihre Befunde.
struct Inspection: Codable, Identifiable, Hashable, Sendable {
    var id = UUID()
    var carID: UUID
    var started: Date
    var finished: Date?
    var stations: [StationRecord] = StationID.allCases.map { StationRecord(station: $0) }
    var findings: [Finding] = []

    func record(_ station: StationID) -> StationRecord {
        stations.first { $0.station == station } ?? StationRecord(station: station)
    }

    mutating func update(_ station: StationID, _ change: (inout StationRecord) -> Void) {
        if let index = stations.firstIndex(where: { $0.station == station }) {
            change(&stations[index])
        } else {
            var record = StationRecord(station: station)
            change(&record)
            stations.append(record)
        }
    }

    func findings(at station: StationID) -> [Finding] { findings.filter { $0.station == station && !$0.dismissed } }

    var counted: [Finding] {
        findings.filter(\.counts).sorted {
            if $0.isFlag != $1.isFlag { return $0.isFlag }
            if $0.severity.rank != $1.severity.rank { return $0.severity.rank > $1.severity.rank }
            return $0.discountHigh > $1.discountHigh
        }
    }

    func state(_ station: StationID) -> StationState {
        let record = record(station)
        guard record.done else { return .open }
        let here = findings.filter { $0.station == station && $0.counts }
        if here.contains(where: \.isFlag) { return .flag }
        return here.isEmpty ? .clear : .check
    }

    var doneCount: Int { stations.filter(\.done).count }
    var flagCount: Int { counted.filter(\.isFlag).count }
    var photoCount: Int { stations.reduce(0) { $0 + $1.photos.count } }
    /// Stationen ohne Befund.
    var clearCount: Int { StationID.allCases.filter { state($0) == .clear }.count }

    /// Nächste offene Station nach `station` (im Kreis), `nil` wenn alle fertig.
    func nextOpen(after station: StationID?) -> StationID? {
        let all = StationID.allCases
        let start = station.flatMap { all.firstIndex(of: $0).map { $0 + 1 } } ?? 0
        for offset in 0..<all.count {
            let candidate = all[(start + offset) % all.count]
            let r = record(candidate)
            if !r.done && !r.skipped { return candidate }
        }
        return nil
    }

    var treadFront: Double? { record(.tires).treadFrontMm }
    var treadRear: Double? { record(.tires).treadRearMm }
    var odometer: Double? { record(.interior).odometerKm }
}

/// Regeln ohne KI: Verhandlungsspanne, Urteil, Kilometer-Plausibilität. Alles auf dem iPhone gerechnet.
enum Rules {
    /// Gratis ohne Abo: eine vollständige Besichtigung; je Station höchstens so viele Auswertungen.
    static let freeAnalysesPerStation = 2
    /// Faire Grenze im Abo: Auswertungen je Tag (vier volle Rundgänge plus Wiederholungen).
    static let dailyAnalysisCap = 60
    /// Höchstens dieser Anteil des Angebotspreises wird als Spielraum genannt (darüber: Fachwerkstatt, nicht Rabatt).
    static let maxDiscountShare = 0.35
    /// Gesetzliche Mindestprofiltiefe in Deutschland (StVZO § 36): 1,6 mm.
    static let legalTreadMm = 1.6
    /// Empfohlene Mindesttiefe Sommerreifen (ADAC): 3 mm.
    static let recommendedTreadMm = 3.0
    /// Faustregel Laufleistung: 9.000–13.500 km je Jahr (übliche Spanne in Deutschland, KBA-Mittel etwa 12.000 km).
    static let kmPerYear = 9_000.0...13_500.0

    /// Verhandlungsspanne aus den Befunden. Unsichere Befunde zählen nur nach oben (nicht in die sichere Untergrenze).
    /// Untergrenze auf 50 abgerundet, Obergrenze auf 50 aufgerundet; mit Angebotspreis höchstens 35 % davon.
    static func negotiation(_ findings: [Finding], askingPrice: Double?) -> (low: Double, high: Double) {
        var low = 0.0
        var high = 0.0
        for f in findings where f.counts {
            let a = max(0, min(f.discountLow, f.discountHigh))
            let b = max(0, max(f.discountLow, f.discountHigh))
            if f.confidence != .low { low += a }
            high += b
        }
        if let price = askingPrice, price > 0 {
            let cap = price * maxDiscountShare
            low = min(low, cap)
            high = min(high, cap)
        }
        low = (low / 50).rounded(.down) * 50
        high = (high / 50).rounded(.up) * 50
        return (min(low, high), high)
    }

    /// Realistischer Preis: Angebotspreis minus Spanne.
    static func realisticPrice(askingPrice: Double?, range: (low: Double, high: Double)) -> (low: Double, high: Double)? {
        guard let price = askingPrice, price > 0 else { return nil }
        return (max(0, price - range.high), max(0, price - range.low))
    }

    enum Verdict: Equatable, Sendable {
        /// Zu wenige Stationen gesehen.
        case tooEarly
        /// Ernster Mangel: erst Fachwerkstatt.
        case workshopFirst
        /// Kaufbar, aber nur mit Abschlag.
        case withDiscount
        /// Unauffällig: Probefahrt entscheidet.
        case unremarkable

        var key: String {
            switch self {
            case .tooEarly: return "verdict.tooEarly"
            case .workshopFirst: return "verdict.workshop"
            case .withDiscount: return "verdict.discount"
            case .unremarkable: return "verdict.ok"
            }
        }
    }

    /// Urteil in einem Satz. Ab 9 von 12 Stationen gilt der Rundgang als aussagekräftig.
    static func verdict(_ inspection: Inspection) -> Verdict {
        let counted = inspection.counted
        if counted.contains(where: { $0.severity == .critical && $0.confidence != .low }) { return .workshopFirst }
        if inspection.doneCount < 9 { return .tooEarly }
        return counted.isEmpty ? .unremarkable : .withDiscount
    }

    /// Übliche Laufleistung für das Alter (in km), z. B. 2016 → 2026,9: etwa 97.000–146.000 km.
    static func usualMileage(firstRegistration: Date?, now: Date) -> ClosedRange<Double>? {
        guard let first = firstRegistration, now > first else { return nil }
        let years = now.timeIntervalSince(first) / (365.25 * 24 * 3600)
        return (kmPerYear.lowerBound * years)...(kmPerYear.upperBound * years)
    }

    enum MileageCheck: Equatable, Sendable {
        case low, usual, high
    }

    static func mileageCheck(_ km: Double, usual: ClosedRange<Double>) -> MileageCheck {
        if km < usual.lowerBound { return .low }
        if km > usual.upperBound { return .high }
        return .usual
    }
}
