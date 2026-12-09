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
    static func meals(defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: mealsKey) }
    static func profileGroups(defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: profileGroupsKey) }
    static func weightStrip(defaults: UserDefaults = .standard) -> Bool { defaults.bool(forKey: weightStripKey) }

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
