import SwiftUI

/// GP-0049 (D219, Inventar Nr. 46, Stufe 2): Ballaststoffe, Zucker und Natrium als drei kleine Ringe statt reiner Zahlen.
/// Nur Anzeige aus den vorhandenen Tageswerten (`NewTodayMicros`); gespeichert wird nichts. Ohne Wertung: jeder Ring hat
/// seine eigene ruhige Farbe, kein Rot, kein „zu viel“; über dem Richtwert bleibt der Ring einfach voll.
/// Im Schutzfall (`showsTargets == false`) gibt es keinen Richtwert und keinen Füllstand, nur die Zahl.
enum Z2MicroRings {
    /// Nur in Stufe 2 (gleiche Regel wie überall, über `SurfaceStyle.current`).
    static func isOn(defaults: UserDefaults = .standard, fallback: Bool = SurfaceStyle.stage2Default) -> Bool {
        SurfaceStyle.isStage2(defaults: defaults, fallback: fallback)
    }

    /// Richtwerte je Tag in der Anzeige-Einheit, nur wo die App sie schon hat (`NutrientTargets`): Ballaststoffe 30 g,
    /// Natrium 2400 mg (entspricht 6 g Salz). Zucker hat keinen Richtwert: leerer Ring mit Zahl, wie im Schutzfall.
    static func reference(for key: String) -> Double? {
        switch key {
        case "fiber": return 30
        case "sodium": return 2400
        default: return nil
        }
    }

    struct Ring: Equatable {
        let key: String
        /// 0…1; nil = kein Füllstand (Wert unbekannt oder Schutzfall). Über dem Richtwert: 1.
        let fill: Double?
        /// Zahl im Ring, z. B. „12 g“ oder „–“ (unbekannt, nie 0).
        let valueText: String
        /// Zeile darunter, z. B. „von 30 g“; leer im Schutzfall.
        let referenceText: String
        let amount: Double?
        let reference: Double?
        let unit: String
        let titleKey: String
        /// Ganze Prozent des Richtwerts (kann über 100 liegen); nil wie `fill`. Nur für den Vorlesetext.
        let percent: Int?
    }

    /// Reine Funktion: aus den Tageswerten die drei Ringe.
    static func rings(from micros: NewTodayMicros, showsTargets: Bool) -> [Ring] {
        micros.values.map { ring(for: $0, showsTargets: showsTargets) }
    }

    /// GP-0179 (GainPlate · Masterplan Nr. 1, E12): Auf den Kacheln von „Heute“ steht kein Natrium mehr, nur Ballaststoffe
    /// und Zucker. Natrium bleibt gespeichert und im Lebensmittel- und Eintrag-Detail sichtbar.
    static let todayKeys: [String] = ["fiber", "sugars"]

    /// Ringe für die Kacheln von „Heute“ (ohne Natrium).
    static func todayRings(from micros: NewTodayMicros, showsTargets: Bool) -> [Ring] {
        rings(from: micros, showsTargets: showsTargets).filter { todayKeys.contains($0.key) }
    }

    static func ring(for value: NewTodayMicros.Value, showsTargets: Bool) -> Ring {
        let reference: Double? = showsTargets ? Self.reference(for: value.key) : nil
        var fill: Double?
        var percent: Int?
        if let amount = value.amount, let reference, reference > 0 {
            fill = min(max(amount / reference, 0), 1)
            percent = Int((amount / reference * 100).rounded())
        }
        let refText: String
        if let reference {
            refText = T("ns.micro.ring.of", "\(Int(reference.rounded())) \(value.unit)")
        } else {
            refText = ""
        }
        return Ring(key: value.key, fill: fill, valueText: NewTodayMicros.text(value), referenceText: refText,
                    amount: value.amount, reference: reference, unit: value.unit, titleKey: value.titleKey, percent: percent)
    }

    /// Vorlesetext je Ring, ohne Wertung.
    static func spokenText(_ ring: Ring) -> String {
        let title = T(ring.titleKey)
        guard ring.amount != nil else { return T("ns.micro.ring.a11y.unknown", title) }
        if let percent = ring.percent, let reference = ring.reference {
            return T("ns.micro.ring.a11y.known", title, ring.valueText, "\(Int(reference.rounded())) \(ring.unit)", percent)
        }
        return T("ns.micro.ring.a11y.plain", title, ring.valueText)
    }

    // MARK: Farben

    /// Ruhige, eigene Farben (nicht die der Nährwerte Eiweiß/Kohlenhydrate/Fett, kein Rot). Ring gegen Restspur und
    /// gegen die Karte mindestens 3:1 (Grafik, WCAG 1.4.11), hell und dunkel: `Z2MicroRingsTests`.
    static func accent(for key: String) -> SurfaceColor {
        switch key {
        case "fiber": return SurfaceColor(light: 0x2B5F9E, dark: 0x8DB4EA)
        case "sugars": return SurfaceColor(light: 0x8A3F7A, dark: 0xE0A0D2)
        default: return SurfaceColor(light: 0x7A4B2A, dark: 0xE0B08A)
        }
    }

    /// Deckkraft der Restspur (Ringfarbe über der Karte).
    static let trackOpacity: Double = 0.35

    static func track(for key: String, style: SurfaceStyle) -> SurfaceColor {
        let accent = accent(for: key)
        return SurfaceColor(light: SurfaceStyle.mix(accent.light, over: style.card.light, opacity: trackOpacity),
                            dark: SurfaceStyle.mix(accent.dark, over: style.card.dark, opacity: trackOpacity))
    }

    static let ringDiameter: CGFloat = 56
    static let lineWidth: CGFloat = 6
}

/// Ein kleiner Ring mit Zahl darin und Name darunter (wächst mit großer Schrift).
/// GP-0080 (D250): bei größter Schrift in Stufe 2 steht die Zahl neben dem Ring statt darin, Texte dürfen umbrechen.
struct Z2MicroRingView: View {
    let ring: Z2MicroRings.Ring
    let style: SurfaceStyle
    @ScaledMetric(relativeTo: .body) private var diameter: CGFloat = Z2MicroRings.ringDiameter
    @Environment(\.dynamicTypeSize) private var typeSize
    /// GP-0338 (Vorschau „weniger Ringe“): Balken statt Ring.
    @AppStorage(Z2PreviewFlags.fewerRingsKey) private var fewerRings = false
    @ScaledMetric(relativeTo: .body) private var barHeight: CGFloat = Z2MicroRings.lineWidth

    private var wide: Bool { Z2XxlLayout.stacked(for: typeSize, stage2: SurfaceStyle.isStage2()) }

    private func circle(_ accent: SurfaceColor, valueInside: Bool) -> some View {
        ZStack {
            Circle().stroke(Z2MicroRings.track(for: ring.key, style: style).color, lineWidth: Z2MicroRings.lineWidth)
            if let fill = ring.fill, fill > 0 {
                Circle().trim(from: 0, to: fill)
                    .stroke(accent.color, style: StrokeStyle(lineWidth: Z2MicroRings.lineWidth, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .z2FillAnimation(value: fill)
            }
            if valueInside {
                Text(ring.valueText)
                    .font(.footnote.weight(.semibold)).monospacedDigit()
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .foregroundColor(style.primaryText.color)
                    .padding(Z2MicroRings.lineWidth + 2)
            }
        }
        .frame(width: diameter, height: diameter)
    }

    /// GP-0338: Zahl, Name, waagrechter Balken (Anteil am Richtwert, höchstens voll) und Richtwert; ohne Wertung.
    private func bar(_ accent: SurfaceColor) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Text(ring.valueText)
                .font(.headline).monospacedDigit()
                .foregroundColor(style.primaryText.color)
                .modifier(Z2NumberLine(minScale: 0.7))
            Text(T(ring.titleKey))
                .font(.caption)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Z2MicroRings.track(for: ring.key, style: style).color)
                    if let fill = ring.fill, fill > 0 {
                        Capsule().fill(accent.color).frame(width: max(geo.size.width * fill, barHeight))
                    }
                }
            }
            .frame(height: barHeight)
            if !ring.referenceText.isEmpty {
                Text(ring.referenceText)
                    .font(.caption2)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    var body: some View {
        let accent = Z2MicroRings.accent(for: ring.key)
        Group {
            if fewerRings && SurfaceStyle.isStage2() {
                bar(accent)
            } else if wide {
                HStack(alignment: .center, spacing: style.spacing.s) {
                    circle(accent, valueInside: false)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(ring.valueText)
                            .font(.headline).monospacedDigit()
                            .foregroundColor(style.primaryText.color)
                        Text(T(ring.titleKey))
                            .font(.caption)
                            .foregroundColor(style.secondaryText.color)
                        if !ring.referenceText.isEmpty {
                            Text(ring.referenceText)
                                .font(.caption2)
                                .foregroundColor(style.secondaryText.color)
                        }
                    }
                    .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0)
                }
            } else {
                VStack(spacing: style.spacing.xs) {
                    circle(accent, valueInside: true)
                    Text(T(ring.titleKey))
                        .font(.caption).lineLimit(2).minimumScaleFactor(0.7).multilineTextAlignment(.center)
                        .foregroundColor(style.secondaryText.color)
                    if !ring.referenceText.isEmpty {
                        Text(ring.referenceText)
                            .font(.caption2).lineLimit(1).minimumScaleFactor(0.7)
                            .foregroundColor(style.secondaryText.color)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 44)
        .surfaceCard()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Z2MicroRings.spokenText(ring))
    }
}
