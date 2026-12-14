import Foundation

/// Paket ZK-0006: Entscheidet, ob oben im Ergebnis die Zeile „nach deinen Einstellungen“ steht.
/// Reine Funktion ohne Oberfläche. Sie rechnet das Ergebnis zweimal: mit dem Profil und mit der üblichen Auslegung
/// ohne eigene Wahl (Strenge „normal“, keine eigene Wahl bei strittigen Punkten, keine eigene Angabe je Zutat).
/// Die Zeile erscheint nur, wenn dabei die Einstufung mindestens einer Zutat anders ausfällt, nicht schon, weil
/// eine Einstellung gesetzt ist. Alles bleibt auf dem Gerät.
enum SettingsImpact {
    /// Was das Ergebnis verändert hat. Leer = keine Zeile.
    struct Reasons: OptionSet, Equatable {
        let rawValue: Int
        /// Strenge „streng“ stuft mindestens eine Zutat anders ein.
        static let strictness = Reasons(rawValue: 1)
        /// Eine eigene Wahl bei einem strittigen Punkt stuft mindestens eine Zutat anders ein.
        static let topicChoice = Reasons(rawValue: 2)
        /// Eine eigene Angabe zu einer Zutat (z. B. Antwort des Herstellers) stuft sie anders ein.
        static let ingredientChoice = Reasons(rawValue: 4)
    }

    /// Gründe, warum das Ergebnis von der üblichen Auslegung abweicht. Jeder Grund wird einzeln gegen die übliche
    /// Auslegung geprüft, damit sich zwei Einstellungen nicht gegenseitig verdecken.
    static func reasons(reading: LabelReading, overrides: [String: Override], profile: DietProfile,
                        lexicon: Lexicon = .shared) -> Reasons {
        var found: Reasons = []
        if profile.strictness == .strict,
           differs(reading, overrides: [:], profile: DietProfile(diets: profile.diets, strictness: .strict), lexicon: lexicon) {
            found.insert(.strictness)
        }
        if !profile.topics.isEmpty,
           differs(reading, overrides: [:], profile: DietProfile(diets: profile.diets, strictness: .normal, topics: profile.topics), lexicon: lexicon) {
            found.insert(.topicChoice)
        }
        if !overrides.isEmpty,
           differs(reading, overrides: overrides, profile: DietProfile(diets: profile.diets, strictness: .normal), lexicon: lexicon) {
            found.insert(.ingredientChoice)
        }
        return found
    }

    /// Soll die Zeile erscheinen?
    static func shouldShow(reading: LabelReading, overrides: [String: Override], profile: DietProfile,
                           lexicon: Lexicon = .shared) -> Bool {
        !reasons(reading: reading, overrides: overrides, profile: profile, lexicon: lexicon).isEmpty
    }

    /// Hinter dem Schalter: nur wenn die neue Oberfläche an ist (nie den Schlüssel roh lesen).
    static func shouldShowBehindSwitch(reading: LabelReading, overrides: [String: Override], profile: DietProfile,
                                       switchOn: Bool = NewSurface.isOn, lexicon: Lexicon = .shared) -> Bool {
        switchOn && shouldShow(reading: reading, overrides: overrides, profile: profile, lexicon: lexicon)
    }

    /// Ändert sich die Einstufung mindestens einer Zutat gegenüber der üblichen Auslegung ohne eigene Wahl?
    private static func differs(_ reading: LabelReading, overrides: [String: Override], profile: DietProfile,
                                lexicon: Lexicon) -> Bool {
        let base = DietProfile(diets: profile.diets, strictness: .normal)
        let mine = Rules.results(for: reading, overrides: overrides, profile: profile, lexicon: lexicon)
        let usual = Rules.results(for: reading, overrides: [:], profile: base, lexicon: lexicon)
        return zip(mine, usual).contains { a, b in
            profile.diets.contains { a.perDiet[$0]?.verdict != b.perDiet[$0]?.verdict }
        }
    }
}
