import Foundation

/// Maßeinheiten zum Anzeigen und Eintippen (Zeile 174 des Abgleichs): Gewicht kg oder lb, Länge cm oder in,
/// Energie kcal oder kJ. Gespeichert und gerechnet wird immer metrisch in kg, cm und kcal; umgerechnet wird nur
/// beim Zeigen und beim Eintippen. Ein Ort für alle Ansichten, damit keine Zahl in zwei Einheiten auftaucht.
///
/// Regel für Texte: Schlüssel, deren Text die Einheit selbst nennt („%@ kg pro Woche“), bekommen die metrische Zahl;
/// `T()` rechnet den fertigen Satz über `Units.localize` um. Schlüssel ohne Einheit bekommen den fertigen Wert aus
/// `massText`, `lengthText` oder `energyText`. Nie beides, sonst wird doppelt umgerechnet.
/// GP-0348: Energie-Zahlen der neuen Oberfläche (`Z2Units.energyNumber`, `Z2Balance.energy`) sind schon umgerechnet;
/// Sätze mit ihnen laufen über `Z2Units.sentence`, nie über `T()` (Regel dort an `energyNumber`).
enum Units {
    enum Mass: String, CaseIterable, Identifiable { case kg, lb; var id: String { rawValue } }
    enum Length: String, CaseIterable, Identifiable { case cm, inch; var id: String { rawValue } }
    enum Energy: String, CaseIterable, Identifiable { case kcal, kJ; var id: String { rawValue } }

    static let massKey = "gain.units.mass"
    static let lengthKey = "gain.units.length"
    static let energyKey = "gain.units.energy"
    static var allKeys: [String] { [massKey, lengthKey, energyKey] }

    static let poundsPerKg = 2.204_622_621_8
    static let cmPerInch = 2.54
    static let kJPerKcal = 4.184

    // MARK: Gewählte Einheiten (Profil, „Einheiten“)

    static var mass: Mass { Mass(rawValue: UserDefaults.standard.string(forKey: massKey) ?? "") ?? .kg }
    static var length: Length { Length(rawValue: UserDefaults.standard.string(forKey: lengthKey) ?? "") ?? .cm }
    static var energy: Energy { Energy(rawValue: UserDefaults.standard.string(forKey: energyKey) ?? "") ?? .kcal }

    /// Alles metrisch und kcal: Texte bleiben genau, wie sie sind.
    static var isDefault: Bool { mass == .kg && length == .cm && energy == .kcal }

    // MARK: Einheitenzeichen

    static func symbol(_ mass: Mass) -> String { mass == .kg ? "kg" : "lb" }
    static func symbol(_ length: Length) -> String { length == .cm ? "cm" : "in" }
    static func symbol(_ energy: Energy) -> String { energy == .kcal ? "kcal" : "kJ" }
    static var massSymbol: String { symbol(mass) }
    static var lengthSymbol: String { symbol(length) }
    static var energySymbol: String { symbol(energy) }

    // MARK: Umrechnen (metrisch → Anzeige und zurück)

    static func displayMass(_ kg: Double, _ unit: Mass = Units.mass) -> Double { unit == .kg ? kg : kg * poundsPerKg }
    static func kg(fromDisplay value: Double, _ unit: Mass = Units.mass) -> Double { unit == .kg ? value : value / poundsPerKg }
    static func displayLength(_ cm: Double, _ unit: Length = Units.length) -> Double { unit == .cm ? cm : cm / cmPerInch }
    static func cm(fromDisplay value: Double, _ unit: Length = Units.length) -> Double { unit == .cm ? value : value * cmPerInch }
    static func displayEnergy(_ kcal: Double, _ unit: Energy = Units.energy) -> Double { unit == .kcal ? kcal : kcal * kJPerKcal }
    static func kcal(fromDisplay value: Double, _ unit: Energy = Units.energy) -> Double { unit == .kcal ? value : value / kJPerKcal }

    /// Gespeichertes Gewicht runden: in kg auf 0,1 kg, in lb auf 0,1 lb (sonst springt 160,0 lb nach dem Sichern auf 159,8).
    static func storedKg(fromDisplay value: Double, _ unit: Mass = Units.mass) -> Double {
        let rounded = (value * 10).rounded() / 10
        return unit == .kg ? rounded : rounded / poundsPerKg
    }

    // MARK: Fertige Texte

    /// D85: Beispielzeile unter der Einheiten-Wahl („Beispiel: 72,5 kg · 175,0 cm · 2.450 kcal“).
    static func previewLine(mass: Mass, length: Length, energy: Energy) -> String {
        T("ns.units.preview", massText(72.5, mass) + " · " + lengthText(175, length) + " · " + energyText(2450, energy))
    }

    /// „72,5 kg“ oder „159,8 lb“.
    static func massText(_ kg: Double, signed: Bool = false, _ unit: Mass = Units.mass) -> String {
        "\(number(displayMass(kg, unit), decimals: 1, signed: signed)) \(symbol(unit))"
    }

    /// „34,5 cm“ oder „13,6 in“.
    static func lengthText(_ cm: Double, signed: Bool = false, _ unit: Length = Units.length) -> String {
        "\(number(displayLength(cm, unit), decimals: 1, signed: signed)) \(symbol(unit))"
    }

    /// „2.450 kcal“ oder „10.251 kJ“.
    static func energyText(_ kcal: Double, _ unit: Energy = Units.energy) -> String {
        "\(number(displayEnergy(kcal, unit), decimals: 0, signed: false)) \(symbol(unit))"
    }

    /// Nur die Zahl in der gewählten Einheit (ohne Zeichen), z. B. für Diagramm-Achsen und Eingabefelder.
    static func massNumber(_ kg: Double) -> String { number(displayMass(kg), decimals: 1, signed: false) }
    static func lengthNumber(_ cm: Double) -> String { number(displayLength(cm), decimals: 1, signed: false) }
    static func energyNumber(_ kcal: Double) -> String { number(displayEnergy(kcal), decimals: 0, signed: false) }

    static func number(_ value: Double, decimals: Int, signed: Bool, locale: Locale = .current) -> String {
        let text = value.formatted(.number.precision(.fractionLength(0...decimals)).locale(locale))
        guard signed, value >= 0 else { return text }
        return "+" + text
    }

    // MARK: Fertige Sätze umrechnen

    /// Rechnet in einem fertigen Text jede Zahl mit „kg“, „cm“ oder „kcal“ dahinter (auch Spannen wie „560–940 kcal“)
    /// in die gewählte Einheit um. Bei metrischen Einheiten bleibt der Text unverändert. Wird von `T()` aufgerufen.
    static func localize(_ text: String) -> String {
        localize(text, mass: mass, length: length, energy: energy, locale: .current)
    }

    /// `rangeWords: false` nur für Tests: rechnet mit dem Muster vor GP-0348c (Vergleich vorher/nachher).
    static func localize(_ text: String, mass: Mass, length: Length, energy: Energy, locale: Locale,
                         rangeWords: Bool = true) -> String {
        guard mass != .kg || length != .cm || energy != .kcal else { return text }
        guard text.contains("kg") || text.contains("cm") || text.contains("kcal") else { return text }
        let ns = text as NSString
        let regex: NSRegularExpression = rangeWords ? pattern : patternWithoutRangeWords
        let matches = regex.matches(in: text, range: NSRange(location: 0, length: ns.length))
        guard !matches.isEmpty else { return text }
        var result = ""
        var cursor = 0
        for match in matches {
            let unitWord = ns.substring(with: match.range(at: 5))
            let converter: ((Double) -> Double)?
            let decimals: Int
            let newSymbol: String
            switch unitWord {
            case "kg" where mass == .lb:
                converter = { $0 * poundsPerKg }; decimals = 1; newSymbol = "lb"
            case "cm" where length == .inch:
                converter = { $0 / cmPerInch }; decimals = 1; newSymbol = "in"
            case "kcal" where energy == .kJ:
                converter = { $0 * kJPerKcal }; decimals = 0; newSymbol = "kJ"
            default:
                converter = nil; decimals = 0; newSymbol = unitWord
            }
            guard let converter else { continue }
            let sign = match.range(at: 1).location == NSNotFound ? "" : ns.substring(with: match.range(at: 1))
            guard let first = parse(ns.substring(with: match.range(at: 2)), locale: locale) else { continue }
            var converted = sign + number(converter(first), decimals: decimals, signed: false, locale: locale)
            if match.range(at: 4).location != NSNotFound,
               let second = parse(ns.substring(with: match.range(at: 4)), locale: locale) {
                converted += ns.substring(with: match.range(at: 3)) + number(converter(second), decimals: decimals, signed: false, locale: locale)
            }
            // Abstand zwischen Zahl und Einheit wie im Original (normal oder geschützt).
            let numberEnd = match.range(at: 4).location != NSNotFound ? NSMaxRange(match.range(at: 4)) : NSMaxRange(match.range(at: 2))
            let gap = ns.substring(with: NSRange(location: numberEnd, length: match.range(at: 5).location - numberEnd))
            result += ns.substring(with: NSRange(location: cursor, length: match.range.location - cursor))
            result += converted + gap + newSymbol
            cursor = NSMaxRange(match.range)
        }
        result += ns.substring(from: cursor)
        return result
    }

    /// Gruppen: 1 Vorzeichen, 2 erste Zahl, 3 Strich der Spanne oder „ / “ (z. B. „640 / 2.870 kcal“), 4 zweite Zahl, 5 Einheit.
    /// GP-0348c: Gruppe 3 darf auch ein Wort „von|bis|und|of|to|and“ oder ein Pfeil „→“ sein („1.200 von 2.800 kcal“,
    /// „2.800 → 3.000 kcal“), aber nur, wenn direkt dahinter eine Zahl mit „kcal“ steht. Vorher stand die erste Zahl
    /// als kcal-Wert mit dem Zeichen „kJ“ da. „3 von 5 Tagen“, „70 bis 75 kg“ und Uhrzeiten bleiben, wie sie waren.
    private static let pattern: NSRegularExpression = try! NSRegularExpression(pattern: patternSource(rangeWords: true))
    private static let patternWithoutRangeWords: NSRegularExpression =
        try! NSRegularExpression(pattern: patternSource(rangeWords: false))

    /// Quelle des Musters. `rangeWords: false` ergibt Zeichen für Zeichen das Muster vor GP-0348c (nur Strich und „/“);
    /// die Tests vergleichen damit Satz für Satz, dass sich außer den Wort-Spannen nichts ändert.
    static func patternSource(rangeWords: Bool) -> String {
        // \u00A0 und \u202F: geschützte Leerzeichen, die Zahlenformate als Tausendertrenner oder vor der Einheit nutzen.
        // GP-0221: \u2019 und ' als Tausendertrenner der Schweiz („2’450 kcal“), sonst würde nur „450“ umgerechnet.
        let num = #"\d[\d.,\u00A0\u202F\u2019']*\d|\d"#
        var joiner = #"\s?[\u2013/-]\s?"#
        if rangeWords {
            // Nur vor „Zahl kcal“: Gewicht, Länge und Zahlen ohne Einheit („3 von 5 Tagen“) bleiben unberührt.
            let kcalAhead = #"(?=(?:"# + num + #")[ \u00A0\u202F]?kcal(?![\p{L}]))"#
            joiner += #"|[ \u00A0\u202F](?:von|bis|und|of|to|and)[ \u00A0\u202F]"# + kcalAhead
            joiner += #"|[ \u00A0\u202F]?\u2192[ \u00A0\u202F]?"# + kcalAhead
        }
        let first: String = #"(?<![\p{L}\d])([+\u2212-])?("# + num + #")"#
        let second: String = #"(?:("# + joiner + #")("# + num + #"))?"#
        return first + second + #"[ \u00A0\u202F]?(kcal|kg|cm)(?![\p{L}])"#
    }

    /// Zahl im Format der Sprache lesen („2.450“ und „72,5“ auf Deutsch, „2,450“ und „72.5“ auf Englisch).
    static func parse(_ text: String, locale: Locale) -> Double? {
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .decimal
        let cleaned = text.replacingOccurrences(of: "\u{202F}", with: formatter.groupingSeparator ?? "")
            .replacingOccurrences(of: "\u{00A0}", with: formatter.groupingSeparator ?? "")
            // GP-0221: Schweizer Hochkomma in beiden Schreibweisen wie der Trenner der Sprache behandeln.
            .replacingOccurrences(of: "\u{2019}", with: formatter.groupingSeparator ?? "")
            .replacingOccurrences(of: "'", with: formatter.groupingSeparator ?? "")
        return formatter.number(from: cleaned)?.doubleValue
    }

    /// Wert und Einheit getrennt (Kacheln mit kleiner Einheit daneben): „2.400–2.700“ + „kcal“ → „10.042–11.297“ + „kJ“.
    static func split(value: String, unit: String) -> (value: String, unit: String) {
        guard ["kg", "cm", "kcal"].contains(unit), !isDefault else { return (value, unit) }
        let joined = localize(value + " " + unit)
        guard let space = joined.lastIndex(of: " ") else { return (value, unit) }
        return (String(joined[..<space]), String(joined[joined.index(after: space)...]))
    }
}
