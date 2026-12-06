import Foundation
import SwiftData

// GP-0055 (D225): leere Zustände in Stufe 2 (erster Start ohne Einträge). Reine Auswahl von Schlüsseln ohne SwiftUI.
// Alle Sätze nennen keine Zahl, kein Ziel, keinen Wert; sie gelten damit auch im Schutzfall und in der zahlenarmen Ansicht.
// Stufe 1 bleibt unverändert: ohne `stage2` liefern alle Funktionen den bisherigen Schlüssel.
enum Z2EmptyStates {
    /// Heute ohne Mahlzeit: Stufe 2 mit freundlichem Satz ohne Druck.
    static func todayKey(stage2: Bool) -> String { stage2 ? "s2.nt3.empty" : "nt3.empty" }

    /// Karte „Tage mit Einträgen“: bei null Tagen ein Hinweis statt „0 von 7“ (keine Zahl, die wie ein Stand wirkt).
    static func showsDaysEmptyHint(days: Int) -> Bool { days <= 0 }

    /// Satz des Wochenrückblicks ohne Einträge in der letzten Woche.
    static let weekReviewEmptyKey: String = "s2.weekReview.empty"

    /// Alle Schlüssel der leeren Zustände (für die Prüfung der „ca.“-Zahl und der Schutzregeln).
    static let keys: [String] = ["s2.nt3.empty", "s2.days.empty", "s2.weekReview.empty", "s2.ns.search.saved.empty"]
}

extension ScreenshotSupport {
    /// `-shotEmpty YES` (nur mit `-shotStage`, zusammen mit `-seedDemo YES` für den Plan): Tagebuch, Gewichte und
    /// Gemerktes werden nach dem Füllen wieder geleert, der Plan bleibt. So entsteht „erster Start ohne Einträge“.
    /// Ab Werk ohne Wirkung.
    static func emptyEntriesIfRequested(context: ModelContext) {
        let defaults = UserDefaults.standard
        guard defaults.string(forKey: "shotStage") != nil, defaults.bool(forKey: "shotEmpty") else { return }
        GainPlateStore.deleteAll(in: context)
    }

    /// `-shotWeekReview YES` (nur mit `-shotStage`): Wochenrückblick auf „Fortschritt“ auch außerhalb von Sonntag/Montag,
    /// damit das Bild des leeren Zustands an jedem Tag entsteht. Ab Werk ohne Wirkung.
    nonisolated static var showsWeekReviewAnyDay: Bool {
        let defaults = UserDefaults.standard
        return defaults.string(forKey: "shotStage") != nil && defaults.bool(forKey: "shotWeekReview")
    }
}
