import SwiftUI

/// Wege in der App: Das Pult liegt immer unten, alles andere öffnet als volle Seite darüber.
@MainActor
@Observable
final class AppNav {
    enum Page: String, Identifiable {
        case tafel, apps, keyboard, devices, search, check, label, full, me, data
        var id: String { rawValue }
        var titleKey: String {
            switch self {
            case .keyboard: "key.keyboard"
            // Derselbe Name wie über der Seite.
            case .tafel: "tafel.title"
            default: "tab.\(rawValue)"
            }
        }
        /// Zeichen der unteren Reihe.
        var symbol: String {
            switch self {
            case .tafel: "rectangle.grid.1x2"
            case .apps: "square.grid.2x2"
            default: "keyboard"
            }
        }
    }

    /// Untere Reihe des Pults: „Apps“ nur, wenn der Fernseher Apps starten kann.
    static func shortcuts(for brand: TVBrand?) -> [Page] {
        [.apps, .tafel, .keyboard].filter { $0 != .apps || brand?.hasApps == true }
    }

    /// Offene Seiten, die oberste zuletzt. Leer = Pult (oder Suche, solange kein Fernseher da ist).
    var path: [Page] = []

    func open(_ page: Page) {
        if let i = path.firstIndex(of: page) { path = Array(path[...i]) } else { path.append(page) }
    }

    /// Schließt diese Seite und alles, was darüber liegt.
    func close(_ page: Page) {
        if let i = path.firstIndex(of: page) { path = Array(path[..<i]) }
    }

    /// Nimmt nur diese Seite heraus; was darüber liegt (das Foto vom Typenschild), bleibt offen.
    func drop(_ page: Page) { path.removeAll { $0 == page } }

    func home() { path = [] }

    /// Zählt „Alle Daten löschen“: Die App legt danach die Dienste des Kerns neu an.
    var fresh = 0

    /// Eben zum ersten Mal verbundener Fernseher: Sein Zeichen wird einmal zum Pult (`Arrival`).
    var arrival: UUID?

    /// Auf dem Pult stehen die Ziffern statt des Rings.
    var showsDigits = ShotArgs.has("digits")

    /// Solange eine App läuft, liegt an der Stelle der Ziffern „Pause“: Die Tastatur-Seite führt dann hierher.
    func openDigits() {
        showsDigits = true
        home()
    }

    /// Marke aus Begrüßung oder Typenschild-Foto: Die Suche prüft sie zuerst.
    var expectedBrand: TVBrand?
}
