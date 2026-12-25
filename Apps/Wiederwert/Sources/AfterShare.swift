import Foundation

/// Reine Regeln für die Karte nach dem Teilen im Ergebnis (Lücken-Bericht 3.12.2026, Pflicht Nr. 8). Ohne Oberfläche,
/// damit sie testbar sind: Ein Text verspricht nichts, was der Tipp nicht tut.
enum AfterShare {
    /// Was nach dem Versuch folgt, das Foto in Fotos zu sichern.
    enum PhotoStep: Equatable {
        /// Foto gesichert: Die Plattform wird geöffnet.
        case openPlatform
        /// Foto nicht gesichert: Die Plattform bleibt zu, die Karte sagt, dass das Foto fehlt.
        case reportMissing
    }

    /// Liegt der Text für genau dieses Teil und diese Plattform noch in der Zwischenablage? `copiedFor` ist die Kennung
    /// vom letzten Teilen oder Kopieren (`Selling.clipboardOwner`). Nach einem Plattformwechsel passt sie nicht mehr,
    /// die Zwischenablage ist dann geleert (W-12): Der Hinweis darf nicht mehr vom „kopierten Text“ sprechen.
    static func textStillCopied(copiedFor: String?, current: String) -> Bool {
        guard let copiedFor else { return false }
        return copiedFor == current
    }

    /// „Foto sichern und … öffnen“: Geöffnet wird nur nach gelungenem Sichern.
    static func afterSave(saved: Bool) -> PhotoStep {
        saved ? .openPlatform : .reportMissing
    }

    /// Schlüssel des grauen Hinweises unter dem Knopf. Ohne kopierten Text nennt er nur noch das Foto.
    static func hintKey(textCopied: Bool) -> String {
        textCopied ? "result.open.hint" : "result.open.hint.photoOnly"
    }
}
