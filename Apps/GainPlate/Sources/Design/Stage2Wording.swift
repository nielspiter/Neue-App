import Foundation

/// GP-0025 (D200, Nr. 11 und 13): Wortwahl der Stufe 2. Mit dem Schalter `surfaceStage2` stehen im Blatt „Eintragen“
/// Tätigkeitswörter („Foto machen“, „Strichcode scannen“ …) und überall „Merken/Gemerkt“ statt „Speichern/Gespeichert“.
/// Reine Zuordnung von Schlüsseln, ohne SwiftUI. Die Stufe-1-Schlüssel bleiben unverändert; die Stufe-2-Fassung heißt
/// `s2.<Schlüssel>`. Die feste Reihenfolge der sechs Wege (D115) ändert sich nicht.
enum Stage2Wording {
    /// Schlüssel, für die es in Stufe 2 eine eigene Fassung `s2.<Schlüssel>` gibt.
    static let switched: [String] = {
        var keys: [String] = NewEntryChoice.allCases.flatMap { ["np45.choice.\($0.rawValue)", "np45.choice.\($0.rawValue).d"] }
        keys += ["ns.search.saved", "ns.search.tab.saved", "ns.search.emptyIdle", "ns.search.offline", "ns.search.save",
                 "ns.search.unsave", "ns.detail.save", "ns.detail.unsave", "ns.search.saved.empty", "ns.saved.removed",
                 "ns.help.ownFoods.where", "ns.help.ownFoods.extra",
                 "ns.help3.map.body", "ns.help3.logging.where", "ns.help3.logging.body",
                 "ns.help3.diary.title", "ns.help3.diary.body"]
        // GP-0058 (D228): Wo-Zeilen mit den Profil-Gruppen und dem Weg über „Foto › Eintragen“, Hilfe-Texte mit Merken/Gemerkt.
        keys += ["ns.help3.diary.where", "ns.help3.weekly.where", "ns.help3.data.where", "ns.help3.subscription.where",
                 "ns.help3.protection.where", "help3.shortcuts.body",
                 "ns.help.protein.where", "ns.help.macros.where", "ns.help.weighing.where", "ns.help.goalGain.where",
                 "ns.help.goalMaintain.where", "ns.help.goalLose.where", "ns.help.loseSafety.where",
                 "ns.help.training.where", "ns.help.barcode.where", "ns.help.health.where", "ns.help.reminders.where",
                 "ns.help.backup.where", "p8.help.reminders.body", "p8.help.ownFoods.title", "p8.help.ownFoods.body"]
        // GP-0195: Wege der Stufe 2 nach GP-0194 („Weitere Einstellungen“) und GP-0180 (Training auf Fortschritt).
        keys += ["ns.help.programStyles.where", "ns.help.weekBudget.where", "ns.help.weekPlan.where",
                 "program.guided.d", "recipes.hidden", "setup.exclude.body", "ideas.paused", "lib7.search.favorites.footer",
                 "g29.weekly.locked", "own4.ei.manage.d", "dec5.budget.training.off", "dec5.quick.alcoholWhere",
                 "astra1.today.fewNumbers", "p8.health.point.later", "p8.health.none"]
        // GP-0200: Hilfe-Artikel „Abo“ mit dem Weg der Stufe 2 (Gutschein unter Profil › Ich › Abo).
        keys += ["help3.subscription.body"]
        return keys
    }()

    /// Ist Stufe 2 an? (Ab Werk aus.)
    static var isOn: Bool { SurfaceStyle.isStage2() }

    /// Schlüssel für diese Fassung: mit Stufe 2 die `s2.`-Fassung (falls es sie gibt), sonst unverändert.
    static func key(_ base: String, on: Bool = Stage2Wording.isOn) -> String {
        on && switched.contains(base) ? "s2." + base : base
    }
}
