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

    /// Lage auf der Draufsicht im Raster 100 × 220 (`CarPlace`). Außen = Karosserie, innen = Motor, Innenraum, Kofferraum.
    /// Die Reifen stehen am linken Vorderrad, damit rechts Platz für den Kotflügel bleibt.
    var mapPoint: CGPoint {
        switch self {
        case .front: return CGPoint(x: 50, y: 3)
        case .fenderFR: return CGPoint(x: 95, y: 36)
        case .sideR: return CGPoint(x: 96, y: 104)
        case .rearR: return CGPoint(x: 95, y: 170)
        case .rear: return CGPoint(x: 50, y: 219)
        case .rearL: return CGPoint(x: 5, y: 170)
        case .sideL: return CGPoint(x: 4, y: 104)
        case .fenderFL: return CGPoint(x: 8, y: 20)
        case .engine: return CGPoint(x: 50, y: 44)
        case .interior: return CGPoint(x: 50, y: 130)
        case .tires: return CGPoint(x: 4, y: 48)
        case .trunk: return CGPoint(x: 50, y: 186)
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

/// Wie schwer wiegt ein Fund?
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

/// Ein Fund an einer Station.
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
    /// Fundstelle auf einem Foto der Station, falls die Auswertung sie nennt: Foto-Nummer ab 0, Lage 0…1 von links oben.
    /// Freiwillig, damit ältere gespeicherte Berichte lesbar bleiben.
    var photoIndex: Int?
    /// Von einem früheren Foto übernommen: Ein weiteres Foto löscht eine einmal gesehene Gefahr nicht.
    var isCarried: Bool?
    var spotX: Double?
    var spotY: Double?
    /// Arbeit, die der Betrag bezahlt („Ausbeulen ohne Lackieren“). Freiwillig wie die Fundstelle.
    var work: String?
    /// Bauteil (`CarPart`) und Seite am Auto (`CarSide`), wie die Auswertung sie nennt. Freiwillig wie die Fundstelle.
    var part: String?
    var side: String?

    /// Ungefähre Fundstelle; `nil`, wenn unbekannt oder außerhalb des Bildes.
    var spot: CGPoint? {
        guard let spotX, let spotY, (0...1).contains(spotX), (0...1).contains(spotY) else { return nil }
        return CGPoint(x: spotX, y: spotY)
    }

    var confidence: Confidence { Confidence(confidenceRaw) }

    /// Zählt der Fund für Karte, Zahl und Verhandlung?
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
    /// Grobe Schätzung der Profiltiefe in mm (nur Station Reifen). Dient allein der Einordnung „bitte nachmessen“ und
    /// steht nirgends als Zahl: Ein Foto ist keine Messung.
    var treadFrontMm: Double?
    var treadRearMm: Double?
    /// Abgelesener Kilometerstand (nur Station Innenraum).
    var odometerKm: Double?
    var warningLights: [String] = []
    /// Farbe je Leuchte („red“, „yellow“), soweit die KI sie erkannt hat.
    var lightColors: [String: String]?
    /// Kennung je Leuchte (`LampKind`), soweit die KI eine nennt.
    var lightKinds: [String: String]?
    /// Sprache, in der der Name je Leuchte kam (`LampName`). Fehlt bei älteren Berichten.
    var lightLanguages: [String: String]?
    /// Leuchten, mit denen man laut Handbuch weiterfahren darf (Antwort des Nutzers).
    var calmLights: [String]?
    /// Motorleuchten, die laut Nutzer nicht blinken.
    var steadyLights: [String]?
    var analyzedAt: Date?
    /// Beispiel-Ergebnis (Auswertung nicht eingerichtet): sichtbar markiert, zählt in keinem Vergleich.
    var isDemo = false
    /// Foto-Tipp, wenn die Fotos nicht oder nicht ganz reichten. Reichten sie für keine Aussage, bleibt die Station offen;
    /// sonst (Innenraum bei ausgeschaltetem Motor) steht sie auf „nachsehen“.
    var retakeTip: String?
    /// Vom Nutzer bestätigt: Alle Warnleuchten gingen bei laufendem Motor aus.
    var warningLightsCleared: Bool?
    /// Einzelne Leuchten, die ausgingen. Freiwillig, damit ältere Berichte lesbar bleiben.
    var clearedLights: [String]?
    /// Leuchten, die laut Nutzer ein Stopp sind: Sie brennen auch bei gelöster Handbremse, oder das Handbuch sagt es.
    var confirmedLights: [String]?
    /// Vom Nutzer nachgemessen, Profil reicht. Gilt vor der Schätzung aus dem Foto.
    var treadFrontChecked: Bool?
    var treadRearChecked: Bool?
}

/// Auffälligkeit aus Messwerten statt aus einem Fund der KI. Station, Karte, Bericht und Vergleich zeigen dieselbe.
enum StationIssue: Hashable, Sendable {
    /// Rote Leuchten: nicht weiterfahren. Der volle Hinweis steht in `Inspection.driveStops`.
    case stopLights([String])
    /// Handbremse: erst lösen, dann urteilen.
    case handbrakeLights([String])
    /// Rot ohne bekannten Namen oder widersprüchlich: anhalten und im Handbuch nachsehen.
    case manualLights([String])
    /// Leuchten, deren Farbe sich aus dem Namen nicht ergibt: beide Fälle erklären.
    case unknownLights([String])
    /// Motorleuchte blinkt: Stopp mit eigenem Text.
    case blinkingLights([String])
    /// Gelbe Leuchten: vor dem Kauf klären.
    case warningLights([String])
    /// Profil sieht gefährlich niedrig aus: nachmessen.
    case lowTread
    case odometer(read: Double, listed: Double)

    /// Warnleuchten haben einen eigenen Baustein mit „geht aus“.
    var isWarningLight: Bool {
        switch self {
        case .stopLights, .blinkingLights, .handbrakeLights, .manualLights, .unknownLights, .warningLights: return true
        case .lowTread, .odometer: return false
        }
    }

    /// Steht schon im Hinweis „Nicht weiterfahren“.
    var isStop: Bool {
        if case .stopLights = self { return true }
        return false
    }

    /// Sagt der Text selbst „nicht fahren“, auch unter einer Bedingung? Solche Hinweise stehen immer ganz da.
    var limitsDriving: Bool {
        switch self {
        case .stopLights, .blinkingLights, .handbrakeLights, .manualLights, .unknownLights: return true
        case .warningLights, .lowTread, .odometer: return false
        }
    }

    /// Kurzform für die zugeklappte Zeile: „Reifendruck: bis geklärt nicht fahren“. `nil`, wenn der Hinweis das Fahren nicht betrifft.
    var driveShort: String? {
        switch self {
        case .stopLights(let names), .blinkingLights(let names), .handbrakeLights(let names), .manualLights(let names), .unknownLights(let names):
            return T("stop.until", names.joined(separator: ", "))
        case .warningLights, .lowTread, .odometer: return nil
        }
    }

    var text: String {
        switch self {
        case .stopLights(let names): return DriveStop.light(names.joined(separator: ", ")).text
        case .blinkingLights(let names): return DriveStop.blink(names.joined(separator: ", ")).text
        case .handbrakeLights(let names): return T("lamp.handbrake", names.joined(separator: ", "))
        case .manualLights(let names): return T("lamp.look", names.joined(separator: ", "))
        case .unknownLights(let names): return T("issue.lights", names.joined(separator: ", ")) + ". " + T("result.warnings.unknown")
        case .warningLights(let names): return T("issue.lights", names.joined(separator: ", "))
        case .lowTread: return T("issue.tread")
        case .odometer(let read, let listed): return T("report.odometer.conflict", Fmt.distance(km: read), Fmt.distance(km: listed))
        }
    }
}

/// Was ein Foto über das Reifenprofil hergibt: ein Eindruck, nie ein Messwert.
enum TreadImpression: Equatable, Sendable {
    case veryLow, low, fine

    var key: String {
        switch self {
        case .veryLow: return "tread.veryLow"
        case .low: return "tread.low"
        case .fine: return "tread.fine"
        }
    }
}

enum StationState: Equatable, Hashable, Sendable {
    /// Noch nicht fotografiert (oder übersprungen).
    case open
    /// Beurteilt und ohne Fund.
    case clear
    /// Fotografiert, aber (teilweise) nicht zu beurteilen: nicht geprüft.
    case unchecked
    /// Nachsehen: Fund unsicher oder klein.
    case check
    /// Auffällig.
    case flag
}

/// Eine Besichtigung eines Autos: zwölf Stationen und ihre Funde.
struct Inspection: Codable, Identifiable, Hashable, Sendable {
    var id = UUID()
    var carID: UUID
    var started: Date
    var finished: Date?
    var stations: [StationRecord] = StationID.allCases.map { StationRecord(station: $0) }
    var findings: [Finding] = []
    /// Kilometer laut Inserat, vom Speicher aus dem Auto übernommen (für den Abgleich mit dem Tacho).
    var listedKm: Double?
    /// Antworten auf „Ist das derselbe Schaden?“ je Paar (`Damage.key`). Freiwillig, damit ältere Berichte lesbar bleiben.
    var sameDamage: [String: Bool]?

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

    /// Alle zählenden Funde, jeder Schaden einmal, der wichtigste zuerst (`Damage`).
    var counted: [Finding] { Damage.merged(findings, answers: sameDamage ?? [:]).sorted(by: Damage.isMoreImportant) }

    func state(_ station: StationID) -> StationState {
        let record = record(station)
        guard record.done else { return .open }
        let here = findings.filter { $0.station == station && $0.counts }
        if here.contains(where: \.isFlag) || (station == .tires && Rules.isTreadIllegal(self)) || !driveStops(at: station).isEmpty { return .flag }
        if !here.isEmpty || !issues(at: station).isEmpty { return .check }
        return gaps(at: station).isEmpty ? .clear : .unchecked
    }

    /// Auffällige Messwerte einer Station. Was die KI schon als Fund nennt, steht nicht doppelt da.
    func issues(at station: StationID) -> [StationIssue] {
        guard record(station).done else { return [] }
        func isFound(_ kind: String) -> Bool { findings.contains { $0.station == station && $0.counts && $0.kind == kind } }
        switch station {
        case .interior:
            var list: [StationIssue] = []
            // Nur was ein Fund wirklich nennt, steht nicht doppelt da. Handbremse, „im Handbuch nachsehen“ und unbekannte Farbe bleiben immer:
            // Ihr Satz sagt, was zu tun ist, der Fund nicht.
            let found: [Finding] = findings.filter { $0.station == station && $0.counts && $0.kind == "warning_light" }
            func isTold(_ light: String) -> Bool { found.contains { WarningLamp.isTold(light, in: $0) } }
            func named(_ level: WarningLamp.Level) -> [String] { openLights.filter { !isStopLight($0) && lampLevel($0) == level } }
            let blinking: [String] = warningLights.filter(isBlinking)
            let stops: [String] = warningLights.filter { isStopLight($0) && !blinking.contains($0) && !isTold($0) }
            let blinks: [String] = blinking.filter { light in
                !found.contains { WarningLamp.isBlinking($0.title) && WarningLamp.isTold(light, in: $0) }
            }
            let unclear: [String] = named(.unknown).filter(isUnclear)
            if !stops.isEmpty { list.append(.stopLights(stops.map(lampTitle))) }
            if !blinks.isEmpty { list.append(.blinkingLights(blinks.map(lampTitle))) }
            if !named(.ask).isEmpty { list.append(.handbrakeLights(named(.ask).map(lampTitle))) }
            if !named(.look).isEmpty { list.append(.manualLights(named(.look).map(lampTitle))) }
            if !unclear.isEmpty { list.append(.unknownLights(unclear.map(lampTitle))) }
            let clear: [String] = (named(.unknown).filter { !isUnclear($0) } + named(.check)).filter { !isTold($0) }
            if !clear.isEmpty { list.append(.warningLights(clear.map(lampTitle))) }
            if let read = odometer, let listed = listedKm, Rules.odometerConflict(read: read, listed: listed), !isFound("odometer") {
                list.append(.odometer(read: read, listed: listed))
            }
            return list
        case .tires:
            return Rules.isTreadIllegal(self) && !isFound("tire") ? [.lowTread] : []
        default:
            return []
        }
    }

    var issues: [StationIssue] { StationID.allCases.flatMap { issues(at: $0) } }
    /// Alles, was auffiel: Funde der KI und auffällige Messwerte.
    var remarkCount: Int { counted.count + issues.count }

    /// Wohin nach „Überspringen“: zur nächsten offenen Station, sonst zum Bericht, ganz ohne Ergebnis zurück.
    enum SkipStep: Equatable, Sendable {
        case station(StationID)
        case report
        case close
    }

    func stepAfterSkipping(_ station: StationID) -> SkipStep {
        if let next = nextOpen(after: station) { return .station(next) }
        return doneCount > 0 ? .report : .close
    }

    var doneCount: Int { stations.filter(\.done).count }
    var isComplete: Bool { doneCount >= StationID.allCases.count }
    /// Enthält Beispiel-Ergebnisse.
    var hasSample: Bool { stations.contains(where: \.isDemo) }
    /// Genug gesehen für ein Urteil: 9 von 12 Stationen wirklich beurteilt, darunter Motorraum, Innenraum und Reifen.
    var isConclusive: Bool {
        let judged = judgedStations
        return judged.count >= Rules.conclusiveStations && Rules.keyStations.allSatisfy(judged.contains)
    }
    /// Wo es weitergeht: nächste offene, sonst die erste übersprungene Station.
    var resumeStation: StationID? {
        nextOpen(after: nil) ?? StationID.allCases.first { !record($0).done }
    }
    var flagCount: Int { counted.filter(\.isFlag).count }
    var photoCount: Int { stations.reduce(0) { $0 + $1.photos.count } }
    /// Stationen ohne Fund.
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

    /// Eindruck vom Profil in Worten; `nil`, wenn es auf keinem Foto zu erkennen war.
    var tread: TreadImpression? {
        guard let lowest = [treadFront, treadRear].compactMap({ $0 }).min() else { return nil }
        if lowest < Rules.legalTreadMm { return .veryLow }
        return lowest < Rules.recommendedTreadMm ? .low : .fine
    }
    /// Geschätztes Profil je Achse; `nil`, wenn nicht gesehen oder vom Nutzer nachgemessen.
    var treadFront: Double? { record(.tires).treadFrontChecked == true ? nil : record(.tires).treadFrontMm }
    var treadRear: Double? { record(.tires).treadRearChecked == true ? nil : record(.tires).treadRearMm }
    var odometer: Double? { record(.interior).odometerKm }
    /// Warnleuchten, die auf den Fotos des Innenraums leuchten und noch nicht geklärt sind.
    var warningLights: [String] {
        let interior = record(.interior)
        return interior.warningLightsCleared == true ? [] : interior.warningLights.filter { !(interior.clearedLights ?? []).contains($0) }
    }
}

/// Regeln ohne KI: Verhandlungsspanne, Urteil, Kilometer-Plausibilität. Alles auf dem iPhone gerechnet.
enum Rules {
    /// Gratis ohne Abo: eine vollständige Besichtigung; je Station höchstens so viele Auswertungen.
    static let freeAnalysesPerStation = 2
    /// Faire Grenze im Abo: Auswertungen je Tag (vier volle Rundgänge plus Wiederholungen).
    static let dailyAnalysisCap = 60
    /// Höchstens dieser Anteil des Angebotspreises wird als Spielraum genannt (darüber: Fachwerkstatt, nicht Rabatt).
    static let maxDiscountShare = 0.35
    /// Gesetzliche Mindestprofiltiefe in Deutschland (StVZO § 36): 1,6 mm. Hier nur die Schwelle für „sieht sehr niedrig aus“.
    static let legalTreadMm = 1.6
    /// Empfohlene Mindesttiefe Sommerreifen (ADAC): 3 mm.
    static let recommendedTreadMm = 3.0
    /// Faustregel Laufleistung: 5.000–17.000 km je Jahr. Oben das Mittel der Diesel (KBA 2024: 16.984 km), unten gut ein
    /// Drittel weniger als das Mittel der Benziner (2025: 8.406 km), weil ältere Autos noch weniger fahren.
    static let kmPerYear = 5_000.0...17_000.0
    /// Ab so vielen Stationen gilt der Rundgang als aussagekräftig …
    static let conclusiveStations = 9
    /// … aber nur, wenn diese drei dabei sind: Dort sitzen die teuren und die sicherheitswichtigen Mängel.
    static let keyStations: [StationID] = [.engine, .interior, .tires]

    /// Spielraum beim Preis aus den Funden. Unsichere Funde zählen nur nach oben (nicht in die sichere Untergrenze).
    /// Untergrenze auf 50 abgerundet, Obergrenze auf 50 aufgerundet; mit Angebotspreis höchstens 35 % davon.
    /// Derselbe Schaden an zwei Stationen zählt einmal, mit dem höheren Betrag (`Damage`).
    static func negotiation(_ findings: [Finding], askingPrice: Double?, answers: [String: Bool] = [:]) -> (low: Double, high: Double) {
        var low = 0.0
        var high = 0.0
        for group in Damage.groups(findings, answers: answers) {
            let range = Damage.range(group)
            low += range.sure
            high += range.high
        }
        var top = Double.infinity
        if let price = askingPrice, price > 0 {
            let cap = price * maxDiscountShare
            // Abgerundet, sonst stünde doch mehr als der Höchstanteil da.
            top = (cap / 50).rounded(.down) * 50
            low = min(low, cap)
            high = min(high, cap)
        }
        low = (low / 50).rounded(.down) * 50
        high = min((high / 50).rounded(.up) * 50, top)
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
        /// Rote Warnleuchte oder ernster Mangel an der Bremse: nicht fahren.
        case doNotDrive
        /// Ernster Mangel: erst Fachwerkstatt.
        case workshopFirst
        /// Ernster, aber unsicherer Verdacht, Warnleuchte an oder Tacho passt nicht zum Inserat: erst klären.
        case clarifyFirst
        /// Funde da: nachfragen und verhandeln. Sagt bewusst nicht „kaufbar“.
        case withDiscount
        /// Auf den Fotos nichts aufgefallen.
        case unremarkable

        var key: String {
            switch self {
            case .tooEarly: return "verdict.tooEarly"
            case .doNotDrive: return "verdict.stop"
            case .workshopFirst: return "verdict.workshop"
            case .clarifyFirst: return "verdict.clarify"
            case .withDiscount: return "verdict.discount"
            case .unremarkable: return "verdict.ok"
            }
        }
    }

    /// Urteil in einem Satz, vorsichtig: Ernstes zuerst, dann Ungeklärtes, dann „zu wenig gesehen“.
    static func verdict(_ inspection: Inspection, listedKm: Double? = nil) -> Verdict {
        // Hier zählt jeder Fund für sich: Zusammengelegt wird nur beim Betrag.
        let counted = inspection.findings.filter(\.counts)
        if inspection.driveStops.contains(where: \.forbidsDriving) { return .doNotDrive }
        // Eine Leuchte, die kein Stopp ist (Handbremse, Service), wird geklärt, auch wenn die KI sie als ernst meldet.
        let critical = counted.filter { $0.severity == .critical && $0.kind != "warning_light" }
        let lamps = counted.contains { $0.kind == "warning_light" && LampSign(name: $0.title).note == nil }
        if critical.contains(where: { $0.confidence != .low }) { return .workshopFirst }
        // Deutlich verschlissene Bremsen sieht sich erst eine Werkstatt an.
        if counted.contains(where: { $0.kind == "brake" && $0.isFlag }) { return .workshopFirst }
        if !critical.isEmpty || lamps || !inspection.openLights.isEmpty { return .clarifyFirst }
        if odometerConflict(read: inspection.odometer, listed: listedKm ?? inspection.listedKm) { return .clarifyFirst }
        // Ein klarer Fund entscheidet auch bei Lücken, aber erst, wenn genug Stationen fertig sind.
        let hasClearFinding = isTreadIllegal(inspection) || counted.contains(where: \.isFlag)
        if hasClearFinding, inspection.doneCount >= conclusiveStations { return .withDiscount }
        if !inspection.isConclusive { return .tooEarly }
        return counted.isEmpty ? .unremarkable : .withDiscount
    }

    /// Abgelesener Tacho und Inserat liegen deutlich auseinander: mehr als 2.000 km und mehr als 3 %.
    /// Kleinere Abstände sind normal (gerundete Inserate, Fahrten während des Verkaufs).
    static func odometerConflict(read: Double?, listed: Double?) -> Bool {
        guard let read, let listed, read > 0, listed > 0 else { return false }
        return abs(read - listed) > max(2_000, listed * 0.03)
    }

    /// Etwa so viele Autos lassen sich an einem Tag ganz prüfen (eine Auswertung je Station).
    static var carsPerDay: Int { dailyAnalysisCap / StationID.allCases.count }

    /// Profil sieht auf den Fotos so niedrig aus, dass es unter der gesetzlichen Grenze liegen kann.
    static func isTreadIllegal(_ inspection: Inspection) -> Bool {
        [inspection.treadFront, inspection.treadRear].compactMap { $0 }.contains { $0 < legalTreadMm }
    }

    /// Rundgänge, die sich fair vergleichen lassen: aussagekräftig und echt. Beispiele nur, wenn alle Beispiele sind.
    /// Ein Auto, das erst in die Werkstatt soll oder bei dem erst etwas zu klären ist, kommt nicht in Frage.
    private static func eligible(_ inspections: [Inspection]) -> [Inspection] {
        let onlySamples = inspections.allSatisfy(\.hasSample)
        let fair = inspections.filter { $0.isConclusive && (onlySamples || !$0.hasSample) }
        guard fair.count > 1 else { return [] }
        return fair.filter {
            let result = verdict($0)
            return result == .withDiscount || result == .unremarkable
        }
    }

    /// Weniger geprüft ist kein Vorteil: Hervorgehoben wird nur, wer alles beurteilt hat, was bei einem der vergleichbaren beurteilt ist.
    private static func hasSeenAsMuch(_ inspection: Inspection, as others: [Inspection]) -> Bool {
        let seen = inspection.judgedStations
        return others.allSatisfy { !$0.isConclusive || (!inspection.hasSample && $0.hasSample) || $0.judgedStations.isSubset(of: seen) }
    }

    /// Hinweis „Leichteste Funde“: zuerst zählen die deutlichen Mängel, dann alles Übrige. Der Preis zählt nicht.
    /// `nil`, wenn weniger als zwei vergleichbar sind, keines in Frage kommt oder die besten gleichauf liegen.
    static func lightestFindings(_ inspections: [Inspection]) -> UUID? {
        func score(_ i: Inspection) -> (Int, Int) {
            // Gefährlich niedriges Profil wiegt wie ein deutlicher Mangel, auch wenn die KI es nicht als Fund nennt.
            let bareTread = i.state(.tires) == .flag && !i.counted.contains { $0.station == .tires && $0.isFlag }
            return (i.flagCount + (bareTread ? 1 : 0), i.remarkCount)
        }
        let sorted = eligible(inspections).sorted { score($0) < score($1) }
        guard let first = sorted.first, hasSeenAsMuch(first, as: inspections) else { return nil }
        if sorted.count > 1, score(first) == score(sorted[1]) { return nil }
        return first.id
    }

    /// Hinweis „Niedrigster Preis nach Abzug“: beide Enden der Spanne müssen unter denen aller anderen liegen. `nil`, wenn ein
    /// Preis fehlt, zwei Spannen sich so überschneiden, dass keine klar tiefer liegt, oder das günstigste nicht in Frage kommt.
    static func lowestPrice(_ entries: [(inspection: Inspection, sums: CarSums)]) -> UUID? {
        guard entries.count > 1 else { return nil }
        let prices = entries.compactMap { entry -> (id: UUID, low: Double, high: Double)? in
            guard let low = entry.sums.afterLow, let high = entry.sums.afterHigh else { return nil }
            return (id: entry.inspection.id, low: low, high: high)
        }
        guard prices.count == entries.count, let first = prices.min(by: { $0.low < $1.low }),
              prices.allSatisfy({ $0.id == first.id || ($0.low > first.low && $0.high > first.high) }),
              let best = eligible(entries.map(\.inspection)).first(where: { $0.id == first.id }),
              hasSeenAsMuch(best, as: entries.map(\.inspection)) else { return nil }
        return first.id
    }

    /// Übliche Laufleistung für das Alter (in km). Unter einem Jahr keine Aussage: Zwei Monate sagen nichts über „viel“ oder „wenig“.
    static func usualMileage(firstRegistration: Date?, now: Date) -> ClosedRange<Double>? {
        guard let first = firstRegistration, now > first else { return nil }
        let years = now.timeIntervalSince(first) / (365.25 * 24 * 3600)
        guard years >= 1 else { return nil }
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
