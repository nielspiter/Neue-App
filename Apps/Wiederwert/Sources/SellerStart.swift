import Foundation
import PhotoCore

/// DA-Z2-0015 (nur neue Oberfläche): Erfahrung und Geld-Ziel im Fragebogen, dazu die Ausfüll-Liste.
/// Alle Antworten bleiben lokal in `OnboardingStore`. Die Erfahrung wird nur gespeichert (sie steuert noch nichts) und
/// geht nie an die KI (`AppRecipe.scanConfig` liest sie nicht). Das Geld-Ziel schreibt in das vorhandene Sparziel
/// (`Achievements.goalKey`), es gibt keine zweite Zahl.
enum SellerExperience: String, CaseIterable {
    case beginner, sometimes, regular, pro

    static let questionID = "experience"

    static func from(_ answers: OnboardingAnswers) -> SellerExperience? {
        answers[questionID].flatMap(SellerExperience.init(rawValue:))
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

    /// Zeilen der Info-Seite, z. B. „Marke: du bestätigst“.
    static var bullets: [String] {
        entries.map { T("q.fills.line", T("q.fills.\($0.key).row"), sourceText($0.source)) } + [T("q.fills.note")]
    }
}
