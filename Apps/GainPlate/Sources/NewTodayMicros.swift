import Foundation

/// Zweite Wisch-Karte auf „Heute“ (D22, Leitbild Cal AI): Ballaststoffe, Zucker und Natrium des Tages. Nur Werte, die
/// Einträge wirklich haben (Packung, Liste); fehlt ein Wert bei allen Einträgen, heißt das „nicht bekannt“, nie 0.
struct NewTodayMicros: Equatable {
    struct Value: Equatable {
        let key: String
        let titleKey: String
        /// Summe der bekannten Werte; nil = kein Eintrag nennt ihn.
        let amount: Double?
        let unit: String
        /// So viele Einträge des Tages haben keinen Wert (z. B. Foto-Schätzungen).
        let missing: Int
    }

    static let keys: [(key: String, titleKey: String, unit: String)] = [
        ("fiber", "ns.micro.fiber", "g"), ("sugars", "ns.micro.sugar", "g"), ("sodium", "ns.micro.sodium", "mg")
    ]

    let values: [Value]

    static func make(meals: [Meal]) -> NewTodayMicros {
        let lists: [[String: Double]] = meals.map(\.micros)
        return NewTodayMicros(values: keys.map { spec in
            let known: [Double] = lists.compactMap { $0[spec.key] }
            return Value(key: spec.key, titleKey: spec.titleKey, amount: known.isEmpty ? nil : known.reduce(0, +),
                         unit: spec.unit, missing: lists.count - known.count)
        })
    }

    /// „12 g“, „840 mg“ oder „–“.
    static func text(_ value: Value) -> String {
        guard let amount = value.amount else { return "–" }
        return "\(Int(amount.rounded())) \(value.unit)"
    }
}
