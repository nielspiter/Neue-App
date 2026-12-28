import Foundation

/// Feste Zuordnung der Warnleuchten nach ihrem Namen, unabhängig davon, was die KI-Anweisung sagt.
/// Rot heißt: anhalten. Im Zweifel gilt die vorsichtigere Stufe; Unbekanntes wird nie als harmlos behandelt.
enum WarningLamp {
    enum Level: Int, Sendable {
        /// Gelb: vor dem Kauf klären.
        case check
        /// Farbe nicht bekannt: beide Fälle erklären.
        case unknown
        /// Rot ohne bekannten Namen, oder Name und Kennung widersprechen sich: anhalten, im Handbuch nachsehen, dann antworten.
        case look
        /// Handbremse: erst fragen, ob die Leuchte beim Lösen ausgeht. Im Stand brennt sie bei jedem gesunden Auto.
        case ask
        /// Rot (Öldruck, Bremse, Kühlmittel, Batterie/Ladung) oder ausdrücklich rot.
        case stop
    }

    static func level(_ name: String) -> Level { parts(name).map(single).max { $0.rawValue < $1.rawValue } ?? .unknown }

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

    /// Themen, an denen dieselbe Warnung unter anderem Namen zu erkennen ist.
    fileprivate static func topics(_ name: String) -> Set<Topic> {
        let text = cleaned(name)
        return Set([(oil, Topic.oil), (brake, .brake), (coolant, .coolant), (battery, .battery), (steering, .steering)].filter { matches(text, $0.0) }.map(\.1))
    }

    fileprivate enum Topic { case oil, brake, coolant, battery, steering }

    /// Tür, Haube, Klappe oder Gurt: schon am Namen kein Mangel. Gurtstraffer und Rückhaltesystem gehören zum Airbag, nicht zum Gurt.
    fileprivate static func note(_ name: String) -> LampNote? {
        let parts = parts(name)
        guard !parts.isEmpty, parts.allSatisfy({ single($0) == .check }) else { return nil }
        if parts.allSatisfy({ matches($0, opening) }) { return .opening }
        return parts.allSatisfy { matches($0, belt) && !matches($0, restraint) } ? .belt : nil
    }

    fileprivate static func isSteering(_ name: String) -> Bool { matches(cleaned(name), steering) }
    fileprivate static func isRefill(_ name: String) -> Bool { matches(cleaned(name), refill) }
    fileprivate static func isInfo(_ name: String) -> Bool { matches(cleaned(name), info) || matches(cleaned(name), cold) || matches(cleaned(name), key) }

    /// Auch rot harmlos: Airbag, Gurt, Tür, Schlüssel, Birne, Service, Wegfahrsperre, Abstandswarnung.
    fileprivate static func isHarmlessRed(_ name: String) -> Bool { matches(cleaned(name), harmlessRed) }

    fileprivate static func isSameName(_ a: String, _ b: String) -> Bool { cleaned(a) == cleaned(b) }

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
        let isSerious = [oil, brake, coolant, battery].contains { matches(text, $0) }
        // „Mala presión de aceite“ ist keine offene „mala“.
        if !isSerious, matches(text, belt) || matches(text, opening) { return .check }
        // „Bremse treten“, „Brake hold“, „Ladekabel“, „Kühlmittel kalt“ nennen etwas Ernstes, melden aber nichts davon.
        if matches(text, info) || (matches(text, cold) && !matches(text, oil)), !matches(text, pressure), !matches(text, fluid), !matches(text, red) { return .check }
        if text == handbrakePart { return .ask }
        if matches(text, red) { return .stop }
        if matches(text, yellow) || matches(text, wear) || matches(text, assistants) || matches(text, key) || matches(text, bulb) { return .check }
        // Ölwechsel und Ölstand sind keine Störung des Öldrucks. „Nível do óleo dos travões“ ist dagegen die Bremsflüssigkeit.
        if matches(text, oil), matches(text, service) || matches(text, oilLevel), !matches(text, pressure), !matches(text, brake),
           !matches(text, #"temperat"#) { return .check }
        if matches(text, otherTemperature) { return .check }
        if isSerious { return .stop }
        return matches(text, known) || matches(text, guards) || matches(text, restraint) ? .check : .unknown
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
    private static let coolant = #"kuhl|uberhitz|motor (?:zu |ist )?hei(?:s|ß)|(?:engine|motor) (?:is |too |te )?(?:hot|heet)|(?:moteur|motor|motore) (?:\w+ )?(?:chaud|caliente|caldo|quente)|goracy|coolant|cooling|overheat|temperat|refroid|surchauff|refriger|sobrecalent|raffredd|surriscald|arrefec|sobreaquec|koel|oververhit|chlodz|przegrz"#
    private static let battery = #"batter|bateri|\baccu|akumulat|ladekontroll|ladeleuchte|ladesystem|lichtmaschine|generator|alternat|alternad|charging|\bdynamo|ladowan"#
    private static let assistants = #"\babs\b|anti-?\s?(?:blo[ck]|lock)|notbrems|bremsassist|brake assist|emergency brak|freinage d.?urgence|frenad[ao] de emergencia|frenata di? ?.?emergenza|travagem de emerg|noodrem|hamowania awar"#
    /// Belagverschleiß ist eine Service-Meldung; ein ernster Fund an der Bremse stoppt trotzdem (`Inspection.driveStops`).
    private static let handbrake = #"(?:hand|feststell|park)brems|(?:parking|park|hand) ?brak|\bepb\b|electronic parking|frein\w* (?:a main|a mano|de stationnement|de parking)|\bfren\w* (?:de mano|a mano|de estacionamiento|di stazionamento|manuale)|(?:travao|freio) (?:de mao|de estacionamento)|(?:hand|parkeer)rem|hamul\w* (?:reczn|postoj)"#
    private static let bulb = #"bremslicht|brems\w*birne|remlicht|\bbulb|gluhlampe|gluhbirne|bremsleuchte\w* (?:\w+ ){0,2}(?:ausgefallen|defekt|kaputt)|ampoule|bombilla|lampadina|lampada (?:fundida|queimada)|gloeilamp|zarowk|brake lights? (?:out|fault|defect|blown)"#
        + #"|\b(?:luz|luces|luc[ei]|lampada|swiatl\w*) (?:\w+ ){0,3}(?:fundid|guast|queimad|fulminat|bruciat|przepal|spalon|defect|averiad|avariad|uszkodz)"#
    private static let service = #"wechsel|service|wartung|inspektion|\bchange|vidange|cambio|\btroca|mudanca|ververs|wymian|fallig|\bdue\b|entretien|mantenimiento|manutenzion|manutenc|tagliando|revision|revisao|onderhoud|przeglad|serwis"#
    private static let fluid = #"flussig|fluid|liquid|vloei|plyn"#
    /// Bei vielen Autos immer rot, ohne dass man deshalb anhalten müsste.
    private static let harmlessRed = #"airbag|\bsrs\b|"# + [belt, restraint, opening, key, bulb, service, guards, info].joined(separator: "|")
    private static let oilLevel = #"stand|level|niveau|nivel|livello|peil|poziom"#
    private static let pressure = #"druck|pressure|press[aeio]|presion|cisnien"#
    /// Temperaturen, die nichts über die Kühlung des Motors sagen: draußen und im Abgas.
    private static let otherTemperature = #"(?=.*temperat)(?:.*(?:au(?:ss|ß)en|abgas|exhaust|outside|ambient|exterieur|echappement|exterior|escape|esterna|scarico|externa|buiten|uitlaat|zewnetrz|spalin))"#
    private static let wear = #"belag|\bpads?\b|plaquette|pastiglie|pastilla|pastilha|blokken|klock|lining|garniture|\bforros?\b|remvoering|okladzin|bremsscheib|brake dis[ck]|verschliss|verschleiss|verschleiß|\bworn\b"#
    private static let belt = #"gurt|an(?:ge)?schnall|(?:seat|safety|fasten)[ -]?(?:your )?(?:seat ?)?belt|ceinture|cintur|\bcinto|gordel|\bpas(?:y|ow)\b|\bpas bezp|zapnij|zapiac"#
    private static let restraint = #"gurtstraff|ruckhalt|restraint|pre-?tension|pretensor|pretension|pre-?tensor|retenue|retencion|ritenuta|retencao|gordelspann|napinacz"#
    /// Bedienhinweise und Anzeigen, die ein ernstes Wort enthalten können.
    private static let info = #"warnblink|hazard|feux de detresse|luces de emergencia|quattro frecce|quatro piscas|alarmlicht|awaryjn|startautomatik|auto ?-?hold|brake hold|hill ?-?(?:hold|start|descent)|berganfahr|bergabfahr|ladekabel|charging cable|charge cable|plugged"#
        + #"|(?=.*(?:brems|brake|frein|\bfren|travao|\brem|hamul)).*(?:\btreten|betatig|\b(?:de)?press\b|\bappuye|\bpis[ae]\b|\bpremere|\bpremi\b|\bintrap|wcisn|nacisn|carregu)"#
        + #"|(?=.*temperat).*(?:au(?:ss|ß)en|outside|ambient|exterieur|exterior|esterna|externa|buiten|zewnetrz)"#
    private static let cold = #"\b(?:kalt\w*|cold|froid|fri[oa]|fredd[oa]|koud|zimn\w*)\b"#
    private static let refill = #"tank|fuel|kraftstoff|benzin|diesel|carburant|essence|combustible|gasolina|carburante|combustivel|brandstof|paliw|adblue|wasch|wisch|washer|lave-?.?glace|lavaparabrisas|limpiaparabrisas|lavavetri|lava-?.?vidros|ruitensproei|spryskiwacz"#
    /// Lenkung und Servolenkung, nicht das Lenkradschloss.
    private static let steering = #"lenkung|servolenk|(?:power |electric )?steering(?! ?(?:wheel|lock|column))|\beps\b|direction(?: assist|$)|direccion|sterzo|servosterz|direcao|stuurbekracht|stuurinricht|kierownicz|wspomagani"#
    /// Türen, Haube, Kofferraum, Heckklappe. Nicht die Drosselklappe: „Klappe“ zählt nur allein oder am Heck.
    private static let opening = #"\btur(?:en)?\b|\bdoors?\b|\bportes?\b|puerta|\bport[ae]\b|portiera|deur|drzwi"#
        + #"|\bhaube|motorhaube|kofferraum|heckklappe|\bklappe|\bbonnet|\bhood\b|\bboot\b|\btrunk|tailgate|liftgate|\bcoffre|\bcapot|\bhayon|maletero|\bcapo\b"#
        + #"|\bporton|cofano|bagagliaio|portellone|\bmala aberta|^mala$|bagageira|kofferbak|motorkap|achterklep|\bmask[aiy]\b|bagaznik|\bklap[ay]\b"#
        + #"|tankdeckel|tankklappe|(?:fuel|gas) cap|bouchon (?:de |du )?(?:carburant|reservoir)|tapon (?:de |del )?(?:combustible|deposito)|tappo (?:del )?(?:carburante|serbatoio)|tampa do (?:combustivel|deposito)|tankdop|korek (?:paliwa|wlewu)"#
    /// Wegfahrsperre und Abstandswarnung.
    private static let guards = #"wegfahrsperr|immobili[sz]|imobiliz|inmoviliz|anti-?demarrage|startonderbrek|startblokk|abstandswarn|distance (?:warn|alert)"#
        + #"|(?:alerte|avertissement) (?:de )?distance|(?:aviso|alerta|avviso|allarme) (?:de |di )?distan|afstandswaarsch|odleglosc"#
    private static let key = #"schlussel|\bkey|\bcle\b|llave|chiave|chave|sleutel|klucz"#
    private static let known = #"airbag|\bsrs\b|\bes[pc]\b|\bdsc\b|traction|traktion|traccion|trazione|tracao|motor|engine|moteur|silnik|\bmil\b|reifendruck|tpms|rdks|ty?i?re pressure|pneu|bandenspanning|opon|partikel|\bdpf\b|\bfap\b|vorgluh|glow|adblue|service|wartung|vidange|entretien|mantenimiento|manutenzion|manutenc|tagliando|onderhoud|przeglad|serwis|inspektion|tank|fuel|kraftstoff|startautomatik"#
}

/// Feste Kennung einer Leuchte aus der KI-Anweisung (ab Fassung 6). „unknown“ und Unbekanntes haben keine.
enum LampKind: String, Sendable, CaseIterable {
    case oilPressure = "oil_pressure"
    case brake
    case parkingBrake = "parking_brake"
    case brakePads = "brake_pads"
    case coolant, battery, engine, airbag
    /// Tür, Haube oder Klappe offen.
    case door
    case brakeLightBulb = "brake_light_bulb"
    case service
    case tirePressure = "tire_pressure"
    case immobilizer
    case distance = "distance_warning"
    /// Nicht angeschnallt.
    case seatBelt = "seat_belt"
    case steering
    /// Kraftstoff, AdBlue oder Wischwasser fehlt.
    case refill
    /// Eine Funktion ist an oder die App soll etwas wissen, kein Fehler: Fernlicht, Tempomat, „Bremse treten“.
    case indicator
    /// Keine davon. Das ist keine Entwarnung: Es gilt der Name.
    case other

    /// `nil`: keine Aussage. Nur bei der Lenkung entscheidet die Farbe: Rot ist ein Ausfall, Gelb eine Störung.
    fileprivate func level(color: String?) -> WarningLamp.Level? {
        switch self {
        case .steering: return color == "red" ? .stop : color == "yellow" ? .check : .unknown
        case .oilPressure, .brake, .coolant, .battery: return .stop
        case .parkingBrake: return .ask
        case .other: return nil
        default: return .check
        }
    }

    fileprivate var isHarmlessRed: Bool { [.airbag, .door, .brakeLightBulb, .service, .immobilizer, .distance, .seatBelt, .refill].contains(self) }

    fileprivate var topic: WarningLamp.Topic? {
        switch self {
        case .oilPressure: return .oil
        case .brake, .parkingBrake: return .brake
        case .coolant: return .coolant
        case .battery: return .battery
        case .steering: return .steering
        default: return nil
        }
    }
}

/// Leuchten, die kein Mangel sind: Hinweis an der Station, aber nicht in Urteil, Bericht und PDF.
enum LampNote: String, Sendable {
    /// Tür, Haube oder Klappe offen.
    case opening = "open"
    case belt, refill, info

    var titleKey: String { self == .opening ? "lamp.open" : "lamp.note" }
    var hintKey: String { "lamp.\(rawValue).hint" }
    /// Beschriftung des Knopfs, wenn sie aus ist.
    var offKey: String { self == .opening ? "lamp.close" : self == .belt ? "lamp.belt.off" : "lamp.settle" }
}

/// Eine Leuchte mit allem, was bekannt ist: Name, gesehene Farbe, Kennung. Aus Name und Kennung gilt die vorsichtigere Seite; sagt nur eine
/// „Gefahr“, fragt die App nach, statt sofort zu stoppen. Ohne Kennung (ältere Antworten) entscheiden Name und Farbe.
struct LampSign: Hashable, Sendable {
    let name: String
    var color: String?
    var kind: LampKind?

    var level: WarningLamp.Level {
        let word = wordLevel, said = kind?.level(color: color)
        // Beide Seiten nennen die Bremse, eine davon nur die Handbremse: Die Frage zur Handbremse klärt es.
        if word == .ask { return said == .stop && kind != .brake ? .look : .ask }
        if said == .ask {
            if word != .stop { return .ask }
            return WarningLamp.isLitByHandbrake(name) ? .ask : .look
        }
        if word == .stop || said == .stop {
            // Ein unbekannter Name oder eine fehlende Kennung widerspricht nicht.
            // Rote Lenkung ist ein Ausfall, auch wenn dazu „Service“ steht.
            let isSteering = word == .stop && WarningLamp.isSteering(name)
            let isDisputed = word == .stop ? said == .check && !isSteering : word == .check
            return isDisputed && !isAlarmingRed ? .look : .stop
        }
        if isAlarmingRed { return kind == nil && word == .check ? .stop : .look }
        if word == .unknown, WarningLamp.isSteering(name) || said == nil { return .unknown }
        return word == .unknown || said == .unknown ? said ?? word : word
    }

    /// Stufe nach dem Namen; bei der Lenkung mit der Farbe.
    private var wordLevel: WarningLamp.Level {
        let level = WarningLamp.level(name)
        guard level.rawValue < WarningLamp.Level.look.rawValue, WarningLamp.isSteering(name) else { return level }
        return LampKind.steering.level(color: color) ?? level
    }

    /// Rot, das etwas sagt: nicht bei Leuchten, die immer rot sind.
    private var isAlarmingRed: Bool { color == "red" && kind?.isHarmlessRed != true && !(WarningLamp.level(name) == .check && WarningLamp.isHarmlessRed(name)) }

    /// Kann sie nur wegen der Handbremse brennen? Dann fragt die App danach.
    var isLitByHandbrake: Bool {
        switch level {
        case .ask: return true
        case .stop: return WarningLamp.isLitByHandbrake(name) || (kind == .brake && WarningLamp.level(name) == .unknown)
        default: return false
        }
    }

    /// Kein Mangel? Nur, wenn weder Name noch Kennung noch Rot etwas anderes sagen. Grün (auch Blau und Weiß) heißt „eingeschaltet“, zählt aber nur
    /// bei Namen, die die App nicht als Warnung kennt: Ein falsch gelesenes Gelb darf keine Motorleuchte verschwinden lassen.
    var note: LampNote? {
        guard level.rawValue <= WarningLamp.Level.unknown.rawValue, !WarningLamp.isSteering(name) else { return nil }
        if let note = WarningLamp.note(name) { return [nil, .other, .door, .seatBelt].contains(kind) ? note : nil }
        let isUnnamed = WarningLamp.level(name) == .unknown
        switch kind {
        case .door: return isUnnamed ? .opening : nil
        case .seatBelt: return isUnnamed ? .belt : nil
        case .refill: return isUnnamed || WarningLamp.isRefill(name) ? .refill : nil
        case .indicator: return isUnnamed || WarningLamp.isInfo(name) ? .info : nil
        case nil, .other: return color == "green" && (isUnnamed || WarningLamp.isInfo(name)) ? .info : nil
        default: return nil
        }
    }

    /// Meldet `new` dieselbe Warnung? Nur dann ersetzt sie diese hier. Eine harmlosere mit ähnlichem Namen („Ölwechsel fällig“ nach „Öldruck“) tut
    /// das nie, auch keine, die sich mit der Handbremse erklären lässt, wenn das für diese nicht gilt. `isConfirmed`: laut Nutzer ein Stopp.
    func isReplaced(by new: LampSign, isConfirmed: Bool = false) -> Bool {
        if WarningLamp.isSameName(name, new.name) { return true }
        let needed: WarningLamp.Level = isConfirmed && !isLitByHandbrake ? .stop : level
        guard new.level.rawValue >= needed.rawValue, isLitByHandbrake || !new.isLitByHandbrake else { return false }
        // Jedes Thema muss wieder vorkommen: „Bremse, Öldruck“ ist mehr als „Bremse“.
        return !topics.isEmpty && topics.isSubset(of: new.topics)
    }

    private var topics: Set<WarningLamp.Topic> { WarningLamp.topics(name).union(kind?.topic.map { [$0] } ?? []) }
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

    /// Die Leuchte mit Farbe und Kennung.
    func sign(_ light: String) -> LampSign {
        let record = record(.interior)
        return LampSign(name: light, color: record.lightColors?[light], kind: record.lightKinds?[light].flatMap(LampKind.init(rawValue:)))
    }

    /// Stufe einer Leuchte; „laut Handbuch weiterfahren“ macht aus einer offenen Frage eine gewöhnliche Leuchte.
    func lampLevel(_ light: String) -> WarningLamp.Level {
        let level = sign(light).level
        return level == .look && record(.interior).calmLights?.contains(light) == true ? .check : level
    }

    /// Hinweis statt Mangel: offene Tür, Gurt, Tanken, Anzeige.
    func note(_ light: String) -> LampNote? { isStopLight(light) ? nil : sign(light).note }

    /// Leuchten, die etwas zu klären geben. Bloße Hinweise gehören nicht dazu.
    var openLights: [String] { warningLights.filter { note($0) == nil } }

    /// Texte zur Leuchte. Antworten, die zu ihr passen: Eine Erinnerung an den Service geht nicht mit dem Motorstart aus.
    func lampHint(_ light: String) -> String {
        if let note = note(light) { return note.hintKey }
        if WarningLamp.isOilLevel(light) { return "lamp.oil.hint" }
        if isService(light) { return "lamp.service.hint" }
        return lampLevel(light) == .unknown ? "result.warnings.unknown" : "result.warnings.hint"
    }

    func lampAction(_ light: String, isOn: Bool) -> String {
        guard isOn else { return "result.warnings.on" }
        if sign(light).isLitByHandbrake { return "lamp.ask.no" }
        if let note = note(light) { return note.offKey }
        return isReminder(light) ? "lamp.settle" : "result.warnings.off"
    }

    func lampDone(_ light: String) -> String {
        if sign(light).isLitByHandbrake { return "lamp.released" }
        return isReminder(light) || note(light) != nil ? "lamp.settled" : "result.warnings.cleared"
    }

    private func isService(_ light: String) -> Bool {
        WarningLamp.isService(light) || (sign(light).kind == .service && WarningLamp.level(light) == .unknown)
    }

    private func isReminder(_ light: String) -> Bool { !isStopLight(light) && (isService(light) || WarningLamp.isOilLevel(light)) }

    /// Rote Leuchte, oder eine, die laut Nutzer ein Stopp ist (brennt bei gelöster Handbremse, steht so im Handbuch).
    func isStopLight(_ light: String) -> Bool { lampLevel(light) == .stop || isConfirmed(light) }

    private func asksHandbrake(_ light: String) -> Bool { sign(light).isLitByHandbrake && !isConfirmed(light) }

    /// Leuchten, zu denen die App vor dem Urteil fragt: „Leuchtet das auch bei gelöster Handbremse?“
    var handbrakeQuestions: [String] { record(.interior).done ? warningLights.filter(asksHandbrake) : [] }

    /// Leuchten, die der Nutzer im Handbuch nachsehen soll.
    var manualQuestions: [String] { record(.interior).done ? warningLights.filter { lampLevel($0) == .look && !isConfirmed($0) } : [] }

    var asksAboutLights: Bool { !handbrakeQuestions.isEmpty || !manualQuestions.isEmpty }

    /// Checkliste zur Probefahrt: Solange eine Frage offen ist, gilt „keine Probefahrt“.
    var driveWait: String? { asksAboutLights ? T("lamp.wait") : nil }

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
