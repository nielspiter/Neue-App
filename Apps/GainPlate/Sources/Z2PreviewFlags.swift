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

    /// Startseite Platz 1 aktiv (Kapsel, „Sollbereich ändern“, Serie neben der Datumszeile): in „Platz 1“ und in
    /// „Platz 1, Woche ganz oben“. Ein früher gesetzter Schalter zählt als „Platz 1“.
    static func home(defaults: UserDefaults = .standard) -> Bool { homeVariant(defaults: defaults) != .standard }

    /// GP-0353 (Bündel 12): „Heute“ in der Vorschau als eine Auswahl Bisher / Platz 1 / Platz 1 mit der Wochenleiste
    /// ganz oben (über der Kopfzeile statt direkt darunter). Wirkt nur mit dem neuen Kopf (`Z2TodayHead`, Stufe 2).
    enum HomeVariant: String, CaseIterable {
        case standard, rank1, weekTop

        var titleKey: String {
            switch self {
            case .standard: return "gp318.look.current"
            case .rank1: return "gp353.home.rank1"
            case .weekTop: return "gp353.home.weekTop"
            }
        }
    }

    static let homeVariantKey = "gp.preview.homeVariant"

    /// Gewählte Fassung; ohne Wert zählt der frühere Schalter „Heute: Platz 1“.
    static func homeVariant(defaults: UserDefaults = .standard) -> HomeVariant {
        if let raw = defaults.string(forKey: homeVariantKey), let variant = HomeVariant(rawValue: raw) { return variant }
        return defaults.bool(forKey: homeKey) ? .rank1 : .standard
    }

    /// Wochenleiste ganz oben auf „Heute“: nur mit dem neuen Kopf (neue Oberfläche, Stufe 2) und der Fassung „Woche ganz oben“.
    static func weekOnTop(defaults: UserDefaults = .standard) -> Bool {
        Z2TodayHead.isOn(defaults: defaults) && homeVariant(defaults: defaults) == .weekTop
    }
    /// Balken je Mahlzeit: in Platz 1 und Platz 2 der Mahlzeiten.
    static func meals(defaults: UserDefaults = .standard) -> Bool { mealsVariant(defaults: defaults) != .standard }

    /// GP-0329: Mahlzeiten in der Vorschau als Auswahl Bisher / Platz 1 / Platz 2 („Was passt in den Rest“, Satz B:
    /// großes Band „Heute noch offen“ oben, Balken je Mahlzeit). Ein früher gesetzter Schalter zählt als Platz 1.
    enum MealsVariant: String, CaseIterable {
        case standard, rank1, rank2

        var titleKey: String {
            switch self {
            case .standard: return "gp318.look.current"
            case .rank1: return "gp329.meals.rank1"
            case .rank2: return "gp329.meals.rank2"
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

    /// GP-0327 (Niels: „Da brauche ich noch Varianten“): Profil in der Vorschau als eine Auswahl.
    /// GP-0352 (Bündel 11, Koordinator): aufgeräumt auf vier klar benannte Reihenfolgen neben „Bisher“: „Plan zuerst“,
    /// „Ich zuerst“, „Alltag zuerst“, „Hilfe zuerst“. Alle haben dieselben Zeilen, „Alle Daten löschen“ steht immer
    /// unten. Die früheren Fassungen Platz 2, Platz 3 und „Nur zwei Gruppen“ hatten fast dieselbe Reihenfolge wie
    /// Platz 1; ein dort gespeicherter Wert wird als „Plan zuerst“ gelesen.
    enum ProfileVariant: String, CaseIterable {
        case standard, rank1, me, everyday, rank4

        var titleKey: String {
            switch self {
            case .standard: return "gp318.look.current"
            case .rank1: return "gp327.profile.rank1"
            case .me: return "gp352.profile.me"
            case .everyday: return "gp352.profile.everyday"
            case .rank4: return "gp333.profile.rank4"
            }
        }

        /// Gespeicherte Werte der früheren Fassungen (GP-0327, GP-0332, GP-0333), heute „Plan zuerst“.
        static let retiredRawValues: Set<String> = ["rank2", "rank3", "rank5"]

        /// Liest auch frühere Werte: Platz 2, Platz 3 und „Nur zwei Gruppen“ werden zu „Plan zuerst“.
        static func stored(_ raw: String) -> ProfileVariant? {
            if let variant = ProfileVariant(rawValue: raw) { return variant }
            return retiredRawValues.contains(raw) ? .rank1 : nil
        }
    }

    static let profileVariantKey = "gp.preview.profileVariant"

    /// Gewählte Fassung; ein früher gesetzter Schalter „Profil: Platz 1“ zählt als „Plan zuerst“.
    static func profileVariant(defaults: UserDefaults = .standard) -> ProfileVariant {
        if let raw = defaults.string(forKey: profileVariantKey), let variant = ProfileVariant.stored(raw) { return variant }
        return defaults.bool(forKey: profileGroupsKey) ? .rank1 : .standard
    }
    static func weightStrip(defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: weightStripKey) }

    /// GP-0333 (Paket 7, eigene Wochenleiste): Wochenleiste mit kleinem Balken je Tag statt Ring um die Zahl.
    static let weekBarsKey = "gp.preview.weekBars"
    static func weekBars(defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: weekBarsKey) }

    /// GP-0345 (K2, Papier „Erste fünf Minuten“): Foto-Kurzanleitung vor dem ersten Foto überspringen. Ab Werk aus; die
    /// Tipps stehen auch in der Kamera, die Zustimmung zur KI-Auswertung kommt weiter vor dem ersten Senden.
    static let skipPhotoIntroKey = "gp.preview.skipPhotoIntro"
    static func skipPhotoIntro(defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: skipPhotoIntroKey) }

    /// GP-0351 (Bündel 10, Soll-Abgleich Video 7): drei Vorschau-Punkte, ab Werk aus. Sie wirken nur in der neuen
    /// Oberfläche mit Stufe 2; Feld 2 und Fortschritt nur ohne Sollbereich (mit Sollbereich gibt es beides schon).
    /// Feld 2 „Nährwerte“ (nur zur Orientierung) auf „Heute“ auch ohne Sollbereich, getrennt von der Bilanz.
    static let macroFieldKey = "gp.preview.macroField"
    /// Mahlzeiten: Abschnitt „Zuletzt gegessen“ zwischen „Passt noch in deinen Tag“ und den Tageszeiten.
    static let mealsRecentKey = "gp.preview.mealsRecent"
    /// Fortschritt: Ziel mit Tagesziel oben und „Alle Zahlen“ am Ende auch ohne Sollbereich.
    static let progressGoalKey = "gp.preview.progressGoal"

    static func macroField(defaults: UserDefaults = .standard) -> Bool {
        Z2Balance.isOn(defaults: defaults) && !Z2TargetRange.isOn(defaults: defaults) && defaults.bool(forKey: macroFieldKey)
    }
    static func mealsRecent(defaults: UserDefaults = .standard) -> Bool {
        Z2MealsTab.isOn(defaults: defaults) && defaults.bool(forKey: mealsRecentKey)
    }
    static func progressGoal(defaults: UserDefaults = .standard) -> Bool {
        Z2Balance.isOn(defaults: defaults) && !Z2TargetRange.isOn(defaults: defaults) && defaults.bool(forKey: progressGoalKey)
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
