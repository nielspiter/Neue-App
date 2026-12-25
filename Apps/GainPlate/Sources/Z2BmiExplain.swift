import SwiftUI
import PhotoCore

/// GP-0060 (D230, Inventar Nr. 84, Stufe 2): kleine eigene Seite „Was der BMI sagt“. Sie hängt an der BMI-Karte auf
/// „Fortschritt“ und zeigt den eigenen Wert, die üblichen WHO-Bereiche für Erwachsene als Farbleiste mit Markierung
/// und die Grenzen des BMI. Keine neue Rechnung (Wert und Bereich kommen aus `NewProgressSummary`), keine Wertung,
/// keine Aufforderung, nichts wird gespeichert oder gesendet.
/// Schutzfall und zahlenarme Ansicht: Seite und Zugang sind ganz aus (die BMI-Karte selbst gibt es dort ohnehin nicht).
enum Z2BmiExplain {
    /// Eigenes Test-Startargument `-z2BmiSheet YES`: öffnet die Seite beim Zeigen der BMI-Karte (nur für private Bildpaare).
    /// Ab Werk AUS, kein Umschalten für Nutzer.
    static let screenshotKey = "z2BmiSheet"

    /// Nur neue Oberfläche und Stufe 2; Stufe 2 kommt aus `SurfaceStyle.isStage2(defaults:)`, nie aus dem rohen Schlüssel.
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        NewSurface.isOn(defaults: defaults) && SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Erreichbar nur in Stufe 2 und nur, wenn der Schutz Zahlen zum Verlauf zeigt (nicht im Schutzfall, nicht zahlenarm).
    static func isAvailable(gate: GateState, defaults: UserDefaults = .standard,
                            fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        isOn(defaults: defaults, fallback: fallback)
            && !gate.protection
            && ProtectionGate.showsNumbers(.progressTrend, gate)
    }

    /// Nur mit Startargument UND erlaubter Seite.
    static func opensAtStart(gate: GateState, defaults: UserDefaults = .standard,
                             fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        isAvailable(gate: gate, defaults: defaults, fallback: fallback) && defaults.bool(forKey: screenshotKey)
    }

    /// Bereich nach WHO für Erwachsene: 0 unter 18,5, 1 bis 24,9, 2 bis 29,9, 3 ab 30 (gleiche Grenzen wie die Karte).
    static func band(_ bmi: Double) -> Int { NewProgressSummary.bmiBand(bmi) }

    /// Untere Grenzen der vier Bereiche (für die Zuordnung und die Bereichstexte).
    static let lowerBounds: [Double] = [0, 18.5, 25, 30]

    /// Lage der Markierung auf der Leiste, 0 bis 1. Vier gleich breite Abschnitte; innerhalb eines Abschnitts linear
    /// (Anzeigebereich 15 bis 40), außerhalb an den Rand geklemmt.
    static func markerPosition(_ bmi: Double) -> Double {
        let b: Int = band(bmi)
        let spans: [(Double, Double)] = [(15, 18.5), (18.5, 25), (25, 30), (30, 40)]
        let (lo, hi): (Double, Double) = spans[b]
        let inBand: Double = min(max((bmi - lo) / (hi - lo), 0), 1)
        return (Double(b) + inBand) * 0.25
    }

    static let bandNameKeys: [String] = ["ns.bmi.band0", "ns.bmi.band1", "ns.bmi.band2", "ns.bmi.band3"]
    static let rangeKeys: [String] = ["z2.bmi.range0", "z2.bmi.range1", "z2.bmi.range2", "z2.bmi.range3"]
    static let limitKeys: [String] = ["z2.bmi.limit1", "z2.bmi.limit2", "z2.bmi.limit3", "z2.bmi.limit4"]
}

/// Die Seite selbst. Wächst mit der Schrift (scrollt), Tippflächen mindestens 44 pt, Farbe nie allein (Bereichsnamen
/// stehen als Text neben der Leiste), die Leiste ist für VoiceOver ein Element mit Wert und Bereich.
struct Z2BmiExplainView: View {
    let bmi: Double
    @Environment(\.dismiss) private var dismiss
    private var style: SurfaceStyle { SurfaceStyle.current }

    private var band: Int { Z2BmiExplain.band(bmi) }
    private var valueText: String { bmi.formatted(.number.precision(.fractionLength(1))) }

    private var segmentColors: [SurfaceColor] {
        [style.carbsAccent, style.proteinAccent, style.fatAccent, style.kcalAccent]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: style.spacing.m) {
                Text(T("z2.bmi.title"))
                    .font(.title2.weight(.bold))
                    .foregroundColor(style.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
                Text(T("z2.bmi.intro"))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)

                VStack(alignment: .leading, spacing: style.spacing.s) {
                    Text(T("z2.bmi.yours"))
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                    Text(valueText)
                        .font(.largeTitle.weight(.bold)).monospacedDigit()
                        .foregroundColor(style.primaryText.color)
                    Text(T(Z2BmiExplain.bandNameKeys[band]))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(style.primaryText.color)
                    bar
                    ForEach(0..<4, id: \.self) { index in legendRow(index) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .surfaceCard()

                VStack(alignment: .leading, spacing: style.spacing.s) {
                    Text(T("z2.bmi.limits.title"))
                        .font(.headline)
                        .foregroundColor(style.primaryText.color)
                        .accessibilityAddTraits(.isHeader)
                    ForEach(Z2BmiExplain.limitKeys, id: \.self) { key in
                        Text(T(key))
                            .font(.subheadline)
                            .foregroundColor(style.primaryText.color)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Text(T("z2.bmi.doctor"))
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .surfaceCard()

                Button(T("z2.bmi.done")) { dismiss() }
                    .buttonStyle(SurfaceSecondaryButtonStyle())
            }
            .padding(style.spacing.m)
            .gpReadableWidth()
        }
        .background(style.background.color)
        .presentationDetents([.large])
    }

    /// Vier Abschnitte mit Markierung; als ein Element mit Wert und Bereich.
    private var bar: some View {
        GeometryReader { geo in
            let w: CGFloat = geo.size.width
            ZStack(alignment: .leading) {
                HStack(spacing: style.spacing.xs) {
                    ForEach(0..<4, id: \.self) { index in
                        Capsule().fill(segmentColors[index].color).frame(height: 14)
                    }
                }
                .frame(maxHeight: .infinity, alignment: .center)
                Capsule()
                    .fill(style.primaryText.color)
                    .frame(width: 6, height: 28)
                    .overlay(Capsule().stroke(style.card.color, lineWidth: 2))
                    .offset(x: max(0, w * CGFloat(Z2BmiExplain.markerPosition(bmi)) - 3))
            }
        }
        .frame(height: 28)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("z2.bmi.bar.a11y"))
        .accessibilityValue(T("z2.bmi.bar.value.a11y", valueText, T(Z2BmiExplain.bandNameKeys[band])))
        .accessibilityHint(T("s2.voice.bmi.hint"))
    }

    private func legendRow(_ index: Int) -> some View {
        // GP-0080 (D250): bei größter Schrift in Stufe 2 steht die Markierung „Dein Wert“ unter dem Bereich statt daneben.
        Z2TwoPart(alignment: .firstTextBaseline, spacing: style.spacing.s, minGap: 0) {
            HStack(alignment: .firstTextBaseline, spacing: style.spacing.s) {
                Capsule().fill(segmentColors[index].color).frame(width: 18, height: 10)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 0) {
                    Text(T(Z2BmiExplain.bandNameKeys[index]))
                        .font(.subheadline.weight(index == band ? .bold : .regular))
                        .foregroundColor(style.primaryText.color)
                    Text(T(Z2BmiExplain.rangeKeys[index]))
                        .font(.footnote).monospacedDigit()
                        .foregroundColor(style.secondaryText.color)
                }
            }
        } trailing: {
            if index == band {
                Text(T("z2.bmi.marker"))
                    .font(.footnote.weight(.semibold))
                    .foregroundColor(style.primaryText.color)
            }
        }
        .frame(minHeight: 44)
        .accessibilityElement(children: .combine)
    }
}
