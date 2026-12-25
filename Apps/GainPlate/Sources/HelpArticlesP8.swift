import Foundation

/// Paket P8 (Nr. 46): weitere Hilfe-Artikel für alle drei Ziele (aufbauen, halten, abnehmen), damit die Hilfe etwa
/// 30 durchsuchbare Artikel hat. Texte unter `p8.help.<id>.title`, `.body` und `.where`, Deutsch und Englisch.
/// Wer was sieht, regelt `isVisible`: Artikel zum Abnehmen nur, wenn Abnehmen angeboten wird oder der Plan abnimmt;
/// im Schutzfall keine Artikel, die zu Zahlen, Wiegen, Tempo oder mehr Essen führen (gleiche Regel wie überall).
enum P8Help {
    /// Die Artikel dieses Pakets in fester Reihenfolge (nach den elf bisherigen).
    static let articles: [HelpCenter.Article] = [
        .energy, .protein, .macros, .weightTrend, .weighing, .goalGain, .goalMaintain, .goalLose, .loseSafety,
        .appetite, .training, .programStyles, .weekBudget, .barcode, .ownFoods, .weekPlan, .health, .reminders,
        .backup, .missedDays, .eatingOut
    ]

    /// Nur sichtbar, wenn Abnehmen angeboten wird (ohne Schutzfall) oder der Plan gerade abnimmt.
    static let loseArticles: Set<HelpCenter.Article> = [.goalLose, .loseSafety]

    /// Im Schutzfall ausgeblendet: Zahlen, Wiegen, Tempo, Verteilung und Tipps, mehr zu essen. Halten und Abnehmen
    /// gibt es im Schutzfall ohnehin nicht (`Protection.allowsMaintainPhase`, `allowsLosePhase`).
    static let hiddenInProtection: Set<HelpCenter.Article> = [
        .protein, .macros, .weightTrend, .weighing, .goalGain, .goalMaintain, .goalLose, .loseSafety, .appetite, .weekBudget
    ]

    static func isVisible(_ article: HelpCenter.Article, plan: GainPlan?, loseOffered: Bool = LoseRules.offered) -> Bool {
        // GP-0093: Artikel der Stufe 2 nur in Stufe 2 und nur, wo es die Funktion gibt.
        guard Z2Help.isVisible(article, plan: plan) else { return false }
        let protected: Bool = Protection(plan: plan).isActive
        if loseArticles.contains(article) {
            let losing: Bool = plan?.isLosing ?? false
            guard losing || (loseOffered && !protected) else { return false }
        }
        if protected, hiddenInProtection.contains(article) { return false }
        return true
    }

    static func symbol(_ article: HelpCenter.Article) -> String {
        switch article {
        case .energy: return "bolt"
        case .protein: return "dumbbell"
        case .macros: return "chart.pie"
        case .weightTrend: return "waveform.path.ecg"
        case .weighing: return "scalemass"
        case .goalGain: return "arrow.up.right"
        case .goalMaintain: return "equal"
        case .goalLose: return "arrow.down.right"
        case .loseSafety: return "shield.lefthalf.filled"
        case .appetite: return "fork.knife"
        case .training: return "figure.strengthtraining.traditional"
        case .programStyles: return "person.2"
        case .weekBudget: return "calendar.badge.clock"
        case .barcode: return "barcode.viewfinder"
        case .ownFoods: return "star"
        case .weekPlan: return "calendar"
        case .health: return "heart"
        case .reminders: return "bell"
        case .backup: return "lock.doc"
        case .missedDays: return "calendar.badge.exclamationmark"
        case .eatingOut: return "menucard"
        default: return Z2Help.symbol(article)
        }
    }

    static func title(_ article: HelpCenter.Article) -> String {
        switch article {
        case .energy: return T("p8.help.energy.title")
        case .protein: return T("p8.help.protein.title")
        case .macros: return T("p8.help.macros.title")
        case .weightTrend: return T("p8.help.weightTrend.title")
        case .weighing: return T("p8.help.weighing.title")
        case .goalGain: return T("p8.help.goalGain.title")
        case .goalMaintain: return T("p8.help.goalMaintain.title")
        case .goalLose: return T("p8.help.goalLose.title")
        case .loseSafety: return T("p8.help.loseSafety.title")
        case .appetite: return T("p8.help.appetite.title")
        case .training: return T("p8.help.training.title")
        case .programStyles: return T("p8.help.programStyles.title")
        case .weekBudget: return T("p8.help.weekBudget.title")
        case .barcode: return T("p8.help.barcode.title")
        case .ownFoods: return NewSurface.isOn ? T(Stage2Wording.key("p8.help.ownFoods.title")) : T("p8.help.ownFoods.title")
        case .weekPlan: return T("p8.help.weekPlan.title")
        case .health: return T("p8.help.health.title")
        case .reminders: return T("p8.help.reminders.title")
        case .backup: return T("p8.help.backup.title")
        case .missedDays: return T("p8.help.missedDays.title")
        case .eatingOut: return T("p8.help.eatingOut.title")
        default: return Z2Help.title(article)
        }
    }

    static func body(_ article: HelpCenter.Article) -> String {
        switch article {
        case .energy:
            return NewSurface.isOn ? T("p8.help.energy.body") + " " + T("ns.help.energy.extra") : T("p8.help.energy.body")
        case .protein: return T("p8.help.protein.body")
        case .macros: return T("p8.help.macros.body")
        case .weightTrend: return T("p8.help.weightTrend.body")
        case .weighing: return T("p8.help.weighing.body")
        case .goalGain: return T("p8.help.goalGain.body")
        case .goalMaintain: return T("p8.help.goalMaintain.body")
        case .goalLose: return T("p8.help.goalLose.body")
        case .loseSafety: return T("p8.help.loseSafety.body")
        case .appetite: return T("p8.help.appetite.body")
        case .training: return T("p8.help.training.body")
        case .programStyles: return T("p8.help.programStyles.body")
        case .weekBudget: return T("p8.help.weekBudget.body")
        case .barcode: return T("p8.help.barcode.body")
        case .ownFoods:
            // D142, D199, D200: Stufe 2 erklärt die eine Rückgängig-Leiste (8 Sekunden, auch beim Ändern der Menge), Wortwahl Merken/Gemerkt.
            return NewSurface.isOn
                ? T(Stage2Wording.key("p8.help.ownFoods.body")) + " " + T(UndoBar.helpExtraKey(active: UndoBar.isActive()))
                : T("p8.help.ownFoods.body")
        case .weekPlan: return T("p8.help.weekPlan.body")
        case .health: return T("p8.help.health.body")
        case .reminders: return NewSurface.isOn ? T(Stage2Wording.key("p8.help.reminders.body")) : T("p8.help.reminders.body")
        case .backup: return T("p8.help.backup.body")
        case .missedDays:
            // D143: auf der neuen Oberfläche erklärt ein Satz die Wochenleiste auf „Heute“.
            return NewSurface.isOn ? T("ns.help.missedDays.body") + " " + T("ns.help.missedDays.extra") : T("p8.help.missedDays.body")
        case .eatingOut: return T("p8.help.eatingOut.body")
        default: return Z2Help.body(article)
        }
    }

    static func whereToFind(_ article: HelpCenter.Article) -> String {
        switch article {
        // D80: auf der neuen Oberfläche liegen Energieverbrauch und Gespeichertes an anderen Stellen.
        case .energy: return NewSurface.isOn ? T("ns.help.energy.where") : T("p8.help.energy.where")
        case .protein: return NewSurface.isOn ? T(Stage2Wording.key("ns.help.protein.where")) : T("p8.help.protein.where")
        case .macros: return NewSurface.isOn ? T(Stage2Wording.key("ns.help.macros.where")) : T("p8.help.macros.where")
        case .weightTrend: return T("p8.help.weightTrend.where")
        case .weighing: return NewSurface.isOn ? T(Stage2Wording.key("ns.help.weighing.where")) : T("p8.help.weighing.where")
        case .goalGain: return NewSurface.isOn ? T(Stage2Wording.key("ns.help.goalGain.where")) : T("p8.help.goalGain.where")
        case .goalMaintain: return NewSurface.isOn ? T(Stage2Wording.key("ns.help.goalMaintain.where")) : T("p8.help.goalMaintain.where")
        case .goalLose: return NewSurface.isOn ? T(Stage2Wording.key("ns.help.goalLose.where")) : T("p8.help.goalLose.where")
        case .loseSafety: return NewSurface.isOn ? T(Stage2Wording.key("ns.help.loseSafety.where")) : T("p8.help.loseSafety.where")
        case .appetite: return NewSurface.isOn ? T("ns.help.appetite.where") : T("p8.help.appetite.where")
        case .training: return NewSurface.isOn ? T(Stage2Wording.key("ns.help.training.where")) : T("p8.help.training.where")
        case .programStyles: return NewSurface.isOn ? T(Stage2Wording.key("ns.help.programStyles.where")) : T("p8.help.programStyles.where")
        case .weekBudget: return NewSurface.isOn ? T(Stage2Wording.key("ns.help.weekBudget.where")) : T("p8.help.weekBudget.where")
        case .barcode: return NewSurface.isOn ? T(Stage2Wording.key("ns.help.barcode.where")) : T("p8.help.barcode.where")
        case .ownFoods: return NewSurface.isOn ? T(Stage2Wording.key("ns.help.ownFoods.where")) : T("p8.help.ownFoods.where")
        case .weekPlan: return NewSurface.isOn ? T(Stage2Wording.key("ns.help.weekPlan.where")) : T("p8.help.weekPlan.where")
        case .health: return NewSurface.isOn ? T(Stage2Wording.key("ns.help.health.where")) : T("p8.help.health.where")
        case .reminders: return NewSurface.isOn ? T(Stage2Wording.key("ns.help.reminders.where")) : T("p8.help.reminders.where")
        case .backup: return NewSurface.isOn ? T(Stage2Wording.key("ns.help.backup.where")) : T("p8.help.backup.where")
        case .missedDays: return NewSurface.isOn ? T("ns.help.missedDays.where") : T("p8.help.missedDays.where")
        case .eatingOut: return T("p8.help.eatingOut.where")
        default: return Z2Help.whereToFind(article)
        }
    }
}

extension HelpCenter {
    /// Artikel, die dieser Nutzer sieht (Reihenfolge wie `Article.allCases`).
    static func visibleArticles(plan: GainPlan?, loseOffered: Bool = LoseRules.offered) -> [Article] {
        Article.allCases.filter { P8Help.isVisible($0, plan: plan, loseOffered: loseOffered) }
    }

    /// Suche nur über die sichtbaren Artikel (Abnehmen und Schutzfall wie oben).
    static func search(_ query: String, plan: GainPlan?, loseOffered: Bool = LoseRules.offered) -> [Article] {
        let items = visibleArticles(plan: plan, loseOffered: loseOffered).map { (id: $0.rawValue, title: $0.title, body: $0.body) }
        return search(query, in: items).compactMap(Article.init(rawValue:))
    }
}
