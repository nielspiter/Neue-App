import SwiftUI

/// GP-0339 (Vorschau „Eigener Ergebnis-Kopf“, Koordinator 10.12. nach dem Befund „zu nah am bekannten Vorbild“): ein
/// gemeinsamer Kopf für Foto-Ergebnis, Lebensmittel-Detail der Suche und Strichcode-Ergebnis. Zahl links, die Spanne
/// als Band, die Nährwerte als ein geteilter Balken statt drei Spalten, der Gesundheitswert als Satzzeile.
/// Rein rechnender Teil hier, damit er ohne Bildschirm prüfbar ist.
enum Z2ResultHead {
    /// Anteile der drei Nährwerte an ihrer Energie (Eiweiß und Kohlenhydrate 4, Fett 9 kcal je Gramm), Summe 1.
    /// Leer, wenn nichts davon bekannt ist.
    static func segments(protein: Double, carbs: Double, fat: Double) -> [(macro: SurfaceMacro, share: Double)] {
        let parts: [(SurfaceMacro, Double)] = [(.protein, max(protein, 0) * 4), (.carbs, max(carbs, 0) * 4),
                                               (.fat, max(fat, 0) * 9)]
        let total: Double = parts.reduce(0) { $0 + $1.1 }
        guard total > 0, total.isFinite else { return [] }
        return parts.map { (macro: $0.0, share: $0.1 / total) }
    }

    /// Lage von Spanne und Wert auf einer Skala von 0 bis 20 % über das obere Ende (Anteile 0…1).
    struct Band: Equatable {
        var low: Double
        var high: Double
        var point: Double
    }

    static func band(kcal: Double, low: Double, high: Double) -> Band? {
        guard low > 0, high > low, kcal >= 0, high.isFinite else { return nil }
        let top: Double = max(high, kcal) * 1.2
        let clamp: (Double) -> Double = { min(max($0 / top, 0), 1) }
        return Band(low: clamp(low), high: clamp(high), point: clamp(kcal))
    }
}

/// „ca. 620 kcal“ in Teile zerlegt, damit nur die Zahl groß steht. Geht mit jeder Sprache und Einheit: alles vor der ersten
/// Ziffer, die Zahl selbst, alles danach.
enum Z2FigureParts {
    static func split(_ text: String) -> (lead: String, number: String, unit: String) {
        guard let first = text.firstIndex(where: \.isNumber), let last = text.lastIndex(where: \.isNumber) else {
            return ("", text, "")
        }
        let after: String.Index = text.index(after: last)
        return (String(text[..<first]), String(text[first..<after]),
                String(text[after...]).trimmingCharacters(in: .whitespaces))
    }
}

/// Oberkante des Blatts über dem Foto, gemessen in der Rollansicht.
struct Z2SheetTop: PreferenceKey {
    static let space = "gp374.result"
    static var defaultValue: CGFloat { 1_000 }
    /// Der kleinste Wert gilt: Teile der Seite ohne Messung melden nur den Ausgangswert und dürfen ihn nicht überschreiben.
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = min(value, nextValue()) }
}

/// Nährwerte als ein geteilter Balken mit einer Zeile darunter („● Eiweiß 32 g ● Kohlenhydrate 70 g ● Fett 20 g“).
struct Z2MacroSplitBar: View {
    let protein: Double
    let carbs: Double
    let fat: Double
    let isEstimate: Bool
    @ScaledMetric(relativeTo: .body) private var barHeight: CGFloat = 10
    @Environment(\.dynamicTypeSize) private var typeSize
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let segments = Z2ResultHead.segments(protein: protein, carbs: carbs, fat: fat).filter { $0.share > 0 }
        VStack(alignment: .leading, spacing: style.spacing.s) {
            GeometryReader { geo in
                HStack(spacing: 2) {
                    if segments.isEmpty {
                        Capsule().fill(style.cardBorder.color)
                    } else {
                        ForEach(segments.indices, id: \.self) { index in
                            Rectangle()
                                .fill(style.accent(for: segments[index].macro).color)
                                .frame(width: max((geo.size.width - 4) * segments[index].share, 0))
                        }
                    }
                }
                .clipShape(Capsule())
            }
            .frame(height: min(barHeight, 16))
            .accessibilityHidden(true)
            Group {
                if typeSize.isAccessibilitySize {
                    // Größte Schrift: je Nährwert eine Zeile, damit Punkt, Name und Wert nicht auseinanderbrechen.
                    VStack(alignment: .leading, spacing: style.spacing.xs) {
                        item(.protein, protein, T("macro.protein"))
                        item(.carbs, carbs, T("macro.carbs"))
                        item(.fat, fat, T("macro.fat"))
                    }
                } else {
                    item(.protein, protein, T("macro.protein")) + Text(verbatim: "   ")
                        + item(.carbs, carbs, T("macro.carbs")) + Text(verbatim: "   ")
                        + item(.fat, fat, T("macro.fat"))
                }
            }
            .font(.subheadline)
            .foregroundColor(style.primaryText.color)
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    private func value(_ grams: Double) -> String {
        isEstimate ? ApproxDisplay.tileGramsText(grams) : "\(grams.whole) g"
    }

    /// Vorlesetext mit denselben Werten wie die Zeile (feste Werte exakt, Schätzungen gerundet).
    private var spoken: String {
        [(T("macro.protein"), protein), (T("macro.carbs"), carbs), (T("macro.fat"), fat)]
            .map { $0.0 + " " + value($0.1) }
            .joined(separator: ", ")
    }

    private func item(_ macro: SurfaceMacro, _ grams: Double, _ title: String) -> Text {
        Text(Image(systemName: "circle.fill")).foregroundColor(style.accent(for: macro).color)
            + Text(verbatim: "\u{00A0}\(title)\u{00A0}") + Text(verbatim: value(grams)).bold()
    }
}

/// Spanne als Band unter der Zahl: Spur, Band der Spanne in der neutralen Akzentfarbe, Marke beim Wert, Satz darunter.
struct Z2KcalBandLine: View {
    let band: Z2ResultHead.Band
    let caption: String
    var centered: Bool = false
    @ScaledMetric(relativeTo: .body) private var scaledTrack: CGFloat = 8
    private var track: CGFloat { min(scaledTrack, 14) }
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            GeometryReader { geo in
                let width: CGFloat = geo.size.width
                ZStack(alignment: .leading) {
                    Capsule().fill(style.cardBorder.color).frame(height: track)
                    Capsule()
                        .fill(style.kcalAccent.color.opacity(0.35))
                        .frame(width: max(width * (band.high - band.low), track), height: track)
                        .offset(x: width * band.low)
                    Circle()
                        .fill(style.primaryText.color)
                        .frame(width: track * 2, height: track * 2)
                        .offset(x: min(max(width * band.point - track, 0), max(width - track * 2, 0)))
                }
                .frame(height: track * 2)
            }
            .frame(height: track * 2)
            .accessibilityHidden(true)
            Text(caption)
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .multilineTextAlignment(centered ? .center : .leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: centered ? .center : .leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
