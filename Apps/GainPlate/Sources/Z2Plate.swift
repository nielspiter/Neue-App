import SwiftUI
import PhotoCore

/// GP-0051 (D221, Stufe-2-Nr. 5): „Teller“ statt Ring auf der ersten Heute-Karte (Vorschlag, erst Bildpaar). Abschnitte je Mahlzeit-Platz im
/// Uhrzeigersinn (Frühstück, Mittag, Abend, Zwischendurch), eine Farbe.
/// Eigenes Test-Startargument `-z2Plate YES` (Schlüssel `z2Plate`), ab Werk AUS, auch in TestFlight, und nicht an den
/// Stufe-2-Ab-Werk-Wert gekoppelt: nur das Startargument schaltet. Kein Umschalten für Nutzer. Ohne Argument bleibt der
/// Ring, Stufe 1 unverändert. Im Schutzfall gibt es die Karte mit Zahlen nicht (ruhige Karte), also auch keinen Teller.
enum Z2Plate {
    static let defaultsKey = "z2Plate"

    /// Ein/Aus: nur wenn Stufe 2 aktiv ist UND das Startargument gesetzt ist.
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
            && defaults.bool(forKey: defaultsKey)
    }

    /// Ein Abschnitt des Tellers: Platz und Anteil am Tagesziel (0…1).
    struct Slice: Equatable {
        let kind: TodayTimeGroups.Kind
        let fraction: Double
    }

    /// Abschnitte je Platz in fester Reihenfolge (Uhrzeigersinn ab oben); Plätze ohne Einträge fehlen. Anteil = kcal des
    /// Platzes / Tagesziel. Die Summe ist höchstens 1 (über dem Ziel werden die Abschnitte anteilig verkleinert, der
    /// Teller ist dann voll) und gleich dem Ringstand `kcalProgress`. Negative, unendliche und ungültige Werte zählen
    /// als 0; ein Ziel unter 1 zählt als 1 (wie beim Ring).
    static func slices(entries: [(kind: TodayTimeGroups.Kind, kcal: Double)], targetKcal: Double) -> [Slice] {
        func clean(_ v: Double) -> Double { v.isFinite ? max(v, 0) : 0 }
        let target: Double = max(clean(targetKcal), 1)
        let raw: [Slice] = TodayTimeGroups.Kind.allCases.compactMap { kind in
            let kcal = entries.filter { $0.kind == kind }.reduce(0.0) { $0 + clean($1.kcal) }
            return kcal > 0 ? Slice(kind: kind, fraction: kcal / target) : nil
        }
        let sum: Double = raw.reduce(0) { $0 + $1.fraction }
        guard sum.isFinite else { return [] }
        let scale: Double = sum > 1 ? 1 / sum : 1
        return raw.map { Slice(kind: $0.kind, fraction: $0.fraction * scale) }
    }

    static func slices(meals: [Meal], targetKcal: Double, calendar: Calendar = .current) -> [Slice] {
        slices(entries: meals.map { (TodayTimeGroups.kind(for: $0.date, calendar: calendar), $0.kcal) }, targetKcal: targetKcal)
    }

    /// Vorlesetext „%d von %d kcal, Frühstück %d, Mittag %d …“ (kcal je Platz aus dem Anteil und dem Ziel).
    static func spoken(eatenKcal: Double, targetKcal: Double, slices: [Slice]) -> String {
        func whole(_ v: Double) -> Int { v.isFinite ? Int(max(v, 0).rounded()) : 0 }
        let target: Double = max(targetKcal.isFinite ? targetKcal : 0, 1)
        // GP-0348b: jede Zahl einmal in die gewählte Einheit (kcal/kJ), Satz ohne zweite Umrechnung (`Z2Units.sentence`).
        func energy(_ v: Double) -> String { Z2Units.energyNumber(Double(whole(v))) }
        let parts: [String] = slices.map { "\(T($0.kind.titleKey)) \(energy($0.fraction * target))" }
        let list: String = parts.isEmpty ? T("s2.plate.empty") : parts.joined(separator: ", ")
        return Z2Units.sentence("s2.plate.a11y", energy(eatenKcal), energy(targetKcal), list)
    }
}

/// Teller: Kreis mit hellem Rand, Abschnitte je Platz im Uhrzeigersinn in einer Farbe (`kcalAccent`) mit dünnen
/// Trennlinien. Gleiche Größe wie der Ring, für Vorlesen versteckt (der Knopf darum trägt die Beschriftung).
struct Z2PlateView: View {
    let slices: [Z2Plate.Slice]
    var size: CGFloat = 84
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let gap: Double = slices.count > 1 ? 0.012 : 0
        ZStack {
            Circle().fill(style.cardBorder.color.opacity(0.35))
            ForEach(Array(slices.enumerated()), id: \.offset) { index, slice in
                let start: Double = slices[0..<index].reduce(0) { $0 + $1.fraction }
                let end: Double = start + slice.fraction
                Circle()
                    .inset(by: 7)
                    .trim(from: CGFloat(start + gap / 2), to: CGFloat(max(end - gap / 2, start + gap / 2)))
                    .stroke(style.kcalAccent.color, style: StrokeStyle(lineWidth: 14, lineCap: .butt))
                    .rotationEffect(.degrees(-90))
            }
            Circle().stroke(style.cardBorder.color, lineWidth: 3)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
