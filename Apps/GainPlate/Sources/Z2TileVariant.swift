import Foundation
import PhotoCore

/// GP-0189 (GainPlate · Masterplan Nr. 1, E12, Frage F7): drei Varianten für die Kacheln auf „Heute“, vorgebaut.
/// Alle behalten Kalorien und Eiweiß, Kohlenhydrate, Fett (Karte 1) und zeigen kein Natrium und keine Bewegung auf „Heute“.
/// - A „Nur das Wichtigste“: kein Wischen; Ballaststoffe und Zucker in der Tagesübersicht (Kalorien antippen);
///   Wasser nur, wenn im Profil eingeschaltet, als schmale Zeile.
/// - B „Mit schmaler Zusatzzeile“: wie A, dazu eine dünne Zeile mit Ballaststoffen und Zucker unter den Makros.
/// - C „Zwei Seiten zum Wischen“: Seite 1 Kalorien und Makros, Seite 2 Ballaststoffe und Zucker; Wasser fällt weg.
/// Welche gilt, entscheidet Niels (F7). Bis dahin `chosen = nil`: „Heute“ bleibt genau wie bisher.
/// Nur neue Oberfläche und Stufe 2, nur über `SurfaceStyle.isStage2(defaults:)`, nie den Schlüssel roh.
enum Z2TileVariant: String, CaseIterable {
    case a, b, c

    /// Die von Niels gewählte Variante; nil = bisherige Wisch-Karten. Je Antwort auf F7 ein vorgebauter Zweig setzt sie.
    static let chosen: Z2TileVariant? = nil

    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Die wirksame Variante; nil außerhalb von Stufe 2 oder solange keine gewählt ist.
    static func current(chosen: Z2TileVariant? = Z2TileVariant.chosen, on: Bool = Z2TileVariant.isOn()) -> Z2TileVariant? {
        on ? chosen : nil
    }

    /// Wischen zwischen Seiten (nur C).
    var swipes: Bool { self == .c }
    /// Dünne Zeile mit Ballaststoffen und Zucker unter den Makros (nur B).
    var showsMicroLine: Bool { self == .b }
    /// Ballaststoffe und Zucker in der Tagesübersicht (nur A, dort stehen sie sonst nirgends auf „Heute“).
    var showsMicrosInDaySheet: Bool { self == .a }
    /// Wasser als schmale Zeile (A und B), nur wenn der Schutz Wasser zeigt und es im Profil eingeschaltet ist.
    func showsWaterRow(waterShown: Bool) -> Bool { self != .c && waterShown }
    /// Bewegung (Schritte, Verbrannt) steht in keiner Variante auf „Heute“.
    var showsActivity: Bool { false }

    /// Ballaststoffe und Zucker, ohne Natrium (E12), in der Reihenfolge von `Z2MicroRings.todayKeys`.
    static func slimMicros(_ micros: NewTodayMicros) -> [NewTodayMicros.Value] {
        Z2MicroRings.todayKeys.compactMap { key in micros.values.first { $0.key == key } }
    }

    /// Zeile „Ballaststoffe 14 g“.
    static func microText(_ value: NewTodayMicros.Value) -> String {
        T("gp189.micro.value", T(value.titleKey), NewTodayMicros.text(value))
    }

    static let keys: [String] = ["gp189.micro.value", "gp189.daysheet.micros", "gp189.water.row", "gp189.water.row.hint"]
}
