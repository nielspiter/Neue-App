import Foundation
import PhotoCore

/// DA-Z2-0015 (nur neue Oberfläche): Erfahrung und Geld-Ziel, dazu die Ausfüll-Liste. Seit FM3 (28.12.2026) fragt der Erststart
/// nicht mehr danach: Das Ziel steht bei den Einnahmen, wo es wirkt; die Tipps sind beim ersten Teil von selbst offen.
/// Frühere Antworten bleiben lokal in `OnboardingStore` und gelten weiter. Die Erfahrung steuert die Tipps im Ergebnis (WW-0145, Messlatte A18)
/// und geht nie an die KI (`AppRecipe.scanConfig` liest sie nicht). Das Geld-Ziel schreibt in das vorhandene Sparziel
/// (`Achievements.goalKey`), es gibt keine zweite Zahl.
enum SellerExperience: String, CaseIterable {
    case beginner, sometimes, regular, pro

    static let questionID = "experience"

    static func from(_ answers: OnboardingAnswers) -> SellerExperience? {
        answers[questionID].flatMap(SellerExperience.init(rawValue:))
    }

    /// FM3: Der Erststart fragt nicht mehr danach. Ohne Antwort gilt das erste Teil als „zum ersten Mal“ (Tipps offen, mit
    /// Grundlagen), danach wie bisher zugeklappt. Früher gegebene Antworten gelten weiter.
    static func effective(_ answer: SellerExperience?, isFirstItem: Bool) -> SellerExperience? {
        answer ?? (isFirstItem ? .beginner : nil)
    }

    /// WW-0145: Tipps im Ergebnis gleich offen (wer selten oder zum ersten Mal verkauft); sonst zugeklappt wie bisher.
    static func tipsOpen(_ experience: SellerExperience?) -> Bool {
        experience == .beginner || experience == .sometimes
    }

    /// WW-0158: Wer regelmäßig oder beruflich verkauft, braucht die Ausfüll-Liste beim ersten Ergebnis nicht.
    static func showsFillList(_ experience: SellerExperience?) -> Bool {
        experience != .regular && experience != .pro
    }

    /// WW-0145: Grundlagen fürs erste Verkaufen, nur bei „zum ersten Mal“, hinter den Tipps zum Teil.
    static func basics(_ experience: SellerExperience?) -> [String] {
        experience == .beginner ? [T("tips.basic.light"), T("tips.basic.flaws"), T("tips.basic.ship")] : []
    }

    /// WW-0145: Tipps zum Teil plus Grundlagen, ohne Doppelte.
    static func tips(_ analysisTips: [String], experience: SellerExperience?) -> [String] {
        var seen = Set<String>()
        return (analysisTips + basics(experience)).filter { seen.insert($0).inserted }
    }
}

enum MonthGoal {
    static let questionID = "monthgoal"
    /// Auswahl in Euro; „kein Ziel“ hat die Kennung `none`.
    static let amounts: [Int] = [50, 100, 250, 500]
    static let noneID = "none"

    /// Gewählter Betrag; `nil` bei „kein Ziel“, ohne Antwort oder bei einem Wert außerhalb der Auswahl.
    static func amount(_ answers: OnboardingAnswers) -> Double? {
        guard let raw = answers[questionID], let value = Int(raw), amounts.contains(value) else { return nil }
        return Double(value)
    }

    /// Setzt das Sparziel, wenn ein Betrag gewählt wurde. „Kein Ziel“ lässt das Sparziel, wie es ist.
    static func apply(_ answers: OnboardingAnswers, defaults: UserDefaults = .standard) {
        guard let value = amount(answers) else { return }
        defaults.set(value, forKey: Achievements.goalKey)
    }

    /// Wahl bei den Einnahmen: ein Betrag oder `nil` für „kein Ziel“ (dort gemeint als: Ziel wegnehmen).
    static func choose(_ amount: Int?, defaults: UserDefaults = .standard) {
        defaults.set(Double(amount ?? 0), forKey: Achievements.goalKey)
    }
}

/// Die Ausfüll-Liste der Info-Seite. Passt zur Belegregel (`FactPick`): Titel und Beschreibung sind Entwürfe aus dem Foto;
/// Marke, Größe und Zustand zeigt die App nur, wenn sie belegt sind oder du sie bestätigst, sonst steht dort „bitte wählen“.
enum FillList {
    enum Source { case photo, confirm }

    struct Entry: Equatable {
        let key: String
        let source: Source
    }

    static let entries: [Entry] = [
        Entry(key: "title", source: .photo),
        Entry(key: "description", source: .photo),
        Entry(key: "brand", source: .confirm),
        Entry(key: "size", source: .confirm),
        Entry(key: "condition", source: .confirm)
    ]

    static func sourceText(_ source: Source) -> String {
        source == .photo ? T("q.fills.photo") : T("q.fills.confirm")
    }

    /// WW-0158: einmal beim ersten Ergebnis gezeigt (statt als Seite im Fragebogen).
    static let shownKey = "wiederwert.fillList.shown"

    static func showsAtResult(experience: SellerExperience?, alreadyShown: Bool, surfaceOn: Bool = NewSurface.isOn) -> Bool {
        surfaceOn && !alreadyShown && SellerExperience.showsFillList(experience)
    }

    /// Zeilen der Info-Seite, z. B. „Marke: du bestätigst“.
    static var bullets: [String] {
        entries.map { T("q.fills.line", T("q.fills.\($0.key).row"), sourceText($0.source)) } + [T("q.fills.note")]
    }
}
