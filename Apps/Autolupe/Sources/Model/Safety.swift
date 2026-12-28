import Foundation

/// Feste Zuordnung der Warnleuchten nach ihrem Namen, unabhängig davon, was die KI-Anweisung sagt.
/// Rot heißt: anhalten. Im Zweifel gilt die vorsichtigere Stufe; Unbekanntes wird nie als harmlos behandelt.
enum WarningLamp {
    enum Level: Int, Sendable {
        /// Gelb: vor dem Kauf klären.
        case check
        /// Farbe nicht bekannt: beide Fälle erklären.
        case unknown
        /// Handbremse: erst fragen, ob die Leuchte beim Lösen ausgeht. Im Stand brennt sie bei jedem gesunden Auto.
        case ask
        /// Rot (Öldruck, Bremse, Kühlmittel, Batterie/Ladung) oder ausdrücklich rot.
        case stop
    }

    static func level(_ name: String) -> Level {
        let text = cleaned(name)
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

    /// Leuchtet auch bei angezogener Handbremse: die Handbremse selbst und die allgemeine Bremsleuchte, nicht der Flüssigkeitsstand.
    static func isLitByHandbrake(_ name: String) -> Bool {
        isBrake(name) && !matches(folded(name), #"flussig|fluid|liquid|vloei|plyn"#)
    }

    /// Dieselbe Warnung unter anderem Namen („Öldruck“, „Öldruckwarnleuchte“).
    static func isSame(_ a: String, _ b: String) -> Bool {
        let a = cleaned(a), b = cleaned(b)
        return a == b || [oil, brake, coolant, battery].contains { matches(a, $0) && matches(b, $0) }
    }

    /// Erinnerung statt Störung: Ölwechsel, Service.
    static func isService(_ name: String) -> Bool { matches(cleaned(name), service) && level(name) == .check }

    static func isOilLevel(_ name: String) -> Bool { matches(cleaned(name), oil) && matches(cleaned(name), oilLevel) && level(name) == .check }

    /// „Start-Stopp“ und „Feux stop“ enthalten kein „STOP“, „kein roter Alarm“ ist nicht rot.
    private static func cleaned(_ name: String) -> String {
        [(#"start\W{0,3}stopp?|stopp?\W{0,3}start"#, "startautomatik"), (#"\bfeux?\W(?:de\W)?stop"#, "bremslicht"),
         (#"\b(?:kein\w*|no|not|pas de|aucune?|ningun\w*|nessun\w*|sem|nenhum\w*|geen|brak)\W+(?:rot\w*|red|rouge\w*|roj[oa]\w*|ross[oa]|vermelh\w*|rood|rode|czerwon\w*)\b"#, "")]
            .reduce(folded(name)) { $0.replacingOccurrences(of: $1.0, with: $1.1, options: .regularExpression) }
    }

    private static func single(_ text: String) -> Level {
        if matches(text, beltOrDoor) { return .check }
        if matches(text, handbrake) { return .ask }
        if matches(text, red) { return .stop }
        if matches(text, yellow) || matches(text, wear) || matches(text, assistants) || matches(text, key) || matches(text, bulb) { return .check }
        // Ölwechsel und Ölstand sind keine Störung des Öldrucks.
        if matches(text, oil), matches(text, service) || matches(text, oilLevel), !matches(text, pressure) { return .check }
        if matches(text, otherTemperature) { return .check }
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
    private static let handbrake = #"(?:hand|feststell|park)brems|(?:parking|park|hand) ?brak|\bepb\b|electronic parking|frein\w* (?:a main|a mano|de stationnement|de parking)|\bfren\w* (?:de mano|a mano|de estacionamiento|di stazionamento|manuale)|(?:travao|freio) (?:de mao|de estacionamento)|(?:hand|parkeer)rem|hamul\w* (?:reczn|postoj)"#
    private static let bulb = #"bremslicht|brems\w*birne|remlicht|\bbulb|gluhlampe|gluhbirne|ampoule|bombilla|lampadina|lampada (?:fundida|queimada)|gloeilamp|zarowk"#
    private static let service = #"wechsel|service|wartung|inspektion|\bchange|vidange|cambio|\btroca|mudanca|ververs|wymian|fallig|\bdue\b"#
    private static let oilLevel = #"stand|level|niveau|nivel|livello|\bpeil|poziom"#
    private static let pressure = #"druck|pressure|press[aeio]|presion|cisnien"#
    /// Temperaturen, die nichts über die Kühlung des Motors sagen: draußen und im Abgas.
    private static let otherTemperature = #"(?=.*temperat)(?:.*(?:au(?:ss|ß)en|abgas|exhaust|outside|ambient|exterieur|echappement|exterior|escape|esterna|scarico|externa|buiten|uitlaat|zewnetrz|spalin))"#
    private static let wear = #"belag|\bpads?\b|plaquette|pastiglie|pastilla|pastilha|blokken|klock"#
    private static let beltOrDoor = #"gurt|seat ?belt|ceinture|cintur|gordel|\bpas(?:y|ow)?\b|\btur(?:en)?\b|\bdoors?\b|\bportes?\b|puerta|\bport[ae]\b|portiera|deur|drzwi"#
    private static let key = #"schlussel|\bkey|\bcle\b|llave|chiave|chave|sleutel|klucz"#
    private static let known = #"airbag|\bsrs\b|\bes[pc]\b|\bdsc\b|traction|traktion|traccion|trazione|tracao|motor|engine|moteur|silnik|\bmil\b|reifendruck|tpms|rdks|ty?i?re pressure|pneu|bandenspanning|opon|partikel|\bdpf\b|\bfap\b|vorgluh|glow|adblue|service|wartung|vidange|tank|fuel|kraftstoff|startautomatik"#
}

/// Grund, nicht (weiter) zu fahren. Steht vor allem anderen an Station, Garage, Bericht, Checkliste und PDF.
enum DriveStop: Hashable, Sendable {
    case light(String)
    /// Allgemeine Bremsleuchte, bevor die Handbremse geklärt ist.
    case brakeLight(String)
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
        case .light(let name), .brakeLight(let name): return T("stop.light", name)
        case .brake(let name): return T("stop.brake", name)
        case .tire(let name): return T("stop.tire", name)
        }
    }

    /// Ein ernster Reifenschaden allein verbietet nur die Probefahrt.
    static func title(_ stops: [DriveStop]) -> String { T(stops.contains(where: \.forbidsDriving) ? "stop.title" : "stop.title.tire") }

    /// Die Bremsleuchte brennt auch bei angezogener Handbremse.
    var isBrakeLight: Bool {
        if case .brakeLight = self { return true }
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
            ? warningLights.filter(isStopLight).map { asksHandbrake($0) ? .brakeLight($0) : .light($0) } : []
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

    private func isConfirmed(_ light: String) -> Bool { (record(.interior).confirmedLights ?? []).contains(light) }

    /// Rote Leuchte, oder Handbremsleuchte, die auch bei gelöster Handbremse brennt.
    func isStopLight(_ light: String) -> Bool { WarningLamp.level(light) == .stop || isConfirmed(light) }

    private func asksHandbrake(_ light: String) -> Bool { WarningLamp.isLitByHandbrake(light) && !isConfirmed(light) }

    /// Leuchten, zu denen die App vor dem Urteil fragt: „Leuchtet das auch bei gelöster Handbremse?“
    var handbrakeQuestions: [String] { record(.interior).done ? warningLights.filter(asksHandbrake) : [] }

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
            let hasFront = record.treadFrontMm != nil || record.treadFrontChecked == true
            let hasRear = record.treadRearMm != nil || record.treadRearChecked == true
            if !hasFront, !hasRear { return [.tread] }
            return hasFront ? (hasRear ? [] : [.treadRear]) : [.treadFront]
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
