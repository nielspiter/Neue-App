import Foundation

/// Neue Gestaltung von „Heute“, Foto-Ergebnis und Bezahlseite, zum Vergleichen am eigenen iPhone. Ohne Wahl gilt immer die
/// bisherige. Umgelegt wird sie unten im Profil („Gestaltung zum Testen“) oder mit `-lookVariant bold`, beides nur in
/// Testfassungen; im App Store gibt es weder die Zeile noch die neue Gestaltung.
enum LookVariant: String, CaseIterable {
    case classic, bold

    static let defaultsKey = "lookVariant"

    var title: String { T(self == .bold ? "look.test.bold" : "look.test.classic") }

    /// `stored`: gemerkter Wert. Unbekanntes, Store-Fassung und jedes andere Aussehen als „Kreide und Kobalt“ bleiben klassisch.
    static func resolve(stored: String?, isTestBuild: Bool, usesChalk: Bool) -> LookVariant {
        guard isTestBuild, usesChalk, let stored else { return .classic }
        return LookVariant(rawValue: stored) ?? .classic
    }

    /// Ansichten beobachten den Schlüssel mit `@AppStorage` und reichen den Wert herein, damit ein Wechsel sofort wirkt.
    static func isBold(_ stored: String?) -> Bool {
        resolve(stored: stored, isTestBuild: Z2Preview.isShown, usesChalk: Recipe.chalkCobaltActive()) == .bold
    }
}
