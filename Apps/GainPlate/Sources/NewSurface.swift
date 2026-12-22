import Foundation

/// Neuaufbau (Inhaber 4.12.2026, Paket P0): Schalter für die neue, schmale Oberfläche.
/// Alte Bereiche werden abgeschaltet, nicht gelöscht; Fassung 1 (454eb830) bleibt so jederzeit zurückholbar.
/// GP-0370 (22.12.2026): Es gibt nur noch EINE gültige Fassung (neue Oberfläche, Stufe 2, „Kreide und Kobalt“). In jeder
/// ausgelieferten App (TestFlight und App Store, also ohne DEBUG) ist sie immer an, auch wenn auf dem Gerät noch ein altes
/// „aus“ gespeichert ist. Vorher hätte die App-Store-Fassung die alte orange Oberfläche gezeigt.
/// Nur in Entwicklungs-Läufen (Tests, Bilder) schaltet das Startargument `-newSurface YES`.
enum NewSurface {
    static let defaultsKey = "newSurface"
    /// Freigabe für alle (P16): in jeder ausgelieferten Fassung an.
    static let released: Bool = isReleased(debugBuild: isDebugBuild)

    static var isDebugBuild: Bool {
        #if DEBUG
        return true
        #else
        return false
        #endif
    }

    /// Reine Regel (prüfbar): nur Entwicklungs-Läufe kennen noch den Schalter.
    static func isReleased(debugBuild: Bool) -> Bool { !debugBuild }

    static var isOn: Bool { isOn(defaults: .standard) }

    /// Ab-Werk-Wert ohne gespeicherte Wahl: ausgelieferte Fassungen EIN, Entwicklungs-Läufe (Tests, Bilder) AUS.
    static var testDefault: Bool { released }

    static func isOn(defaults: UserDefaults, fallback: Bool = NewSurface.testDefault,
                     released: Bool = NewSurface.released) -> Bool {
        // Startargument `-newSurface YES` kommt als Text „YES“, nicht als Wahrheitswert: darum `bool(forKey:)`,
        // das beides versteht. Nur wenn nichts gespeichert ist, gilt der Ab-Werk-Wert (Fehler bis 5.12. 18 Uhr UTC:
        // Bilder und UI-Läufe zeigten trotz Startargument die alte Oberfläche).
        released || (defaults.object(forKey: defaultsKey) == nil ? fallback : defaults.bool(forKey: defaultsKey))
    }

    /// Reiter der neuen Oberfläche: Heute, Fortschritt, Profil (Tagebuch geht in Heute auf).
    static let tabs: [String] = ["today", "progress", "profile"]
    /// Reiter der Fassung 1.
    static let legacyTabs: [String] = ["today", "diary", "progress", "profile"]

    /// GP-0294 (Soll-Video 9.12.2026, Paket 4): in Stufe 2 vier Reiter, damit der Foto-Knopf in der Mitte steht.
    static let stage2Tabs: [String] = ["today", Z2MealsTab.tabID, "progress", "profile"]

    static func visibleTabs(on: Bool, mealsTab: Bool = Z2MealsTab.isOn()) -> [String] {
        guard on else { return legacyTabs }
        return mealsTab ? stage2Tabs : tabs
    }

    /// Ein Sprung auf einen abgeschalteten Reiter landet auf „Heute“ (dort steht künftig die Eintragsliste).
    static func resolvedTab(_ requested: String, on: Bool, mealsTab: Bool = Z2MealsTab.isOn()) -> String {
        visibleTabs(on: on, mealsTab: mealsTab).contains(requested) ? requested : "today"
    }
}

/// D66: Merker der neuen Oberfläche, die „Alles löschen“ mit zurücksetzt (seit GP-0344 auch den Schalter selbst, `AppDataWipe`).
enum NewSurfacePrefs {
    static let barcodeIntroKey = "ns.barcodeIntroSeen"
    static let kcalShowsEatenKey = "ns.kcalShowsEaten"
    /// D54: Kurzanleitung vor dem ersten Foto schon gesehen.
    static let photoIntroKey = "ns.photoIntroSeen"
    static let allKeys: [String] = [barcodeIntroKey, kcalShowsEatenKey, photoIntroKey, Z2TodayOneCard.openKey]

    /// D54: Kurzanleitung nur auf der neuen Oberfläche und nur, bis sie einmal mit „Verstanden“ geschlossen wurde.
    /// D82: Einweisungen (Foto-Kurzanleitung, Strichcode) wieder zeigen; „Hinweise wieder zeigen“ in der Hilfe.
    static func resetIntros(defaults: UserDefaults = .standard) {
        defaults.removeObject(forKey: photoIntroKey)
        defaults.removeObject(forKey: barcodeIntroKey)
    }

    /// GP-0345 (K2): Mit dem Vorschau-Schalter „Foto-Kurzanleitung überspringen“ entfällt sie (ab Werk aus).
    static func needsPhotoIntro(newSurface: Bool = NewSurface.isOn, defaults: UserDefaults = .standard) -> Bool {
        newSurface && !defaults.bool(forKey: photoIntroKey) && !Z2PreviewFlags.skipPhotoIntro(defaults: defaults)
    }
}
