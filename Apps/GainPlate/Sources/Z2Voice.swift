import SwiftUI
import PhotoCore

/// GP-0081 (D251): VoiceOver-Beschriftungen der Stufe-2-Elemente (Tagesring, Nährwert-Kacheln, Tempo-Schieber, BMI-Leiste,
/// Wasser-Knöpfe). Nur Stufe 2 auf der neuen Oberfläche; Stufe 2 kommt aus `SurfaceStyle.isStage2(defaults:)`, nie aus dem
/// rohen Schlüssel. Zahlen von Schätzungen werden mit „ca.“ vorgelesen (wie im übrigen App-Text). Gelesen wird nur, was die
/// Ansicht selbst zeigt (im Schutzfall gibt es die Ansichten mit Zahlen gar nicht erst).
enum Z2Voice {
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Alle neuen Beschriftungs-Schlüssel (Test: in DE und EN vorhanden und nicht leer).
    static let keys: [String] = [
        "s2.voice.ring.hint", "s2.voice.pace.hint", "s2.voice.bmi.hint",
        "s2.voice.water.remove.hint", "s2.voice.water.add.hint", "s2.voice.water.summary",
    ]

    /// Zahl für den Vorlesetext: Schätzung mit „ca.“ (so wie sie angezeigt wird), feste Zahl unverändert.
    static func number(_ shown: String, estimate: Bool) -> String {
        estimate ? T("one.ca", shown) : shown
    }

    /// Wert des Tagesrings: „ca. 650 von 2000 kcal“.
    static func ringValue(eatenKcal: Double, targetKcal: Double, estimate: Bool) -> String {
        T("ns.day.of", ApproxDisplay.kcalNumber(eatenKcal, estimate: estimate), targetKcal.whole, "kcal")
    }

    /// Empfehlung für den Tempo-Schieber.
    static func paceHint(recommended: ClosedRange<Double>) -> String {
        T("s2.voice.pace.hint", Z2Pace.paceText(recommended.lowerBound), Z2Pace.paceText(recommended.upperBound))
    }
}

/// Ein Element mit eigenem Vorlesetext (nur wenn `label` gesetzt ist, sonst unverändert).
struct Z2VoiceSummary: ViewModifier {
    let label: String?
    @ViewBuilder func body(content: Content) -> some View {
        if let label { content.accessibilityElement(children: .ignore).accessibilityLabel(label) } else { content }
    }
}
