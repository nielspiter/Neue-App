import Foundation

/// Gruppe einer Leuchte, die zu klären ist, je mit einem festen Satz. Die Gruppe wählt nur den Text; ob es ein Stopp ist, entscheidet `WarningLamp`.
enum LampAdvice: String, Sendable, CaseIterable {
    case charge, glow, bulb, tire, pads, airbag, exhaust, stabilityOff, stability, drivetrain, engine

    var hintKey: String { "lamp.\(rawValue).hint" }

    /// Leuchtet beim Einschalten der Zündung zur Probe auf und geht mit dem Motorstart aus. Bei den anderen heißt der Knopf „Ist geklärt“.
    var endsWithEngineStart: Bool { [.engine, .airbag, .stability, .glow].contains(self) }

    init?(kind: LampKind) {
        switch kind {
        case .engine: self = .engine
        case .airbag: self = .airbag
        case .tirePressure: self = .tire
        case .brakePads: self = .pads
        case .brakeLightBulb: self = .bulb
        case .steering: self = .drivetrain
        default: return nil
        }
    }

    /// Nach dem Namen; bei mehreren Treffern gilt der erste.
    static func named(_ name: String) -> LampAdvice? {
        let text = WarningLamp.cleaned(name)
        if WarningLamp.isCharge(name) || WarningLamp.matches(text, turtle) { return .charge }
        let isOff = WarningLamp.matches(text, off)
        // Sitzheizung („Calentador de asiento“) und heiße Bremse („Brake disc glowing“) sind kein Vorglühen.
        let isOtherHeat = WarningLamp.matches(text, seatOrBrake)
        return rows.first {
            WarningLamp.matches(text, $0.1) && ($0.0 != .stabilityOff || isOff) && ($0.0 != .glow || !isOtherHeat)
        }?.0
    }

    /// „ABS und ESP“ steht für die Regelung, „Reifen“ vor „Verschleiß“, Abgas vor Motor.
    private static let rows: [(LampAdvice, String)] = [
        (.glow, glowNames),
        // Kamera, Steller und Steuergerät statt Birne: Wie beim Abgas kann das teuer werden.
        (.exhaust, lightControls),
        (.bulb, WarningLamp.bulb + "|" + light),
        (.tire, #"reifen|\bt[iy]re|tpms|rdks|\bpneu|\bgomm[ae]|neumatic|\bbanden|\bband\b|\bopon|puncture|crevaison|pinchazo|foratura|\bfuro\b"#),
        (.pads, WarningLamp.wear),
        (.airbag, #"air ?bag|\bsrs\b|poduszk\w* powietrzn|coussins? gonflable|"# + WarningLamp.restraint),
        (.exhaust, exhaustNames),
        (.drivetrain, WarningLamp.grave + "|" + WarningLamp.steering + "|" + WarningLamp.redStop + "|" + allWheel),
        (.stabilityOff, stabilityNames),
        (.stability, stabilityNames),
        (.engine, WarningLamp.engine),
    ]

    private static let turtle = #"schildkrote|turtle|tortue|tortuga|tartaruga|schildpad|\bzolw"#
    private static let light = #"(?:abblend|fern|stand|brems|ruck|tagfahr|nebel|kennzeichen)\w*(?:licht|leucht)|scheinwerfer|blinker|head ?(?:light|lamp)|(?:tail|fog|turn|brake|reversing) ?(?:light|lamp|signal)|\bphares?\b|clignotants?$|\bfaros?\b|\bfar[io]\b|\bfarois\b|\bfarol\b|koplamp|achterlicht|dimlicht|grootlicht|reflektor|swiatl"#
    private static let glowNames = #"vorgluh|\bglow|prechauff|calentador|precalent|candelette|preriscald|preaquec|voorgloei|swiec\w* zarow"#
    private static let seatOrBrake = #"sitz|\bseat|siege|asiento|sedil|assento|\bbanco|stoel|fotel|siedze|brems|\bbrak|\bfrein|\bfren|freio|travao|travoes|\brem(?:schij|blok|men)|hamul"#
    private static let lightControls = #"(?:fern|kurven|abbiege|abblend)licht\w*(?:assist|automat|regel)|(?:fernlicht|licht) assist|leuchtweit|kurvenlicht|abbiegelicht|(?:high|main) ?beam assist|automatic high ?beam|headl\w+ (?:level|range|adjust)|(?:cornering|bending) light|adaptive (?:front|head|light)|\bafs\b|matrix"#
        + #"|feux? (?:de route )?(?:adaptatif|automatique|directionnel)|(?:correct\w*|reglage) (?:de |des |de la )?(?:portee|phares)|faros? (?:adaptativ|direccional)|(?:regulacion|ajuste) (?:de )?(?:los )?faros|asistente de luces|fari adattiv|(?:regolazione|assetto) (?:dei )?fari|assistente (?:abbaglianti|maximos)|farois adaptativ|regulacao (?:dos )?farois"#
        + #"|koplamp(?:hoogte|verstel)|bochtverlichting|adaptieve koplamp|grootlichtassist|asystent swiatel|swiatla (?:adaptacyjne|skretne)|doswietlanie|(?:regulacja|poziomowanie) (?:swiatel|reflektorow)"#
    private static let exhaustNames = #"partikel|particul|antiparticol|\bdpf\b|\bfap\b|\b[go]pf\b|abgas(?!kontroll|leucht|warnleucht)|exhaust|echappement|\bescape\b|scarico|uitlaat|spalin|katalys|catal[iy]|roetfilter|czastek|\bnox\b"#
    private static let stabilityNames = #"\babs\b|anti-?\s?(?:blo[ck]|lock)|\bes[pc]\b|\bdsc\b|\basr\b|\bvsc\b|\btcs\b|stabili|traction control|antriebsschlupf|traktionskontroll|antipatin|control de traccion|controllo (?:della )?trazione|controlo de tracao|tractiecontrole|kontrol\w* trakcji|schleuder|\bskid"#
    private static let off = #"\b(?:aus|ausgeschaltet|abgeschaltet|deaktiviert|off|disabled|arret|coupe|desactiv\w*|apagado|disattivat\w*|disinserit\w*|spento|deslig\w*|desativ\w*|uit|uitgeschakeld|wyl|wylaczon\w*)\b"#
    private static let allWheel = #"allrad|\bawd\b|4wd|4x4|quattro|all.?wheel|four.?wheel|traction integrale|quatre roues|traccion total|trazione integrale|tracao integral|vierwiel|naped (?:na )?(?:4|cztery)|sperre? ?diff|system hybride|sistema (?:hibrido|ibrido)|naped\w* elektr|elektrische aandrijving|isolationsfehler"#
}

extension WarningLamp {
    /// Die Motorleuchte selbst, nicht Öl, Haube oder Motorraum.
    static let engine = #"motor(?!haub|raum|rad|kap|ol|oel|deckel)|\bengine|\bmoteur|\bsilnik|\bmil\b|\bmkl\b|abgas(?:kontroll|leucht|warnleucht)"#
    private static let blinking = #"\bblink(?:t|en|end\w*|ing|s)?\b|\bflash(?:es|ing)?\b|clignot|parpade|intermitente|lampeggi|\bpisca|knipper|\bmiga|\bmrug"#
    private static let misfire = #"zundaussetz|fehlzund|verbrennungsaussetz|misfir|rat(?:e|es|ee|es) d.?allumage|rates de combustion|fallos? (?:de|del|en el) encendido|manca(?:ta|te) accension|falhas? (?:de|na) (?:ignicao|combustao)|overslaande? (?:motor|ontsteking)|motor slaat over|ontstekingsfout|wypadani\w* zaplon"#

    /// Blinkende Motorleuchte oder Zündaussetzer: Der Katalysator kann überhitzen. Stopp in jeder Farbe; das Wort kann nur verschärfen.
    static func isBlinking(_ name: String) -> Bool {
        let text = cleaned(name)
        return matches(text, misfire) || (matches(text, blinking) && matches(text, engine))
    }
}
