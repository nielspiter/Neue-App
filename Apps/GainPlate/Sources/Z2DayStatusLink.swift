import Foundation

/// GP-0172: Weg zum Erfassungsstand eines vergangenen Tages in der neuen Oberfläche (Stufe 2). „Vollständig“,
/// „unvollständig“ und „nichts gegessen“ (`DayStatusSheet`, früher Fastentag) gab es nur im Tagebuch-Reiter, der in
/// der neuen Oberfläche abgeschaltet ist (Befund GP-0168). Die Zeile erscheint nur bei Bedarf: an vergangenen Tagen
/// (über die Wochenleiste gewählt), nie heute und nie in der Zukunft. Die Regeln des Blatts (Schutzfall ohne
/// „nichts gegessen“, nicht an Tagen mit Einträgen) bleiben unverändert in `DayStatusRules`.
enum Z2DayStatusLink {
    /// Nur neue Oberfläche und Stufe 2; Stufe 2 nur über `SurfaceStyle.isStage2(defaults:)`, nie den Schlüssel roh.
    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults)
    }

    /// Zeile zeigen: eingeschaltet und der Tag liegt vor heute.
    static func shows(day: Date, now: Date, on: Bool, calendar: Calendar = .current) -> Bool {
        on && calendar.startOfDay(for: day) < calendar.startOfDay(for: now)
    }

    /// Text der Zeile: „Erfassungsstand: Vollständig“.
    static func line(_ status: DayStatus) -> String { T("gp172.line", status.title) }

    static let keys: [String] = ["gp172.line", "gp172.hint"]
}
