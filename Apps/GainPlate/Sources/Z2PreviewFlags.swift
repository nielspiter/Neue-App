import Foundation

/// GP-0321 (Koordinator 9.12.): Bildschirme nach Platz 1 der Auswahl, jeweils als eigener Punkt in der Seite „Vorschau“.
/// Ab Werk aus; ohne Schalter bleibt alles, wie es ist. Niels vergleicht am Gerät und wählt.
enum Z2PreviewFlags {
    /// Startseite Platz 1: Kapsel „Noch x“ und „Sollbereich ändern“ an der Sollbereich-Karte, Serie neben der Datumszeile.
    static let homeKey = "gp.preview.home"
    /// Mahlzeiten Platz 1: Balken je Mahlzeit (wie viel vom Rest sie deckt).
    static let mealsKey = "gp.preview.meals"
    /// Profil Platz 1: Gruppentitel in der neuen Reihenfolge.
    static let profileGroupsKey = "gp.preview.profileGroups"
    /// Fortschritt: Gewichtsstrecke Start, Jetzt, Ziel (Satz B).
    static let weightStripKey = "gp.preview.weightStrip"

    static func home(defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: homeKey) }
    /// Balken je Mahlzeit: in Platz 1 und Platz 2 der Mahlzeiten.
    static func meals(defaults: UserDefaults = .standard) -> Bool { mealsVariant(defaults: defaults) != .standard }

    /// GP-0329: Mahlzeiten in der Vorschau als Auswahl Bisher / Platz 1 / Platz 2 („Was passt in den Rest“, Satz B:
    /// großes Band „Heute noch offen“ oben, Balken je Mahlzeit). Ein früher gesetzter Schalter zählt als Platz 1.
    enum MealsVariant: String, CaseIterable {
        case standard, rank1, rank2, rank3

        var titleKey: String {
            switch self {
            case .standard: return "gp318.look.current"
            case .rank1: return "gp329.meals.rank1"
            case .rank2: return "gp329.meals.rank2"
            case .rank3: return "gp335.meals.rank3"
            }
        }
    }

    static let mealsVariantKey = "gp.preview.mealsVariant"

    static func mealsVariant(defaults: UserDefaults = .standard) -> MealsVariant {
        if let raw = defaults.string(forKey: mealsVariantKey), let variant = MealsVariant(rawValue: raw) { return variant }
        return defaults.bool(forKey: mealsKey) ? .rank1 : .standard
    }
    /// „Profil: Platz 1“ aktiv (Gruppentitel). Seit GP-0327 eine der drei Profil-Fassungen der Vorschau.
    static func profileGroups(defaults: UserDefaults = .standard) -> Bool { profileVariant(defaults: defaults) == .rank1 }

    /// GP-0327 (Niels: „Da brauche ich noch Varianten“): Profil in der Vorschau als Auswahl Bisher / Platz 1 / Platz 2.
    enum ProfileVariant: String, CaseIterable {
        case standard, rank1, rank2, rank3, rank4, rank5

        var titleKey: String {
            switch self {
            case .standard: return "gp318.look.current"
            case .rank1: return "gp327.profile.rank1"
            case .rank2: return "gp327.profile.rank2"
            case .rank3: return "gp332.profile.rank3"
            case .rank4: return "gp333.profile.rank4"
            case .rank5: return "gp333.profile.rank5"
            }
        }
    }

    static let profileVariantKey = "gp.preview.profileVariant"

    /// Gewählte Fassung; ein früher gesetzter Schalter „Profil: Platz 1“ zählt als Platz 1.
    static func profileVariant(defaults: UserDefaults = .standard) -> ProfileVariant {
        if let raw = defaults.string(forKey: profileVariantKey), let variant = ProfileVariant(rawValue: raw) { return variant }
        return defaults.bool(forKey: profileGroupsKey) ? .rank1 : .standard
    }
    static func weightStrip(defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: weightStripKey) }

    /// GP-0338 (Paket 7 „Ringe teils durch Balken ersetzen“): kleine Nährwert-Ringe (Heute, Lebensmittel-Detail) als
    /// Balken; die Wochenleiste zeigt dann Balken, wenn dort „Bisher“ gewählt ist.
    static let fewerRingsKey = "gp.preview.fewerRings"
    static func fewerRings(defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: fewerRingsKey) }

    /// Wochenleiste mit „weniger Ringe“: „Bisher“ wird zu Balken, eine ausdrücklich gewählte Form bleibt.
    static func effectiveWeekStyle(_ style: WeekStyle, fewerRings: Bool) -> WeekStyle {
        style == .standard && fewerRings ? .bars : style
    }

    /// GP-0339 (Befund „erkennt man Cal AI“): eigener Ergebnis-Kopf für Foto-Ergebnis, Such-Detail und Strichcode
    /// (Zahl links, Spanne als Band, Nährwerte als ein geteilter Balken, Gesundheitswert als Satzzeile).
    static let resultHeadKey = "gp.preview.resultHead"
    static func resultHead(defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: resultHeadKey) }

    /// GP-0340 (Befund „erkennt man Cal AI“): Eintragen-Blatt mit Foto als großem Hauptknopf, darunter drei Zeilen
    /// mit kurzer Erklärung und „Zuletzt“ als Liste statt 2×2-Kacheln.
    static let entrySheetKey = "gp.preview.entrySheet"
    static func entrySheet(defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: entrySheetKey) }

    /// GP-0341 (Entscheidung offen, Niels): ein einziges „Zunehmen“ statt der Unterziele Muskeln / Zunehmen / Beides.
    /// Neue Pläne mit „Aufbauen“ rechnen dann wie „Muskeln aufbauen“ (300 kcal Überschuss, 0,25 kg je Woche, aus
    /// `GainPlan.make`); die Tempo-Frage mit drei Stufen entfällt; Plan-Angaben und Profil nennen nur „Zunehmen“.
    /// Wirkt nur bei einem neuen Fragebogen („Fragen neu beantworten“); ein bestehender Plan behält seine Zahlen.
    static let singleGainKey = "gp.preview.singleGain"
    static func singleGain(defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: singleGainKey) }

    /// GP-0336 (Fortschritt Platz 3 „Fünf Messstreifen“): eine Karte mit fünf Streifen statt Wegkarte, Veränderungen,
    /// Energiebilanz und BMI-Karte.
    static let measureStripsKey = "gp.preview.measureStrips"
    static func measureStrips(defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: measureStripsKey) }

    /// GP-0333 (Paket 7 „nicht wie Cal AI“): Wochenleiste mit kleinem Balken je Tag statt Ring um die Zahl.
    static let weekBarsKey = "gp.preview.weekBars"
    static func weekBars(defaults: UserDefaults = .standard) -> Bool { weekStyle(defaults: defaults) == .bars }

    /// GP-0334 (Kalender Platz 4 „Woche als Kapseln“): Wochenleiste als Auswahl Bisher / Balken / Kapseln.
    /// Kapseln: jeder Tag eine hohe Kapsel mit Kürzel und Zahl, Haken an Tagen mit Einträgen (keine Wertung).
    enum WeekStyle: String, CaseIterable {
        case standard, bars, capsules

        var titleKey: String {
            switch self {
            case .standard: return "gp318.look.current"
            case .bars: return "gp334.week.bars"
            case .capsules: return "gp334.week.capsules"
            }
        }
    }

    static let weekStyleKey = "gp.preview.weekStyle"

    /// Gewählte Fassung; ein früher gesetzter Schalter „Wochenleiste mit Balken“ zählt als Balken.
    static func weekStyle(raw: String?, legacyBars: Bool) -> WeekStyle {
        if let raw, let style = WeekStyle(rawValue: raw) { return style }
        return legacyBars ? .bars : .standard
    }

    static func weekStyle(defaults: UserDefaults = .standard) -> WeekStyle {
        weekStyle(raw: defaults.string(forKey: weekStyleKey), legacyBars: defaults.bool(forKey: weekBarsKey))
    }

    /// Kapsel „Noch x“ (Platz 1): unter dem Bereich bis zur unteren Grenze, im Bereich bis zur oberen; darüber keine.
    static func capsuleKcal(eaten: Double, in range: Z2TargetRange.Range) -> Double? {
        if eaten < range.low { return range.low - eaten }
        if eaten <= range.high { return range.high - eaten }
        return nil
    }

    /// Balken je Mahlzeit (Mahlzeiten Platz 1): Anteil des heute noch freien Rests, den die Mahlzeit deckt (0…1);
    /// nil ohne Rest (kein Sollbereich, Schutzfall, zahlenarm, Rest 0).
    static func mealShare(kcal: Double, room: Double?) -> Double? {
        guard let room, room > 0, kcal > 0 else { return nil }
        return min(kcal / room, 1)
    }
}
