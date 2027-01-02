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

    static func level(_ name: String) -> Level { isBlinking(name) ? .stop : parts(name).map(single).max { $0.rawValue < $1.rawValue } ?? .unknown }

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
        guard !isBlinking(name) else { return false }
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

    /// Kein Mangel? Nur über diese Listen: Tür, Haube, Klappe, Gurt (immer rot, `LampWords`) und feste harmlose Anzeigen (nie in Rot). Jedes Wort
    /// muss passen, ein Störungswort hebt alles auf. Gurtstraffer und Rückhaltesystem gehören zum Airbag, nicht zum Gurt.
    fileprivate static func note(_ name: String, color: String?) -> LampNote? {
        let parts = parts(name)
        guard !parts.isEmpty, !isFault(name), parts.allSatisfy({ single($0) == .check || isListed($0) }) else { return nil }
        if parts.allSatisfy(isOpening) { return .opening }
        if parts.allSatisfy(isBelt) { return .belt }
        guard color != "red" else { return nil }
        if parts.allSatisfy(isRefill) { return .refill }
        // Eine Funktion ist nur dann sicher bloß an, wenn sie grün oder weiß leuchtet; Gelb kann ihre Störung sein.
        let isOn = color == "green" || color == "white"
        return parts.allSatisfy { isEntry($0, display) || isEntry($0, press) || (isEntry($0, cruise) && color != "yellow") || ((isEntry($0, function) || isEntry($0, hold)) && isOn) }
            ? .info : nil
    }

    /// Steht eine harmlose Anzeige mit genau diesem Namen auf der Liste?
    fileprivate static func isListed(_ name: String) -> Bool { isRefill(name) || [display, press, cruise, function, hold].contains { isEntry(name, $0) } }
    fileprivate static func isRefill(_ name: String) -> Bool { isEntry(name, refill) || LampWords.isRefill(words(name)) }
    private static func isOpening(_ name: String) -> Bool { LampWords.isOpening(words(name)) }
    private static func isBelt(_ name: String) -> Bool { LampWords.isBelt(words(name)) }
    /// Elektroauto fast leer: laden statt Werkstatt.
    static func isCharge(_ name: String) -> Bool { LampWords.isCharge(words(name)) && !isFault(name) }
    fileprivate static func isKey(_ name: String) -> Bool { matches(cleaned(name), key) }
    fileprivate static func isAdBlue(_ name: String) -> Bool { matches(cleaned(name), "adblue") }

    /// Der ganze Name, nicht nur ein Wort darin: „Ladekabel: Batterie lädt nicht“ ist keine Anzeige.
    private static func isEntry(_ name: String, _ list: String) -> Bool {
        matches(words(name).joined(separator: " "), "^(?:" + before + " )*(?:" + list + ")(?: " + after + ")*$")
    }

    private static func words(_ name: String) -> [String] { cleaned(name).split { !$0.isLetter && !$0.isNumber }.map(String.init) }

    /// Störung, Fehler, Leck, anhalten: hebt jede Entwarnung auf.
    static func isFault(_ name: String) -> Bool { matches(cleaned(name), fault) }

    fileprivate static func isSteering(_ name: String) -> Bool { matches(cleaned(name), steering) && !isListed(name) }

    /// Lenkung, Getriebe, Hochvolt, Fahrwerk, Zahnriemen: Rot ist ein Stopp, Gelb zu klären, ohne sichere Farbe eine Frage.
    fileprivate static func goesByColor(_ name: String) -> Bool {
        let text = cleaned(name)
        return isSteering(name) || (matches(text, grave) && !(matches(text, oil) && matches(text, service)))
    }

    /// Stufe nach Name und Farbe, ohne die Kennung der KI.
    fileprivate static func level(_ name: String, color: String?) -> Level {
        // Gelb und nur leer: laden. In Rot oder ohne Farbe bleibt die Batterie, was sie ist.
        if color == "yellow", isCharge(name) { return .check }
        let level = level(name)
        // „Parkbremse gestört“ in Rot ist mehr als eine angezogene Handbremse.
        if level == .ask, color == "red", isFault(name) { return .stop }
        guard level.rawValue < Level.look.rawValue else { return level }
        if goesByColor(name) { return color == "red" ? .stop : color == "yellow" ? .check : .look }
        guard color == "red" else { return level }
        let text = cleaned(name)
        if matches(text, redStop) || (isOilLevel(name) && !matches(text, service)) { return .stop }
        return isHarmlessRed(name) ? .check : .look
    }

    /// Auch in Rot höchstens zu klären: Airbag, Birne, Wegfahrsperre, Abstandswarnung; ohne Störungswort auch Tür, Gurt, Schlüssel, Service und die Liste.
    fileprivate static func isHarmlessRed(_ name: String) -> Bool {
        let text = cleaned(name)
        if matches(text, alwaysRed) { return true }
        return !isFault(name) && (isBelt(name) || isOpening(name) || matches(text, key + "|" + service) || (isListed(name) && !isEntry(name, hold) && !isEntry(name, press)))
    }

    fileprivate static func isSameName(_ a: String, _ b: String) -> Bool { cleaned(a) == cleaned(b) }

    /// Erinnerung statt Störung: Ölwechsel, Service.
    static func isService(_ name: String) -> Bool { matches(cleaned(name), service) && level(name) == .check }

    static func isOilLevel(_ name: String) -> Bool { matches(cleaned(name), oil) && matches(cleaned(name), oilLevel) && level(name) == .check }

    /// Nennt ein Fund der KI diese Leuchte noch einmal? „ABS“ steht nicht für „ABS und Bremse“.
    static func isNamed(_ light: String, in finding: Finding) -> Bool {
        finding.title.localizedCaseInsensitiveContains(light) && level(light).rawValue >= level(finding.title).rawValue
    }

    /// Steht die Leuchte schon im Titel des Funds? Strenger als `isNamed`: „ABS“ steckt nicht in „Abstandswarnung“.
    static func isTold(_ light: String, in finding: Finding) -> Bool {
        let name = cleaned(light).trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, isNamed(light, in: finding) else { return false }
        let word = #"(?<![\p{L}\d])"# + NSRegularExpression.escapedPattern(for: name)
        return matches(cleaned(finding.title), name.count > 3 ? word : word + #"(?![\p{L}\d])"#)
    }

    private static let handbrakePart = "<handbrake>"

    /// „ABS und Bremse“ sind zwei Leuchten in einem Wort, „Bremse (Handbremse oder Bremsflüssigkeit)“ hat zwei Gründe: Der ernstere zählt.
    private static func parts(_ name: String) -> [String] {
        replacing(cleaned(name), #"[,;/+&]| (?:und|and|et|y|e|en|i) "#, with: "|")
            .split(separator: "|").map(String.init).flatMap { part -> [String] in
                guard matches(part, handbrake) else { return [part] }
                // Rot ist die Handbremsleuchte immer; der Rest zählt nur, wenn er selbst etwas Ernstes nennt.
                let rest = [handbrake, red].reduce(part) { replacing($0, $1, with: " ") }
                return [handbrakePart] + (single(rest) == .stop ? [rest] : [])
            }
    }

    /// „Start-Stopp“ und „Feux stop“ enthalten kein „STOP“, „kein roter Alarm“ ist nicht rot.
    static func cleaned(_ name: String) -> String {
        [(#"start\W{0,3}stopp?|stopp?\W{0,3}start"#, "startautomatik"), (#"\b(?:feux?|luc[ei]|luz|luces|lampadin[ae]|bombilla|lampada|swiatl\w*|zarowk\w*)\W(?:d[ei]\W)?stop"#, "bremslicht"),
         (#"\b(?:kein\w*|no|not|pas de|aucune?|ningun\w*|nessun\w*|sem|nenhum\w*|geen|brak)\W+(?:rot\w*|red|rouge\w*|roj[oa]\w*|ross[oa]|vermelh\w*|rood|rode|czerwon\w*)\b"#, "")]
            .reduce(folded(name)) { replacing($0, $1.0, with: $1.1) }
    }

    private static func single(_ text: String) -> Level {
        let isSerious = [oil, brake, coolant, battery].contains { matches(text, $0) }
        // „Mala presión de aceite“ ist keine offene „mala“.
        if !isSerious, isBelt(text) || isOpening(text) { return .check }
        // „Bremse treten“, „Brake hold“, „Kühlmittel kalt“ nennen etwas Ernstes, melden aber nichts davon.
        if isListed(text) { return .check }
        if text == handbrakePart { return .ask }
        if matches(text, red) || matches(text, danger) || (matches(text, fuel) && matches(text, leak)) { return .stop }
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

    static func matches(_ text: String, _ pattern: String) -> Bool {
        expression(pattern)?.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) != nil
    }

    private static func replacing(_ text: String, _ pattern: String, with new: String) -> String {
        expression(pattern)?.stringByReplacingMatches(in: text, range: NSRange(text.startIndex..., in: text), withTemplate: new) ?? text
    }

    private static func expression(_ pattern: String) -> NSRegularExpression? {
        if let known = expressions.object(forKey: pattern as NSString) { return known }
        guard let new = try? NSRegularExpression(pattern: pattern) else { return nil }
        expressions.setObject(new, forKey: pattern as NSString)
        return new
    }

    /// Fertige Suchmuster; sie jedes Mal neu zu bauen, kostet fast die ganze Zeit. `NSCache` darf von überall benutzt werden.
    private nonisolated(unsafe) static let expressions = NSCache<NSString, NSRegularExpression>()

    // Namen in den acht Sprachen der App, ohne Akzente und klein geschrieben.
    private static let red = #"\b(?:rot|rote[rsn]?|red|rouge|roj[oa]|ross[oa]|vermelh[oa]|rood|rode|czerwon[aey]|stopp?)\b"#
    private static let yellow = #"\b(?:gelb|orange|yellow|amber|jaune|ambar|amarill|giall|arancio|amarel|laranja|geel|gele|oranje|zolt|pomarancz)"#
    static let oil = #"\b(?:oel|oil)|motoroel|getriebeoel|huile|aceite|\bolio|\boleo|olie|\bolej"#
    private static let brake = #"brems|brak(?:e|ing)|frein|\bfren|travao|travoes|travag|freio|\brem(?:men|sys|vloei|olie|druk|kracht|blok|licht|lamp|\b)|(?:hand|parkeer|voet)rem|hamul|hamow"#
    private static let coolant = #"kuhl|chlodnicz|uberhitz|motor (?:zu |ist )?hei(?:s|ß)|(?:engine|motor) (?:is |too |te )?(?:hot|heet)|(?:moteur|motor|motore) (?:\w+ )?(?:chaud|caliente|caldo|quente)|goracy|coolant|cooling|overheat|temperat|refroid|surchauff|refriger|sobrecalent|raffredd|surriscald|arrefec|sobreaquec|koel|oververhit|chlodz|przegrz"#
    private static let battery = #"batter|bateri|\baccu|akumulat|ladekontroll|ladeleuchte|ladesystem|lichtmaschine|generator|alternat|alternad|charging|\bdynamo|ladowan"#
    private static let assistants = #"\babs\b|anti-?\s?(?:blo[ck]|lock)|notbrems|bremsassist|brake assist|emergency brak|freinage d.?urgence|frenad[ao] de emergencia|frenata di? ?.?emergenza|travagem de emerg|noodrem|hamowania awar"#
    /// Belagverschleiß ist eine Service-Meldung; ein ernster Fund an der Bremse stoppt trotzdem (`Inspection.driveStops`).
    private static let handbrake = #"(?:hand|feststell|park)brems|(?:parking|park|hand) ?brak|\bepb\b|electronic parking|frein\w* (?:a main|a mano|de stationnement|de parking)|\bfren\w* (?:de mano|a mano|de estacionamiento|di stazionamento|manuale)|(?:travao|freio) (?:de mao|de estacionamento)|(?:hand|parkeer)rem|hamul\w* (?:reczn|postoj)"#
    static let bulb = #"bremslicht|brems\w*birne|remlicht|\bbulb|(?<!vor)gluhlampe|gluhbirne|licht (?:\w+ ){0,2}(?:defekt|ausgefallen|kaputt)|bremsleuchte\w* (?:\w+ ){0,2}(?:ausgefallen|defekt|kaputt)|ampoule|bombilla|lampadina|lampada (?:fundida|queimada)|gloeilamp|zarowk|brake lights? (?:out|fault|defect|blown)"#
        + #"|\b(?:luz|luces|luc[ei]|lampada|swiatl\w*) (?:\w+ ){0,3}(?:fundid|guast|queimad|fulminat|bruciat|przepal|spalon|defect|averiad|avariad|uszkodz)"#
    static let service = #"wechsel|service|wartung|inspektion|\bchange|vidange|cambio|\btroca|mudanca|ververs|wymian|fallig|\bdue\b|entretien|mantenimiento|manutenzion|manutenc|tagliando|revision|revisao|onderhoud|przeglad|serwis"#
    private static let fluid = #"flussig|fluid|liquid|vloei|plyn"#
    /// Bei vielen Autos immer rot, ohne dass man deshalb anhalten müsste; eine Störung ist hier schon gemeint.
    private static let alwaysRed = #"airbag|\bsrs\b|leuchtweite|headl\w+ level|"# + [restraint, bulb, guards].joined(separator: "|")
    private static let oilLevel = #"stand|level|niveau|nivel|livello|peil|poziom|nachfull|auffull|\btop ?-?up|refill|\badd oil"#
    private static let pressure = #"druck|pressure|press[aeio]|presion|cisnien"#
    /// Temperaturen, die nichts über die Kühlung des Motors sagen: draußen und im Abgas.
    private static let otherTemperature = #"(?=.*temperat)(?:.*(?:au(?:ss|ß)en|abgas|exhaust|outside|ambient|exterieur|echappement|exterior|escape|esterna|scarico|externa|buiten|uitlaat|zewnetrz|spalin))"#
    static let wear = #"belag|\bpads?\b|plaquette|pastiglie|pastilla|pastilha|blokken|klock|lining|garniture|\bforros?\b|remvoering|okladzin|bremsscheib|brake dis[ck]|verschliss|verschleiss|verschleiß|\bworn\b"#
    static let restraint = #"gurtstraff|(?:seat|safety) ?belt tension|ruckhalt|restraint|pre-?tension|pretensor|pretension|pre-?tensor|retenue|retencion|ritenuta|retencao|gordelspann|napinacz"#
    /// Störungswörter in den acht Sprachen.
    private static let fault: String = #"stor(?:ung|t)|gestort|fehler|fehlfunktion|defekt|kaputt|ausfall|ausgefallen|\bleck|undicht|werkstatt|anhalten|beschadigt|uberhitz|ladt nicht"#
        + #"|fault|fail|malfunction|\berror|\bleak|defect|broken|damaged|workshop|overheat|not (?:charging|working)|panne|defaut|defaill|dysfonct|erreur|anomali|fuite|atelier|surchauff"#
        + #"|\bfallo|averia|\bfuga|perdida|\btaller|defectuos|danad|sobrecalent|guast|errore|avaria|perdita|difett|officina|surriscald|\bfalha|\berro\b|defeit|vazament|oficina|sobreaquec"#
        + #"|storing|\bfout|\blek|kapot|beschadigd|werkplaats|garage|oververhit|uster|\bblad|awari[aei]|uszkodz|wyciek|niespraw|warsztat|przegrz|\bstopp?\b|"# + danger
    /// „Sofort anhalten“ und Feuer: Stopp in jeder Farbe.
    private static let danger: String = #"\banhalten\b|nicht weiterfahren|stehen ?bleiben|pull over|do not drive|arrete[rz]\b|ne (?:pas roulez|roulez pas)|deten(?:er|ga|gase|te)\b|no conduzca|\bfermar(?:e|si)\b|\bfermati\b|\bimobilize|\bpare\b|stilzetten|zatrzyma"#
        + #"|brandgefahr|\bfeuer|\bfire\b|incendi|brandgevaar|\bpozar"#
    private static let fuel = #"kraftstoff|benzin|diesel|\btank|\bfuel|\bgas(?:oline|anlage|leck|leak)?\b|petrol|carburant|essence|combustib|gasolina|brandstof|paliw"#
    private static let leak = #"leck|undicht|\bleak|fuite|\bfuga|perdita|vazament|\blek|wyciek|nieszczeln"#
    /// In Rot ein Stopp, sonst zu klären.
    static let redStop = #"reifenpanne|platter reifen|puncture|flat t[iy]re|crevaison|pinchazo|foratura|\bfuro\b|lekke band|przebit|wasser im (?:kraftstoff|diesel)|water in (?:the )?(?:fuel|diesel)|eau dans le (?:carburant|gazole)|agua en el (?:combustible|filtro)|acqua nel (?:carburante|gasolio)|agua no (?:combustivel|filtro)|water in (?:de )?brandstof|woda w paliwie"#
    /// Bauteile, bei denen Rot einen Ausfall meldet.
    static let grave: String = #"getriebe|gearbox|transmission|boite de vitesse|caja de cambio|cambio automatico|caixa de (?:velocidade|cambio)|versnellingsbak|skrzyni|(?<!anhanger)kupplung|\bclutch|embrayage|embrague|frizione|embraiagem|koppeling|sprzegl"#
        + #"|hochvolt|high.?voltage|haute tension|alta tension|hoogspanning|hoogvolt|wysokie\w* napi|elektroantrieb|antriebssystem|hybridsystem|electric drive|hybrid system|drive system|zentralwarn|master warning"#
        + #"|luftfeder|fahrwerk|sto(?:ss|ß)dampf|suspension|sospension|suspensao|\bvering|zawieszeni|differen[tzc]i|dyferencjal|kraftstoffdruck|fuel pressure|pression (?:de |du )?carburant|presion de combustible|pressione (?:del )?carburante|pressao (?:do |de )?combustivel|brandstofdruk|cisnienie paliwa"#
        + #"|gasanlage|zahnriemen|steuerriemen|steuerkette|timing (?:belt|chain)|courroie|correa de|cinghia|correia|distributieriem|pasek rozrzadu"#
    /// Lenkung, Servolenkung und Lenkungssperre.
    static let steering = #"lenkung|servolenk|servooel|lenkhilf|lenksystem|lenksaule|lenkrad(?:schloss|sperr|verriegel)|steering(?! wheel heat)|\beps\b|direction(?: assist|$)|direccion|sterzo|servosterz|direcao|stuurbekracht|stuurinricht|stuurslot|stuurkolom|kierownic|wspomagani"#

    // Feste Liste harmloser Anzeigen. Es zählt nur der ganze Name, davor und danach dürfen allein diese Füllwörter stehen.
    private static let before = #"(?:voyant|temoin|indicateur|spia|testigo|kontrolka|kontrollleuchte|warnleuchte|lampje|indicador|luz avisadora|symbol|bitte|the|de|du|des|del|della|di|da|do|la|le|el|d)"#
    private static let after = #"(?:aktiv\w*|active|an|ein|eingeschaltet|on|activ\w*|actif|allume\w*|encendid\w*|attiv\w*|acces\w*|ativ\w*|ligad\w*|aan|wlaczon\w*|aus|off|leuchtet|leuchte|kontrollleuchte|lampe|anzeige|light|lights|lamp|indicator|symbol|niedrig|schwach|leer|low|empty|weak|nachfullen|auffullen|wechseln|faible|bas|basse|baj[oa]|bass[oa]|scarica|baix[oa]|frac[oa]|laag|leeg|nisk\w*|slab\w*)"#
    private static let display: String = #"fernlicht(?:assistent)?|abblendlicht|standlicht|tagfahrlicht|parklicht|positionslicht|nebelscheinwerfer|nebelschlu(?:ss|ß)(?:leuchte|licht)|blinker|fahrtrichtungsanzeiger|anhangerblinker|warnblink(?:er|anlage|leuchte|licht)|eco|eco modus|sportmodus|ready|fahrbereit|heckscheibenheizung|au(?:ss|ß)entemperatur(?: glatte)?|glatte|glattewarnung|frostwarnung|(?:motor|kuhlmittel) kalt|ladekabel(?: angeschlossen| eingesteckt)?|schlussel ?batterie|batterie (?:im |des )?schlussels?|beifahrer ?airbag (?:aus|off|deaktiviert|abgeschaltet)|sitzheizung|lenkradheizung|winterreifen|geschwindigkeitswarnung|fernbedienungs? ?batterie|batterie (?:der )?fernbedienung"#
        + #"|(?:high|low|main|dipped) beams?(?: assist)?|(?:parking|side|position|daytime running|tail) ?lights?|(?:front |rear )?fog ?(?:light|lamp)s?|turn signals?|direction indicators?|hazard(?: warning)?(?: lights?| flashers?)?|eco mode|sport mode|rear window (?:heater|defroster|defogger)|outside temperature|ice (?:warning|possible)|icy road|(?:engine|coolant) cold|charging cable(?: connected)?|key(?: fob)? battery|passenger air ?bag off|(?:heated seats?|seat heat(?:er|ing))|(?:heated steering wheel|steering wheel heat(?:er|ing)?)|winter t[iy]res?|(?:over)?speed (?:warning|alert)|remote(?: control| key)? battery"#
        + #"|feux? de (?:route|croisement|position|detresse)|feux? (?:de |anti)?brouillard(?: avant| arriere)?|clignotants?|mode eco|moteur froid|temperature exterieure|verglas|pile (?:de )?(?:la )?cle|airbag passager desactive|sieges? chauffants?|volant chauffant|pneus (?:d )?hiver|(?:alerte|avertissement) (?:de )?vitesse|pile (?:de )?(?:la )?telecommande"#
        + #"|luz(?: larga| corta| de carretera| de cruce| de posicion)|luces (?:largas|cortas|de carretera|de cruce|de posicion|de emergencia|antiniebla)|(?:luz )?antiniebla(?: delanter\w*| traser\w*)?|intermitentes?|indicador(?:es)? de direccion|modo eco|motor frio|temperatura exterior|hielo|pila (?:de )?(?:la )?llave|airbag (?:del )?(?:acompanante|pasajero) desactivado|(?:asientos? calefactables?|calefaccion (?:del? )?asientos?)|(?:volante calefactable|calefaccion del volante)|neumaticos de invierno|(?:aviso|alerta) de velocidad|pila del mando"#
        + #"|abbaglianti|anabbaglianti|luci di (?:posizione|emergenza)|fendinebbia|retronebbia|frecce|quattro frecce|indicatori? di direzione|modalita eco|motore freddo|temperatura esterna|ghiaccio|batteria (?:della )?chiave|airbag passeggero disattivato|(?:sedil[ei] riscaldat[oi]|riscaldamento sedil[ei])|(?:volante riscaldato|riscaldamento volante)|pneumatici invernali|(?:avviso|allarme) (?:di )?velocita|batteria (?:del )?telecomando"#
        + #"|maximos|medios|luzes de presenca|farol de nevoeiro|farois de nevoeiro|luz de nevoeiro|piscas?|quatro piscas|gelo|(?:pilha|bateria) da chave|airbag (?:do )?passageiro (?:desativado|desligado)|(?:bancos? aquecidos?|aquecimento d[oe]s? bancos?)|(?:volante aquecido|aquecimento do volante)|pneus de inverno|(?:aviso|alerta) de velocidade|pilha do (?:tele)?comando"#
        + #"|grootlicht|dimlicht|stadslicht|mistlamp(?:en)?|mistachterlicht|richtingaanwijzers?|knipperlicht(?:en)?|alarmlicht(?:en)?|motor koud|buitentemperatuur|gladheid|sleutelbatterij|batterij (?:van de )?sleutel|passagiersairbag uit|stoelverwarming|(?:stuurverwarming|stuurwielverwarming)|winterbanden|snelheidswaarschuwing|batterij (?:van de )?afstandsbediening"#
        + #"|swiatla (?:drogowe|mijania|pozycyjne|awaryjne|przeciwmgielne)(?: przednie| tylne)?|kierunkowskaz\w*|tryb eco|silnik zimny|temperatura zewnetrzna|gololedz|bateria (?:w )?(?:kluczyk\w*|klucz\w*)|(?:podgrzewanie (?:fotel[ai]?|siedzen(?:ia)?)|podgrzewan[ey] fotele?)|(?:o?(?:pod)?grzewanie kierownicy|podgrzewana kierownica)|opony zimowe|ostrzezenie o predkosci|bateria (?:w )?pilo\w*"#
    /// „Bremse treten“: nur die kurze Aufforderung. „Bremspedal fest treten! Bremse gestört“ bleibt eine Bremswarnung.
    private static let press = #"(?:brems(?:e|pedal)|fu(?:ss|ß)bremse) (?:treten|betatigen)|(?:press|depress|apply) (?:the )?(?:foot )?brake(?: pedal)?|appuye[rz] sur (?:le |la )?(?:pedale de )?frein|pis[ae]r? el (?:pedal del? )?freno|premere il (?:pedale del )?freno|carreg\w+ no (?:pedal do )?travao|rem(?:pedaal)? intrappen|(?:wcisnij|nacisnij) (?:pedal )?hamul\w+"#
    /// Kraftstoff und Wischwasser. Nicht AdBlue: Ist es leer, startet der Motor eventuell nicht mehr.
    private static let refill: String = #"tankreserve|kraftstoffreserve|reservetank|tank fast leer|tanken|kraftstoff(?:stand)?|(?:scheiben)?(?:wasch|wisch|wischwasch)wasser(?:stand)?|(?:low )?fuel(?: level| reserve)?|(?:low )?(?:wind(?:shield|screen) )?washer fluid(?: level)?"#
        + #"|reserve (?:de )?carburant|niveau (?:de )?carburant|(?:liquide )?lave glace|reserva(?: de)? combusti(?:ble|vel)|nivel (?:bajo |baixo )?de combusti(?:ble|vel)|(?:liquido )?(?:del )?(?:limpiaparabrisas|lavaparabrisas|lavavetri)|riserva(?: carburante)?|livello carburante|liquido (?:do )?(?:limpa|lava) ?vidros"#
        + #"|brandstofreserve|reserve brandstof|brandstof(?:niveau)?|ruitensproeiervloeistof|rezerwa(?: paliwa)?|(?:niski )?poziom paliwa|plyn (?:do )?spryskiwacz\w*"#
    private static let cruise = #"(?:abstandsregel)?tempomat|acc|geschwindigkeitsbegrenzer|(?:adaptive )?cruise(?: control)?|(?:speed )?limiter|(?:regulateur|limiteur)(?: de vitesse)?|control de crucero|(?:regolatore|limitatore) di velocita|controlo de cruzeiro|snelheidsbegrenzer"#
    private static let function = #"spur(?:halte)?(?:assistent|warnung)|totwinkel(?:warner|assistent)|mudigkeitswarnung|einparkhilfe|startautomatik|lane (?:keep(?:ing)?|departure)(?: assist| warning)?|blind spot(?: monitor| warning| assist)?|driver alert|parking (?:aid|assist|sensors?)|maintien de voie|angles? morts?|asistente de carril|angulo muerto|assistente (?:di )?corsia|angolo cieco|assistente de faixa|angulo morto|rijstrookassistent|dode hoek|asystent pasa ruchu|martwe pole"#
    /// Hält den Wagen mit der Bremse: in Rot nachsehen.
    private static let hold = #"auto ?hold|brake hold|hill ?(?:hold|start|descent)(?: assist| control)?|berganfahr(?:hilfe|assistent)|bergabfahrhilfe"#
    /// Wegfahrsperre und Abstandswarnung.
    private static let guards = #"wegfahrsperr|diebstahl|alarmanlage|anti-?theft|car alarm|antirrobo|antifurto|immobili[sz]|imobiliz|inmoviliz|anti-?demarrage|startonderbrek|startblokk|abstandswarn|distance (?:warn|alert)"#
        + #"|(?:alerte|avertissement) (?:de )?distance|(?:aviso|alerta|avviso|allarme) (?:de |di )?distan|afstandswaarsch|odleglosc"#
    static let key = #"schlussel|\bkey|\bcle\b|llave|chiave|chave|sleutel|klucz"#
    private static let known = #"abgas(?:kontroll|leucht|warnleucht)|airbag|\bsrs\b|\bes[pc]\b|\bdsc\b|traction|traktion|traccion|trazione|tracao|motor|engine|moteur|silnik|\bmil\b|reifendruck|tpms|rdks|ty?i?re pressure|pneu|bandenspanning|opon|partikel|\bdpf\b|\bfap\b|vorgluh|glow|adblue|service|wartung|vidange|entretien|mantenimiento|manutenzion|manutenc|tagliando|onderhoud|przeglad|serwis|inspektion|tank|fuel|kraftstoff|startautomatik"#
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

    /// Was die KI für sich genommen behauptet. Sie kann nur verschärfen: Harmloses (Tür, Gurt, Service, Nachfüllen, Anzeige) ist keine Aussage, dort zählt der Name.
    fileprivate func level(color: String?) -> WarningLamp.Level? {
        switch self {
        case .steering: return color == "red" ? .stop : color == "yellow" ? .check : .look
        case .oilPressure, .brake, .coolant, .battery: return .stop
        case .parkingBrake: return .ask
        case .other, .door, .seatBelt, .service, .refill, .indicator: return nil
        default: return .check
        }
    }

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

/// Eine Leuchte mit allem, was bekannt ist: Name, gesehene Farbe, Kennung. Name und Farbe entscheiden; die Kennung der KI kann das Ergebnis nur
/// verschärfen, nie mildern. Entwarnung („kein Mangel“) gibt es allein über den Namen.
struct LampSign: Hashable, Sendable {
    let name: String
    var color: String?
    var kind: LampKind?

    var level: WarningLamp.Level {
        let word = WarningLamp.level(name, color: color)
        guard let said = kind?.level(color: color) else { return word }
        // Beide Seiten nennen die Bremse, eine davon nur die Handbremse: Die Frage zur Handbremse klärt es.
        if word == .ask { return said == .stop && kind != .brake ? .look : .ask }
        // Der Name ist als harmlos bekannt, nur die Kennung sagt Gefahr: nachsehen lassen.
        if said == .stop, word == .check { return .look }
        return said.rawValue > word.rawValue ? said : word
    }

    /// Kann sie nur wegen der Handbremse brennen? Dann fragt die App danach.
    var isLitByHandbrake: Bool {
        switch level {
        case .ask: return true
        case .stop: return WarningLamp.isLitByHandbrake(name) || (kind == .brake && WarningLamp.level(name) == .unknown)
        default: return false
        }
    }

    /// Kein Mangel? Das sagt nur der Name; eine Kennung, die etwas Ernsteres nennt, hebt es auf.
    var note: LampNote? { kind?.level(color: color) == nil && level.rawValue <= WarningLamp.Level.unknown.rawValue ? WarningLamp.note(name, color: color) : nil }

    /// Wovon die Leuchte handelt. Es entscheidet der Name; die Kennung hilft nur, wo er nichts sagt, denn hier geht es um den Text, nicht um die Stufe.
    var advice: LampAdvice? { LampAdvice.named(name) ?? kind.flatMap(LampAdvice.init(kind:)) }

    /// Gelbe Motorleuchte (oder ohne sichere Farbe): Dann zählt, ob sie blinkt.
    var isEngine: Bool { level.rawValue <= WarningLamp.Level.unknown.rawValue && note == nil && advice == .engine }

    /// Text für harmlose Namen, die trotzdem zu klären sind.
    fileprivate var hintKey: String? {
        // Dieser Satz nennt auch die Störung; er gilt ebenso, wenn in Rot erst das Handbuch gefragt ist.
        if WarningLamp.isAdBlue(name), level != .stop { return "lamp.adblue.hint" }
        guard level == .check, !WarningLamp.isFault(name) else { return nil }
        if WarningLamp.isRefill(name) { return "lamp.refill.low" }
        if WarningLamp.isKey(name) { return "lamp.key.hint" }
        return WarningLamp.isListed(name) ? "lamp.function.hint" : nil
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
    /// Blinkende Motorleuchte. Sie ist gelb, darum mit eigenem Text.
    case blink(String)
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
        case .blink(let name): return T("stop.blink", name)
        case .brake(let name): return T("stop.brake", name)
        case .tire(let name): return T("stop.tire", name)
        }
    }

    /// Ein ernster Reifenschaden allein verbietet nur die Probefahrt.
    static func title(_ stops: [DriveStop]) -> String { T(stops.contains(where: \.forbidsDriving) ? "stop.title" : "stop.title.tire") }

    /// „Was jetzt zu tun ist“, in dieser Reihenfolge. Nur, was ohne hinterlegte Nummer stimmt: Die App ruft niemanden an.
    static func steps(_ stops: [DriveStop]) -> [String] {
        var keys: [String] = ["stop.step.stand", "stop.step.moving"]
        if stops.contains(where: \.isBrakeLight) { keys.append("stop.handbrake") }
        keys += ["stop.step.help", "stop.step.seller"]
        return keys.map { T($0) }
    }

    /// Nennt der Text selbst die Werkstatt? Bei der blinkenden Motorleuchte sagt das erst das Urteil.
    var namesWorkshop: Bool {
        if case .blink = self { return false }
        return true
    }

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
        var list: [DriveStop] = []
        if station == .interior {
            for light in warningLights where isStopLight(light) {
                let name: String = lampTitle(light)
                list.append(isBlinking(light) ? .blink(name) : asksHandbrake(light) ? .brakeLight(name) : .light(name))
            }
        }
        for finding in findings where finding.station == station && finding.counts {
            if finding.kind == "warning_light" {
                let isListed = record(station).warningLights.contains { WarningLamp.isNamed($0, in: finding) }
                if WarningLamp.level(finding.title) == .stop, !isListed {
                    list.append(WarningLamp.isBlinking(finding.title) ? .blink(finding.title) : .light(finding.title))
                }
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

    /// Unbekannter Name und keine Farbe: Dann erklärt der Text beide Fälle.
    func isUnclear(_ light: String) -> Bool { lampLevel(light) == .unknown && sign(light).color == nil }

    /// Fester Satz zur Leuchte, je Gruppe (Motor, Airbag, Reifen …). Nur ohne einen wirklich bekannten Grund steht der allgemeine da.
    func lampHint(_ light: String) -> String {
        if let note = note(light) { return note.hintKey }
        if let key = reminderKey(light) { return key }
        if !isStopLight(light), !isUnclear(light), let advice = sign(light).advice { return advice.hintKey }
        return isUnclear(light) ? "result.warnings.unknown" : "result.warnings.hint"
    }

    /// Antworten, die zur Leuchte passen: Ein Service oder ein Reifen geht nicht mit dem Motorstart aus.
    func lampAction(_ light: String, isOn: Bool) -> String {
        guard isOn else { return "result.warnings.on" }
        if sign(light).isLitByHandbrake { return "lamp.ask.no" }
        if isBlinkAnswer(light) { return "lamp.blink.undo" }
        if let note = note(light) { return note.offKey }
        return isReminder(light) ? "lamp.settle" : "result.warnings.off"
    }

    func lampDone(_ light: String) -> String {
        if sign(light).isLitByHandbrake { return "lamp.released" }
        return isReminder(light) || note(light) != nil ? "lamp.settled" : "result.warnings.cleared"
    }

    /// Service, Ölstand, AdBlue, Schlüssel und Funktionen haben eigene Sätze. Ein Störungstext („Airbag: Service nötig, Fehler“) ist kein Service.
    private func reminderKey(_ light: String) -> String? {
        if !(WarningLamp.isFault(light) && sign(light).advice != nil) {
            if WarningLamp.isOilLevel(light) { return "lamp.oil.hint" }
            if WarningLamp.isService(light) { return "lamp.service.hint" }
        }
        return sign(light).hintKey
    }

    private func isReminder(_ light: String) -> Bool {
        !isStopLight(light) && (reminderKey(light) != nil || (!isUnclear(light) && sign(light).advice?.endsWithEngineStart == false))
    }

    /// „Blinkt sie?“ Eine Frage mit einem Tipp; sie sperrt nichts, denn der Satz an der Leuchte nennt die Gefahr schon.
    func asksBlinking(_ light: String) -> Bool {
        !isStopLight(light) && sign(light).isEngine && record(.interior).steadyLights?.contains(light) != true
    }

    /// Laut Nutzer blinkt die Motorleuchte.
    func isBlinkAnswer(_ light: String) -> Bool { isConfirmed(light) && sign(light).isEngine }

    func isBlinking(_ light: String) -> Bool { WarningLamp.isBlinking(light) || isBlinkAnswer(light) }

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

    /// Auffälliges, das nicht schon wörtlich im Hinweis „Nicht weiterfahren“ steht.
    var issuesBesideStop: [StationIssue] {
        let told: Set<String> = Set(driveStops.map(\.text))
        return issues.filter { !$0.isStop && !told.contains($0.text) }
    }

    /// Fertige Stationen mit Lücke.
    var uncheckedStations: [StationID] { StationID.allCases.filter { !gaps(at: $0).isEmpty } }

    /// Fertige Stationen mit Lücke, je mit dem Satz dazu: „Reifen und Bremsen: Profil nicht geprüft …“.
    var uncheckedLines: [String] {
        StationID.allCases.flatMap { station in gaps(at: station).map { station.title + ": " + $0.text } }
    }

    /// Foto-Tipp, solange er etwas nachzuholen verlangt.
    func openTip(at station: StationID) -> String? { gaps(at: station).isEmpty ? nil : record(station).retakeTip }
}
