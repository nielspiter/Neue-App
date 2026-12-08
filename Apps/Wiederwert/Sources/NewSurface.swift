import Foundation

/// Paket WW-0002 (Bauplan WW-1): Schalter für die nahe Fassung der Oberfläche (Stufe 1).
/// App Store ab Werk AUS, TestFlight ab Werk EIN (`testDefault`). Solange er aus ist, bleibt die bisherige Oberfläche unverändert.
/// Einschalten in Entwicklungs-Läufen: Startargument `-newSurface YES`.
enum NewSurface {
    static let defaultsKey = "newSurface"
    /// Freigabe für alle. Erst nach Niels' Ja zur nahen Fassung (Bauplan, Offene Punkte Nr. 1).
    static let released = false

    static var isOn: Bool { isOn(defaults: .standard) }

    /// TestFlight-Fassung ab Werk EIN (Inhaber 6.12.2026: neue Fassung gleich in TestFlight ansehen), wie bei GainPlate.
    /// App Store und Entwicklungs-Läufe (Tests, Bilder): AUS. Einen Schalter in der App gibt es nicht; nur das Startargument
    /// `-newSurface YES/NO` (Xcode, Bildschirmfoto-Läufe) setzt `defaultsKey` (WW-0166).
    static var testDefault: Bool { testDefault(receipt: Bundle.main.appStoreReceiptURL) }

    static func testDefault(receipt: URL?) -> Bool {
        #if DEBUG
        return false
        #else
        return receipt?.lastPathComponent == "sandboxReceipt"
        #endif
    }

    /// `released` nur für die Freigabe-Probe (WW-0057): Tests setzen es auf true, ohne die Konstante zu ändern.
    static func isOn(defaults: UserDefaults, fallback: Bool = NewSurface.testDefault, released: Bool = NewSurface.released) -> Bool {
        // Startargument `-newSurface YES` kommt als Text „YES“ an, nicht als Wahrheitswert: darum `bool(forKey:)`,
        // das beides versteht (Lehre vom 5.12.: `as? Bool` liefert bei Text nil, die neue Oberfläche blieb aus).
        // Nur wenn nichts gespeichert ist, gilt der Ab-Werk-Wert.
        released || (defaults.object(forKey: defaultsKey) == nil ? fallback : defaults.bool(forKey: defaultsKey))
    }
}
