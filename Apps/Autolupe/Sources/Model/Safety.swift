import Foundation

/// Feste Zuordnung der Warnleuchten nach ihrem Namen, unabhängig davon, was die KI-Anweisung sagt.
/// Rot heißt: anhalten. Im Zweifel gilt die vorsichtigere Stufe; Unbekanntes wird nie als harmlos behandelt.
enum WarningLamp {
    enum Level: Int, Sendable {
        /// Gelb: vor dem Kauf klären.
        case check
        /// Farbe nicht bekannt: beide Fälle erklären.
        case unknown
        /// Rot (Öldruck, Bremse, Kühlmittel, Batterie/Ladung) oder ausdrücklich rot.
        case stop
    }

    static func level(_ name: String) -> Level {
        // „Start-Stopp“ ist eine Komfortfunktion, kein „STOP“.
        let text = folded(name).replacingOccurrences(of: #"start\W{0,3}stopp?"#, with: "startautomatik", options: .regularExpression)
        // „ABS und Bremse“ sind zwei Leuchten in einem Wort: Die ernstere zählt.
        let parts = text.replacingOccurrences(of: #"[,;/+&]| (?:und|and|et|y|e|en|i) "#, with: "|", options: .regularExpression)
            .split(separator: "|").map(String.init)
        return parts.map(single).max { $0.rawValue < $1.rawValue } ?? .unknown
    }

    /// Geht es um die Bremse selbst (nicht um ABS oder einen Assistenten)?
    static func isBrake(_ name: String) -> Bool {
        let text = folded(name)
        return !matches(text, assistants) && matches(text, brake)
    }

    private static func single(_ text: String) -> Level {
        if matches(text, beltOrDoor) { return .check }
        if matches(text, red) { return .stop }
        if matches(text, yellow) || matches(text, wear) || matches(text, assistants) || matches(text, key) { return .check }
        if [oil, brake, coolant, battery].contains(where: { matches(text, $0) }) { return .stop }
        return matches(text, known) ? .check : .unknown
    }

    private static func folded(_ name: String) -> String {
        // „Öl“ muss vor dem Falten erkennbar bleiben: „ol“ steckt auch in „Kontrolle“.
        name.lowercased().replacingOccurrences(of: "\u{F6}l", with: "oel").replacingOccurrences(of: "o\u{308}l", with: "oel")
            .replacingOccurrences(of: "\u{142}", with: "l")
            .folding(options: .diacriticInsensitive, locale: nil)
    }

    private static func matches(_ text: String, _ pattern: String) -> Bool {
        text.range(of: pattern, options: .regularExpression) != nil
    }

    // Namen in den acht Sprachen der App, ohne Akzente und klein geschrieben.
    private static let red = #"\b(?:rot|rote[rsn]?|red|rouge|roj[oa]|ross[oa]|vermelh[oa]|rood|rode|czerwon[aey]|stopp?)\b"#
    private static let yellow = #"\b(?:gelb|orange|yellow|amber|jaune|ambar|amarill|giall|arancio|amarel|laranja|geel|gele|oranje|zolt|pomarancz)"#
    private static let oil = #"\b(?:oel|oil)|motoroel|getriebeoel|huile|aceite|\bolio|\boleo|olie|\bolej"#
    private static let brake = #"brems|brak(?:e|ing)|frein|\bfren|travao|travoes|travag|freio|\brem(?:men|sys|vloei|druk|kracht|blok|licht|lamp|\b)|(?:hand|parkeer|voet)rem|hamul|hamow"#
    private static let coolant = #"kuhl|uberhitz|motor heis|coolant|cooling|overheat|temperat|refroid|surchauff|refriger|sobrecalent|raffredd|surriscald|arrefec|sobreaquec|koel|oververhit|chlodz|przegrz"#
    private static let battery = #"batter|bateri|\baccu|akumulat|ladekontroll|ladeleuchte|ladesystem|lichtmaschine|generator|alternat|alternad|charging|\bdynamo|ladowan"#
    private static let assistants = #"\babs\b|anti-?\s?(?:blo[ck]|lock)|notbrems|bremsassist|brake assist|emergency brak|freinage d.?urgence|frenad[ao] de emergencia|frenata di? ?.?emergenza|travagem de emerg|noodrem|hamowania awar"#
    /// Belagverschleiß ist eine Service-Meldung; ein ernster Fund an der Bremse stoppt trotzdem (`Inspection.driveStops`).
    private static let wear = #"belag|\bpads?\b|plaquette|pastiglie|pastilla|pastilha|blokken|klock"#
    private static let beltOrDoor = #"gurt|seat ?belt|ceinture|cintur|gordel|\bpas(?:y|ow)?\b|\btur(?:en)?\b|\bdoors?\b|\bportes?\b|puerta|\bport[ae]\b|portiera|deur|drzwi"#
    private static let key = #"schlussel|\bkey|\bcle\b|llave|chiave|chave|sleutel|klucz"#
    private static let known = #"airbag|\bsrs\b|\bes[pc]\b|\bdsc\b|traction|traktion|traccion|trazione|tracao|motor|engine|moteur|silnik|\bmil\b|reifendruck|tpms|rdks|ty?i?re pressure|pneu|bandenspanning|opon|partikel|\bdpf\b|\bfap\b|vorgluh|glow|adblue|service|wartung|tank|fuel|kraftstoff|startautomatik"#
}

/// Grund, nicht (weiter) zu fahren. Steht vor allem anderen an Station, Garage, Bericht, Checkliste und PDF.
enum DriveStop: Hashable, Sendable {
    case light(String)
    case brake(String)
    /// Ernster Reifenschaden: keine Probefahrt.
    case tire(String)

    /// Rote Leuchte und Bremse gelten schon für den nächsten Meter; ein Reifen nur für die Fahrt.
    var forbidsDriving: Bool {
        if case .tire = self { return false }
        return true
    }

    var text: String {
        switch self {
        case .light(let name): return T("stop.light", name)
        case .brake(let name): return T("stop.brake", name)
        case .tire(let name): return T("stop.tire", name)
        }
    }

    /// Ein ernster Reifenschaden allein verbietet nur die Probefahrt.
    static func title(_ stops: [DriveStop]) -> String { T(stops.contains(where: \.forbidsDriving) ? "stop.title" : "stop.title.tire") }

    /// Die Bremsleuchte brennt auch bei angezogener Handbremse.
    var isBrakeLight: Bool {
        if case .light(let name) = self { return WarningLamp.isBrake(name) }
        return false
    }
}

/// Was auf den Fotos einer fertigen Station nicht zu beurteilen war.
enum StationGap: Hashable, Sendable {
    /// Warnleuchten bei laufendem Motor nicht gesehen.
    case lights
    case treadFront, treadRear, tread
    /// Die Station selbst war auf dem Foto nicht zu beurteilen.
    case photo

    var text: String {
        switch self {
        case .lights: return T("gap.lights")
        case .tread: return T("gap.tread")
        case .treadFront: return T("gap.tread.front")
        case .treadRear: return T("gap.tread.rear")
        case .photo: return T("gap.photo")
        }
    }
}

extension Inspection {
    /// Gründe, nicht zu fahren, an einer Station. Unsichere Funde zählen mit: Hier ist zu viel Vorsicht der kleinere Fehler.
    func driveStops(at station: StationID) -> [DriveStop] {
        guard record(station).done else { return [] }
        var list: [DriveStop] = station == .interior
            ? warningLights.filter { WarningLamp.level($0) == .stop }.map { .light($0) } : []
        for finding in findings where finding.station == station && finding.counts {
            if finding.kind == "warning_light" {
                let isListed = record(station).warningLights.contains { finding.title.localizedCaseInsensitiveContains($0) }
                if WarningLamp.level(finding.title) == .stop, !isListed { list.append(.light(finding.title)) }
            } else if finding.severity == .critical {
                let isBrake = finding.kind == "brake" || (["leak", "other", "rust", "crack"].contains(finding.kind) && WarningLamp.isBrake(finding.title))
                if isBrake { list.append(.brake(finding.title)) } else if finding.kind == "tire" { list.append(.tire(finding.title)) }
            }
        }
        return list
    }

    var driveStops: [DriveStop] { StationID.allCases.flatMap { driveStops(at: $0) } }

    /// Was an einer fertigen Station nicht zu beurteilen war. „Nichts aufgefallen“ gibt es nur ohne solche Lücken.
    func gaps(at station: StationID) -> [StationGap] {
        let record = record(station)
        guard record.done else { return [] }
        switch station {
        case .interior:
            if record.warningLightsCleared == true { return [] }
            // Belegt ist der Blick auf die Anzeigen nur durch einen gelesenen Tacho oder eine genannte Leuchte.
            let sawDisplay = record.odometerKm != nil || !record.warningLights.isEmpty
            return record.retakeTip != nil || !sawDisplay ? [.lights] : []
        case .tires:
            switch (record.treadFrontMm, record.treadRearMm) {
            case (nil, nil): return [.tread]
            case (nil, _): return [.treadFront]
            case (_, nil): return [.treadRear]
            default: return []
            }
        default:
            // Neben einem Fund ist der Foto-Tipp nur ein Wunsch; ohne Fund war die Station nicht zu beurteilen.
            let hasFinding = findings.contains { $0.station == station && $0.counts }
            return record.retakeTip != nil && !hasFinding ? [.photo] : []
        }
    }

    /// Fertige Stationen ohne Lücke.
    var judgedStations: Set<StationID> { Set(StationID.allCases.filter { record($0).done && gaps(at: $0).isEmpty }) }

    /// Fertige Stationen mit Lücke, je mit dem Satz dazu: „Reifen und Bremsen: Profil nicht geprüft …“.
    var uncheckedLines: [String] {
        StationID.allCases.flatMap { station in gaps(at: station).map { station.title + ": " + $0.text } }
    }

    /// Foto-Tipp, solange er etwas nachzuholen verlangt.
    func openTip(at station: StationID) -> String? { gaps(at: station).isEmpty ? nil : record(station).retakeTip }
}
