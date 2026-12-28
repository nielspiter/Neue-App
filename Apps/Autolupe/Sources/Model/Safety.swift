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

    static func level(_ name: String) -> Level { parts(name).map(single).max { $0.rawValue < $1.rawValue } ?? .unknown }

    /// Stufe mit der Farbe, die die KI gesehen hat (ab Fassung 6 der KI-Anweisung; ohne sie gilt der Name allein). Rot hebt an, Gelb klärt nur
    /// Unbekanntes: Eine falsch gelesene Farbe darf eine Gefahr nie kleiner machen.
    static func level(_ name: String, color: String?) -> Level {
        let level = level(name)
        switch color {
        case "red": return level == .ask || matches(cleaned(name), harmlessRed) ? level : .stop
        case "yellow": return level == .unknown ? .check : level
        default: return level
        }
    }

    /// Geht es um die Bremse selbst (nicht um ABS oder einen Assistenten)?
    static func isBrake(_ name: String) -> Bool {
        let text = folded(name)
        return !matches(text, assistants) && matches(text, brake)
    }

    /// Mangel an der Bremse, auch wenn die KI ihn anders einordnet („Bremsleitung undicht“).
    static func isBrakeDefect(_ finding: Finding) -> Bool {
        finding.kind == "brake" || (["leak", "other", "rust", "crack"].contains(finding.kind) && isBrake(finding.title))
    }

    /// Kann die Leuchte nur wegen der Handbremse brennen? Dann fragt die App. Ja bei der Handbremse und der allgemeinen Bremsleuchte, auch wenn sie
    /// zusätzlich den Flüssigkeitsstand meldet. Nie bei Belag, Bremslicht, Service oder reiner Bremsflüssigkeit und nie, wenn der Name noch eine andere
    /// rote Leuchte nennt: Die Antwort zur Handbremse sagt nichts über den Öldruck.
    static func isLitByHandbrake(_ name: String) -> Bool {
        let serious = parts(name).filter { single($0).rawValue >= Level.ask.rawValue }
        guard !serious.isEmpty, serious.allSatisfy({ $0 == handbrakePart || matches($0, brake) }) else { return false }
        return serious.contains(handbrakePart) || !serious.contains { matches($0, fluid) || matches($0, oil) || matches($0, #"remolie|bremsoel"#) }
    }

    /// Meldet `new` dieselbe Warnung wie die rote Leuchte `old` („Öldruck“, „Öldruckwarnleuchte“)? Nur dann ersetzt sie die alte. Eine harmlosere mit
    /// ähnlichem Namen („Ölwechsel fällig“) tut das nie, auch keine, die sich mit der Handbremse erklären lässt, wenn das für die alte nicht gilt.
    static func replaces(_ old: String, with new: String, isStop: Bool = false) -> Bool {
        let a = cleaned(old), b = cleaned(new)
        if a == b { return true }
        // Rot nur durch die gesehene Farbe: Dann muss auch der neue Name für sich ein Stopp sein.
        let needed = isStop && level(old) != .ask ? .stop : level(old)
        guard level(new).rawValue >= needed.rawValue, isLitByHandbrake(old) || !isLitByHandbrake(new) else { return false }
        let topics = [oil, brake, coolant, battery].filter { matches(a, $0) }
        // Jedes Thema der alten Leuchte muss die neue nennen: „Bremse, Öldruck“ ist mehr als „Bremse“.
        return !topics.isEmpty && topics.allSatisfy { matches(b, $0) }
    }

    /// Erinnerung statt Störung: Ölwechsel, Service.
    static func isService(_ name: String) -> Bool { matches(cleaned(name), service) && level(name) == .check }

    static func isOilLevel(_ name: String) -> Bool { matches(cleaned(name), oil) && matches(cleaned(name), oilLevel) && level(name) == .check }

    /// Nennt ein Fund der KI diese Leuchte noch einmal? „ABS“ steht nicht für „ABS und Bremse“.
    static func isNamed(_ light: String, in finding: Finding) -> Bool {
        finding.title.localizedCaseInsensitiveContains(light) && level(light).rawValue >= level(finding.title).rawValue
    }

    private static let handbrakePart = "<handbrake>"

    /// „ABS und Bremse“ sind zwei Leuchten in einem Wort, „Bremse (Handbremse oder Bremsflüssigkeit)“ hat zwei Gründe: Der ernstere zählt.
    private static func parts(_ name: String) -> [String] {
        cleaned(name).replacingOccurrences(of: #"[,;/+&]| (?:und|and|et|y|e|en|i) "#, with: "|", options: .regularExpression)
            .split(separator: "|").map(String.init).flatMap { part -> [String] in
                guard matches(part, handbrake) else { return [part] }
                // Rot ist die Handbremsleuchte immer; der Rest zählt nur, wenn er selbst etwas Ernstes nennt.
                let rest = [handbrake, red].reduce(part) { $0.replacingOccurrences(of: $1, with: " ", options: .regularExpression) }
                return [handbrakePart] + (single(rest) == .stop ? [rest] : [])
            }
    }

    /// „Start-Stopp“ und „Feux stop“ enthalten kein „STOP“, „kein roter Alarm“ ist nicht rot.
    private static func cleaned(_ name: String) -> String {
        [(#"start\W{0,3}stopp?|stopp?\W{0,3}start"#, "startautomatik"), (#"\b(?:feux?|luc[ei]|luz|luces|lampadin[ae]|bombilla|lampada|swiatl\w*|zarowk\w*)\W(?:d[ei]\W)?stop"#, "bremslicht"),
         (#"\b(?:kein\w*|no|not|pas de|aucune?|ningun\w*|nessun\w*|sem|nenhum\w*|geen|brak)\W+(?:rot\w*|red|rouge\w*|roj[oa]\w*|ross[oa]|vermelh\w*|rood|rode|czerwon\w*)\b"#, "")]
            .reduce(folded(name)) { $0.replacingOccurrences(of: $1.0, with: $1.1, options: .regularExpression) }
    }

    private static func single(_ text: String) -> Level {
        if matches(text, beltOrDoor) { return .check }
        if text == handbrakePart { return .ask }
        if matches(text, red) { return .stop }
        if matches(text, yellow) || matches(text, wear) || matches(text, assistants) || matches(text, key) || matches(text, bulb) { return .check }
        // Ölwechsel und Ölstand sind keine Störung des Öldrucks. „Nível do óleo dos travões“ ist dagegen die Bremsflüssigkeit.
        if matches(text, oil), matches(text, service) || matches(text, oilLevel), !matches(text, pressure), !matches(text, brake),
           !matches(text, #"temperat"#) { return .check }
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
    private static let brake = #"brems|brak(?:e|ing)|frein|\bfren|travao|travoes|travag|freio|\brem(?:men|sys|vloei|olie|druk|kracht|blok|licht|lamp|\b)|(?:hand|parkeer|voet)rem|hamul|hamow"#
    private static let coolant = #"kuhl|uberhitz|motor heis|coolant|cooling|overheat|temperat|refroid|surchauff|refriger|sobrecalent|raffredd|surriscald|arrefec|sobreaquec|koel|oververhit|chlodz|przegrz"#
    private static let battery = #"batter|bateri|\baccu|akumulat|ladekontroll|ladeleuchte|ladesystem|lichtmaschine|generator|alternat|alternad|charging|\bdynamo|ladowan"#
    private static let assistants = #"\babs\b|anti-?\s?(?:blo[ck]|lock)|notbrems|bremsassist|brake assist|emergency brak|freinage d.?urgence|frenad[ao] de emergencia|frenata di? ?.?emergenza|travagem de emerg|noodrem|hamowania awar"#
    /// Belagverschleiß ist eine Service-Meldung; ein ernster Fund an der Bremse stoppt trotzdem (`Inspection.driveStops`).
    private static let handbrake = #"(?:hand|feststell|park)brems|(?:parking|park|hand) ?brak|\bepb\b|electronic parking|frein\w* (?:a main|a mano|de stationnement|de parking)|\bfren\w* (?:de mano|a mano|de estacionamiento|di stazionamento|manuale)|(?:travao|freio) (?:de mao|de estacionamento)|(?:hand|parkeer)rem|hamul\w* (?:reczn|postoj)"#
    private static let bulb = #"bremslicht|brems\w*birne|remlicht|\bbulb|gluhlampe|gluhbirne|ampoule|bombilla|lampadina|lampada (?:fundida|queimada)|gloeilamp|zarowk|brake lights? (?:out|fault|defect|blown)"#
        + #"|\b(?:luz|luces|luc[ei]|lampada|swiatl\w*) (?:\w+ ){0,3}(?:fundid|guast|queimad|fulminat|bruciat|przepal|spalon|defect|averiad|avariad|uszkodz)"#
    private static let service = #"wechsel|service|wartung|inspektion|\bchange|vidange|cambio|\btroca|mudanca|ververs|wymian|fallig|\bdue\b|entretien|mantenimiento|manutenzion|manutenc|tagliando|revision|revisao|onderhoud|przeglad|serwis"#
    private static let fluid = #"flussig|fluid|liquid|vloei|plyn"#
    /// Bei vielen Autos immer rot, ohne dass man deshalb anhalten müsste.
    private static let harmlessRed = #"airbag|\bsrs\b|"# + [beltOrDoor, key, bulb, service].joined(separator: "|")
    private static let oilLevel = #"stand|level|niveau|nivel|livello|peil|poziom"#
    private static let pressure = #"druck|pressure|press[aeio]|presion|cisnien"#
    /// Temperaturen, die nichts über die Kühlung des Motors sagen: draußen und im Abgas.
    private static let otherTemperature = #"(?=.*temperat)(?:.*(?:au(?:ss|ß)en|abgas|exhaust|outside|ambient|exterieur|echappement|exterior|escape|esterna|scarico|externa|buiten|uitlaat|zewnetrz|spalin))"#
    private static let wear = #"belag|\bpads?\b|plaquette|pastiglie|pastilla|pastilha|blokken|klock"#
    private static let beltOrDoor = #"gurt|seat ?belt|ceinture|cintur|gordel|\bpas(?:y|ow)?\b|\btur(?:en)?\b|\bdoors?\b|\bportes?\b|puerta|\bport[ae]\b|portiera|deur|drzwi"#
    private static let key = #"schlussel|\bkey|\bcle\b|llave|chiave|chave|sleutel|klucz"#
    private static let known = #"airbag|\bsrs\b|\bes[pc]\b|\bdsc\b|traction|traktion|traccion|trazione|tracao|motor|engine|moteur|silnik|\bmil\b|reifendruck|tpms|rdks|ty?i?re pressure|pneu|bandenspanning|opon|partikel|\bdpf\b|\bfap\b|vorgluh|glow|adblue|service|wartung|vidange|entretien|mantenimiento|manutenzion|manutenc|tagliando|onderhoud|przeglad|serwis|inspektion|tank|fuel|kraftstoff|startautomatik"#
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
                let isListed = record(station).warningLights.contains { WarningLamp.isNamed($0, in: finding) }
                if WarningLamp.level(finding.title) == .stop, !isListed { list.append(.light(finding.title)) }
            } else if finding.severity == .critical {
                if WarningLamp.isBrakeDefect(finding) { list.append(.brake(finding.title)) } else if finding.kind == "tire" { list.append(.tire(finding.title)) }
            }
        }
        return list
    }

    private func isConfirmed(_ light: String) -> Bool { (record(.interior).confirmedLights ?? []).contains(light) }

    /// Stufe einer Leuchte samt der gesehenen Farbe.
    func lampLevel(_ light: String) -> WarningLamp.Level { WarningLamp.level(light, color: record(.interior).lightColors?[light]) }

    /// Texte zur Leuchte. Antworten, die zu ihr passen: Eine Erinnerung an den Service geht nicht mit dem Motorstart aus.
    func lampHint(_ light: String) -> String {
        if WarningLamp.isOilLevel(light) { return "lamp.oil.hint" }
        if WarningLamp.isService(light) { return "lamp.service.hint" }
        return lampLevel(light) == .unknown ? "result.warnings.unknown" : "result.warnings.hint"
    }

    func lampAction(_ light: String, isOn: Bool) -> String {
        guard isOn else { return "result.warnings.on" }
        if WarningLamp.isLitByHandbrake(light) { return "lamp.ask.no" }
        return isReminder(light) ? "lamp.settle" : "result.warnings.off"
    }

    func lampDone(_ light: String) -> String {
        if WarningLamp.isLitByHandbrake(light) { return "lamp.released" }
        return isReminder(light) ? "lamp.settled" : "result.warnings.cleared"
    }

    private func isReminder(_ light: String) -> Bool { !isStopLight(light) && (WarningLamp.isService(light) || WarningLamp.isOilLevel(light)) }

    /// Rote Leuchte, oder Handbremsleuchte, die auch bei gelöster Handbremse brennt.
    func isStopLight(_ light: String) -> Bool { lampLevel(light) == .stop || isConfirmed(light) }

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
