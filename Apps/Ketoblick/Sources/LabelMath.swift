import Foundation

/// Netto-Kohlenhydrate aus den Angaben einer Packung.
enum LabelCarbs {
    enum Kind: String, CaseIterable {
        /// Europa: „Kohlenhydrate“ stehen schon ohne Ballaststoffe da.
        case available
        /// USA und Kanada: „Total Carbohydrate“ enthält die Ballaststoffe noch.
        case total

        /// Übliche Etikett-Art im Land des Nutzers.
        static func usual(region: String) -> Kind { ["US", "CA"].contains(region.uppercased()) ? .total : .available }
    }

    static func net(carbs: Double, fiber: Double, kind: Kind) -> Double {
        LabelValues(kind: kind, carbs: carbs, fiber: fiber).net
    }
}

/// Gedruckte Werte und der Weg zum Netto-Wert. Dieselbe Regel wie im Vermittler (`labelNetCarbs` in `keto.ts`):
/// Erythrit ganz abziehen, alle anderen Zuckeralkohole (Maltit, Isomalt, Sorbit, Xylit, unbekannt) nur zur Hälfte,
/// Allulose nur beim Gesamtwert der USA. Quellen (nur Suchauszug): UCSF Diabetes Teaching Center „Counting Sugar Alcohols“;
/// Verordnung (EU) Nr. 1169/2011, Anhang XIV (Polyole 2,4 kcal je g, Erythrit 0); FDA-Leitfaden zu Allulose 2020.
struct LabelValues: Equatable {
    var kind: LabelCarbs.Kind
    var carbs: Double
    var fiber: Double = 0
    var sugarAlcohols: Double = 0
    var erythritol: Double = 0
    var allulose: Double = 0

    private var allSugarAlcohols: Double { max(sugarAlcohols, erythritol, 0) }
    var minusFiber: Double { kind == .total ? max(fiber, 0) : 0 }
    var minusErythritol: Double { max(erythritol, 0) }
    /// Zuckeralkohole außer Erythrit; abgezogen wird die Hälfte.
    var otherSugarAlcohols: Double { allSugarAlcohols - minusErythritol }
    var minusOthers: Double { otherSugarAlcohols / 2 }
    var minusAllulose: Double { kind == .total ? max(allulose, 0) : 0 }

    var net: Double { max(carbs - minusFiber - minusErythritol - minusOthers - minusAllulose, 0) }
    /// Es wurde etwas abgezogen: Dann zeigt die App den Rechenweg.
    var isReduced: Bool { minusFiber + minusErythritol + minusOthers + minusAllulose > 0 }
    /// Teile, die im Kohlenhydrat-Wert stecken, können nicht größer sein als er. In den USA ist jeder Wert je Portion auf ganze Gramm
    /// gerundet, zusammen kann das bis zu 2 g ausmachen.
    func isPlausible(perServing: Bool = true) -> Bool {
        minusFiber + allSugarAlcohols + minusAllulose <= carbs + (kind == .total && perServing ? 2 : 0.5)
    }
}

/// Zahlen, wie sie auf Packungen stehen: mit Komma oder Punkt, auch „<0,5“.
enum GramText {
    static func parse(_ text: String) -> Double? {
        var clean = text.filter { !$0.isWhitespace }.lowercased()
        if clean.hasSuffix("g") { clean.removeLast() }
        // „weniger als 0,5“ zählt als 0,5, nie als 0.
        if let first = clean.first, "<≤".contains(first) { clean.removeFirst() }
        clean = clean.replacingOccurrences(of: ",", with: ".")
        guard !clean.isEmpty, clean.allSatisfy({ "0123456789.".contains($0) }), clean.filter({ $0 == "." }).count <= 1,
              let value = Double(clean), value <= 5000 else { return nil }
        return value
    }

    /// Bis zu zwei Nachkommastellen in der Schreibweise des Landes.
    static func text(_ value: Double, locale: Locale = .current) -> String {
        value.formatted(.number.precision(.fractionLength(0...2)).grouping(.never).locale(locale))
    }
}

/// Eingaben im Blatt „Selbst eintragen“, vom Etikett. Reine Rechnung, damit sie sich prüfen lässt.
struct LabelEntry: Equatable {
    enum Basis: String, CaseIterable { case per100, perPortion }
    enum SugarAlcohol: String, CaseIterable {
        /// Nur Erythrit: ganz abziehen.
        case erythritol
        /// Maltit, andere, gemischt oder unbekannt: zur Hälfte.
        case other
    }

    var kind: LabelCarbs.Kind
    var basis: Basis
    var carbs = ""
    var fiber = ""
    var sugarAlcohols = ""
    var sugarAlcohol = SugarAlcohol.other
    /// Gegessene Menge in Gramm; nur bei „je 100 g“ nötig.
    var grams = ""
    /// Zahl der gegessenen Portionen; nur bei „je Portion“.
    var portions = "1"

    init(region: String) {
        kind = LabelCarbs.Kind.usual(region: region)
        // In Europa ist nur die Spalte „je 100 g“ Pflicht, in den USA „je Portion“.
        basis = kind == .available ? .per100 : .perPortion
    }

    /// Ein leeres Nebenfeld heißt 0, ein unlesbares nicht.
    private static func optional(_ text: String) -> Double? {
        text.trimmingCharacters(in: .whitespaces).isEmpty ? 0 : GramText.parse(text)
    }

    /// Umrechnung auf die gegessene Menge; `nil`, solange die Menge fehlt.
    var factor: Double? {
        guard basis == .per100 else {
            guard let portions = GramText.parse(portions), portions > 0 else { return nil }
            return portions
        }
        guard let grams = GramText.parse(grams), grams > 0 else { return nil }
        return grams / 100
    }

    /// Warum es noch keinen Wert gibt. Steht im Blatt, damit „Speichern“ nie ohne Erklärung grau ist.
    enum Problem: String, CaseIterable { case carbs, amount, portions, number, over100, conflict }

    var problem: Problem? {
        func isEmpty(_ text: String) -> Bool { text.trimmingCharacters(in: .whitespaces).isEmpty }
        if isEmpty(carbs) { return .carbs }
        guard let value = GramText.parse(carbs), Self.optional(fiber) != nil, Self.optional(sugarAlcohols) != nil else { return .number }
        if factor == nil { return basis == .per100 ? .amount : .portions }
        if basis == .per100, value > 100 { return .over100 }
        return values == nil ? .conflict : nil
    }

    /// Werte für die gegessene Menge; `nil`, solange etwas fehlt oder nicht stimmen kann.
    var values: LabelValues? {
        guard let factor, let carbs = GramText.parse(carbs), let fiber = Self.optional(fiber),
              let polyols = Self.optional(sugarAlcohols) else { return nil }
        if basis == .per100, carbs > 100 { return nil }
        let printed = LabelValues(kind: kind, carbs: carbs, fiber: fiber, sugarAlcohols: polyols,
                                  erythritol: sugarAlcohol == .erythritol ? polyols : 0)
        guard printed.isPlausible(perServing: basis == .perPortion) else { return nil }
        return LabelValues(kind: kind, carbs: carbs * factor, fiber: fiber * factor, sugarAlcohols: polyols * factor,
                           erythritol: printed.erythritol * factor)
    }

    /// Netto-Kohlenhydrate, auf ein Zehntel gerundet.
    var net: Double? { values.map { ($0.net * 10).rounded() / 10 } }
}
