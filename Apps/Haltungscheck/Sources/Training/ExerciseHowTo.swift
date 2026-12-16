import Foundation

/// Kurz-Anleitung einer Bibliotheks-Übung (SOLL.md 6b „Anleitungen“): 3–4 Schritte, ein häufiger Fehler,
/// ein Sicherheitshinweis nur wo nötig. Texte in Resources/<sprache>.lproj/Instructions.strings
/// (eigene Tabelle, damit Localizable.strings und `check_strings.py` unberührt bleiben).
/// Schlüssel: `lift.howto.<id>.1` … `.6`, `lift.howto.<id>.mistake`, `lift.howto.<id>.safety`.
struct ExerciseHowTo: Equatable {
    let steps: [String]
    let mistake: String?
    let safety: String?

    static let table = "Instructions"
    static let maxSteps = 6

    /// Anleitung zur Kennung in der Sprache der App. `nil` für eigene Übungen oder wenn kein Schritt 1 da ist.
    static func forLift(_ id: String, bundle: Bundle? = nil) -> ExerciseHowTo? {
        guard ExerciseLibrary.exercise(id: id) != nil else { return nil }
        let source = bundle ?? AppLanguage.bundle
        var steps: [String] = []
        for number in 1...maxSteps {
            guard let step = text("lift.howto.\(id).\(number)", bundle: source) else { break }
            steps.append(step)
        }
        guard !steps.isEmpty else { return nil }
        return ExerciseHowTo(steps: steps,
                             mistake: text("lift.howto.\(id).mistake", bundle: source),
                             safety: text("lift.howto.\(id).safety", bundle: source))
    }

    /// Text zum Schlüssel; fehlt er, liefert das Bundle den Schlüssel selbst zurück, das gilt als „kein Text“.
    static func text(_ key: String, bundle: Bundle) -> String? {
        let value = bundle.localizedString(forKey: key, value: nil, table: table)
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty || trimmed == key ? nil : trimmed
    }
}
