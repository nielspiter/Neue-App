import SwiftUI

/// GP-0300 (Rückmeldung Niels 9.12., Teil 2): „Heute“ mit zwei Feldern, wenn der Sollbereich eingeschaltet ist
/// (`Z2TargetRange.isOn`). Feld 1: Kalorien gegen den Sollbereich als Leiste mit Sollband und Strich für den Tagesbedarf.
/// Feld 2: Eiweiß, Kohlenhydrate, Fett nur zur Orientierung, mit Richtwert, ohne Wertung. Farben und Maße aus
/// `SurfaceStyle` (Test D276).

/// Feld 1: Leiste von 0 bis über den Bereich, Band = Sollbereich, Strich = Tagesbedarf, Marke = heute zugeführt.
struct Z2RangeCard: View {
    let range: Z2TargetRange.Range
    let eaten: Double
    let hasEstimates: Bool
    /// GP-0301: laufender Tag, „zu wenig“ noch nicht werten (Schalter `Z2TargetRange.neutralToday`).
    var isRunningDay: Bool = false
    /// GP-0314: Tagesziel des Plans. Liegt es zum Schutz über dem Bereich (Schutz-Bremse) und bleibt der Tag darunter,
    /// heißt „darüber“ hier kein Tadel, sondern ein ruhiger Hinweis.
    var targetKcal: Double? = nil
    /// GP-0343 (H4): Das Ziel hat wirklich die Schutz-Bremse angehoben (`Z2TargetRange.brakeRaised`). Nur dann „zum Schutz“.
    var targetBraked: Bool = false
    /// GP-0321 (Vorschau „Startseite Platz 1“): Kapsel „Noch x“ im Kopf der Karte.
    var showsCapsule: Bool = false
    var onOpenDay: (() -> Void)? = nil
    @ScaledMetric(relativeTo: .body) private var track: CGFloat = 14
    private var style: SurfaceStyle { SurfaceStyle.current }

    private var position: Z2TargetRange.Position { Z2TargetRange.position(eaten: eaten, in: range) }
    /// Rechtes Ende der Leiste: etwas über der oberen Grenze bzw. über dem Gegessenen.
    private var scaleMax: Double { max(range.high * 1.25, eaten * 1.05, 1) }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("gp300.range.title"))
                    .font(.headline)
                    .foregroundColor(style.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
                if showsCapsule, let rest = Z2PreviewFlags.capsuleKcal(eaten: eaten, in: range) {
                    Text(Z2Units.sentence("gp321.capsule", number(rest)))
                        .font(.caption.weight(.semibold))
                        .monospacedDigit()
                        .foregroundColor(style.secondaryTextOnTint.color)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .padding(.horizontal, style.spacing.s)
                        .padding(.vertical, style.spacing.xs)
                        .background(Capsule().fill(style.cardBorder.color))
                }
                Spacer(minLength: style.spacing.s)
                Text(Z2Units.sentence("gp300.range.eaten", number(eaten, approx: hasEstimates)))
                    .font(.system(.title3, design: style.numberDesign).weight(.bold))
                    .monospacedDigit()
                    .foregroundColor(style.primaryText.color)
            }
            bar
            Z2TwoPart(minGap: style.spacing.s) {
                Text(Z2Units.sentence("gp300.range.band", number(range.low), number(range.high)))
            } trailing: {
                Text(Z2Units.sentence("gp300.range.need", number(range.need)))
            }
            .font(.caption)
            .foregroundColor(style.secondaryText.color)
            Label(statusText, systemImage: statusSymbol)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(statusColor)
                .fixedSize(horizontal: false, vertical: true)
            Text(Z2Units.relabel(differenceText))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            if range.raisedByFloor {
                Text(T("gp300.range.floor"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .contentShape(Rectangle())
        .onTapGesture { onOpenDay?() }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(onOpenDay == nil ? [] : .isButton)
    }

    private var bar: some View {
        GeometryReader { geo in
            let w: CGFloat = geo.size.width
            let x: (Double) -> CGFloat = { CGFloat(min(max($0 / scaleMax, 0), 1)) * w }
            ZStack(alignment: .leading) {
                Capsule().fill(style.cardBorder.color)
                // Sollband
                Rectangle()
                    .fill(style.balanceGood.color.opacity(0.35))
                    .frame(width: max(x(range.high) - x(range.low), 2))
                    // GP-0326: Kante in voller Farbe, damit das Band auch gegen die Karte erkennbar ist (Fläche allein 1,98:1).
                    .overlay(Rectangle().strokeBorder(style.balanceGood.color, lineWidth: 1.5))
                    .offset(x: x(range.low))
                // Zugeführt
                Capsule()
                    .fill(statusColor)
                    .frame(width: max(x(eaten), 2), height: track / 2)
                // Tagesbedarf
                Rectangle()
                    .fill(style.primaryText.color)
                    .frame(width: 2, height: track + style.spacing.s)
                    .offset(x: x(range.need) - 1)
            }
        }
        .frame(height: track)
        .accessibilityHidden(true)
    }

    /// Unter dem Bereich an einem laufenden Tag: neutral „unterwegs“ statt Wertung.
    private var onTheWay: Bool { isRunningDay && position == .below }

    /// GP-0314: über dem Bereich, aber im angehobenen Schutz-Ziel (GP-0343: nur bei echter Bremse).
    private var raisedForSafety: Bool {
        Z2TargetRange.raisedForSafety(eaten: eaten, target: targetKcal, in: range, braked: targetBraked)
    }

    /// GP-0343 (H4): über dem Bereich, aber im Tagesziel, das aus einem anderen Grund darüber liegt: neutral, ohne Schild.
    private var targetAbove: Bool {
        Z2TargetRange.targetAbove(eaten: eaten, target: targetKcal, in: range)
    }

    private var statusText: String {
        if onTheWay, let toGo = Z2TargetRange.stillToGo(eaten: eaten, in: range) {
            return Z2Units.sentence("gp301.range.onTheWay", number(toGo.low), number(toGo.high))
        }
        if raisedForSafety { return T("gp314.range.raised") }
        if targetAbove { return T("gp343.range.targetAbove") }
        switch position {
        case .below: return Z2Units.sentence("gp300.range.below", number(range.low - eaten))
        case .inside: return T("gp300.range.inside")
        case .above: return Z2Units.sentence("gp300.range.above", number(eaten - range.high))
        }
    }

    private var statusSymbol: String {
        if onTheWay { return "figure.walk" }
        if raisedForSafety { return "shield" }
        if targetAbove { return "info.circle" }
        switch position {
        case .below: return "arrow.down.right"
        case .inside: return "checkmark"
        case .above: return "arrow.up.right"
        }
    }

    private var statusColor: Color {
        if onTheWay || targetAbove { return style.secondaryText.color }
        switch position {
        case .below: return style.kcalAccent.color
        case .inside: return style.balanceGood.color
        case .above: return style.destructiveText.color
        }
    }

    private var differenceText: String {
        let diff: Double = Z2TargetRange.difference(eaten: eaten, in: range)
        // GP-0348: `number` ist schon in der gewählten Einheit, darum `Z2Units.sentence` statt `T()`.
        return diff >= 0 ? Z2Units.sentence("gp300.range.surplus", number(diff))
                         : Z2Units.sentence("gp300.range.deficit", number(-diff))
    }

    /// „ca.“ nur an der großen Zahl „gegessen“ (höchstens einmal je Bildschirm, `NewSurfaceWording`).
    private func number(_ value: Double, approx: Bool = false) -> String {
        let text: String = Z2Balance.energy(value)
        return approx ? T("gp291.approx", text) : text
    }
}

/// Feld 2: Eiweiß, Kohlenhydrate, Fett nur zur Orientierung (keine Wertung „im Ziel“), Balken bis zum Richtwert.
struct Z2MacroInfoCard: View {
    let summary: NewTodaySummary
    /// GP-0379: auf „Heute“ alle drei nebeneinander, klar kleiner als die Hauptzahl; die Tagesübersicht liegt einen Tipp tiefer.
    var isBrief: Bool = false
    /// Neue Gestaltung (`LookVariant.bold`): die drei Werte etwas größer unter dem großen Teller.
    var isBold: Bool = false
    @Environment(\.dynamicTypeSize) private var typeSize
    private var style: SurfaceStyle { SurfaceStyle.current }

    /// Volle Spur = Richtwert oder, wenn mehr gegessen ist, das Gegessene (`notch` zeigt dann den Richtwert).
    static func share(_ eaten: Double, of guide: Double?) -> Double {
        guard let guide, guide > 0, eaten.isFinite else { return 0 }
        return min(max(eaten / guide, 0), 1)
    }

    /// Lage des Richtwerts im vollen Balken, wenn mehr gegessen ist: 182 von 119 sieht anders aus als 398 von 393.
    static func notch(_ eaten: Double, of guide: Double?) -> Double? {
        guard let guide, guide > 0, eaten.isFinite, eaten > guide else { return nil }
        return guide / eaten
    }

    var body: some View {
        if isBrief { brief } else { full }
    }

    /// Drei schmale Spalten ohne Etikett; bei Bedienungshilfen-Schriftgrößen drei Zeilen untereinander. „Nur zur Orientierung“ steht
    /// in der Tagesübersicht und wird vorgelesen.
    private var brief: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Z2XxlStack(alignment: .top, spacing: style.spacing.m) {
                ForEach(style.macroOrder, id: \.self) { macro in
                    column(macro)
                }
            }
            missingLine
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    private var full: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            // GP-0370 (D1): drei schmale Spalten nebeneinander; bei Bedienungshilfen-Schriftgrößen untereinander.
            Z2XxlStack(alignment: .top, spacing: typeSize.isAccessibilitySize ? style.spacing.l : style.spacing.m) {
                ForEach(style.macroOrder, id: \.self) { macro in
                    column(macro)
                }
            }
            missingLine
            Text(T("gp300.macros.note"))
                .font(.caption)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        // GP-0373: ohne eigene Karte; die drei Balken stehen ruhig unter dem Teller.
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    /// K12: Fehlt in einem Eintrag ein Nährwert, steht es unter der Summe (sie ist dann eher zu klein).
    @ViewBuilder
    private var missingLine: some View {
        if let note = summary.missingNote {
            Text(note)
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Vorgelesen mit dem Wort „Richtwert“ (sichtbar steht nur „82 / 140 g“ mit dem Etikett „Nur zur Orientierung“).
    private var spoken: String {
        let parts: [String] = style.macroOrder.map { macro in
            let eaten: Int = Int(summary.eatenAmount(macro).rounded())
            let value: String = summary.targetAmount(macro).map { T("gp300.macros.value", eaten, Int($0.rounded())) }
                ?? T("gp291.grams", eaten)
            return title(macro) + " " + value
        }
        let missing: [String] = summary.missingNote.map { [$0] } ?? []
        return ([T("gp300.macros.title"), T("gp300.macros.note")] + parts + missing).joined(separator: ", ")
    }

    private func title(_ macro: SurfaceMacro) -> String {
        switch macro {
        case .protein: return T("gp291.macro.protein")
        case .carbs: return T("gp291.macro.carbs")
        case .fat: return T("gp291.macro.fat")
        }
    }

    private func column(_ macro: SurfaceMacro) -> some View {
        let eaten: Double = summary.eatenAmount(macro)
        let guide: Double? = summary.targetAmount(macro).flatMap { $0 > 0 ? $0 : nil }
        return VStack(alignment: .leading, spacing: style.spacing.xs) {
            // Ein langes Wort wird kleiner, seine Zeile bleibt so hoch wie die der Nachbarn.
            ZStack(alignment: .leading) {
                Text(verbatim: "X").hidden()
                Text(title(macro))
                    .foregroundColor(style.secondaryText.color)
                    .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                    .minimumScaleFactor(0.7)
            }
            .font(.subheadline)
            amount(eaten, guide: guide)
                .lineLimit(typeSize.isAccessibilitySize ? nil : 1)
                .minimumScaleFactor(0.7)
            bar(eaten, guide: guide)
                .padding(.top, 2)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// „104 g von 119“ als ein Text: So geht in keiner Schriftgröße der Abstand vor „von“ verloren.
    private func amount(_ eaten: Double, guide: Double?) -> Text {
        let number: Text = Text(T("gp291.grams", Int(eaten.rounded())))
            .font(isBrief && !isBold ? .body.weight(.semibold) : .title3.weight(.medium))
            .foregroundColor(style.primaryText.color)
        guard let guide else { return number }
        return number + Text(verbatim: " ").font(.footnote)
            + Text(T("gp374.macro.of", Int(guide.rounded()))).font(.footnote).foregroundColor(style.secondaryText.color)
    }

    /// Spur 4 hoch (größte Schrift 8), eine ruhige Farbe für alle drei; keine Wertung.
    private func bar(_ eaten: Double, guide: Double?) -> some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Z2PlateTone.bar.color)
                Capsule().fill(style.primaryText.color)
                    .frame(width: geo.size.width * CGFloat(Self.share(eaten, of: guide)))
                if let notch = Self.notch(eaten, of: guide) { Z2GuideNotch(share: notch, width: geo.size.width) }
            }
        }
        .frame(height: typeSize.isAccessibilitySize ? 8 : 4)
        .accessibilityHidden(true)
    }
}

/// Kerbe im vollen Balken an der Stelle des Richtwerts.
struct Z2GuideNotch: View {
    let share: Double
    let width: CGFloat

    var body: some View {
        Rectangle()
            .fill(SurfaceStyle.current.background.color)
            .frame(width: 3)
            .offset(x: min(max(width * CGFloat(share) - 1.5, 0), max(width - 6, 0)))
    }
}

/// GP-0309: einmaliger Hinweis beim ersten Sollbereich (Schlüssel `gp.rangeIntroSeen`).
enum Z2RangeIntro {
    static let seenKey = "gp.rangeIntroSeen"
}

struct Z2RangeIntroCard: View {
    var onDismiss: () -> Void
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Label(T("gp309.intro.title"), systemImage: "target")
                .font(.headline)
                .foregroundColor(style.primaryText.color)
            Text(T("gp309.intro.text"))
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("gp309.intro.ok"), action: onDismiss)
                .buttonStyle(SurfaceSecondaryButtonStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }
}

/// GP-0343 (H3): ruhige, einmalige Meldung, wenn das Tagesziel in den Sollbereich gerückt wurde (Tempo passt dazu).
/// Kein Druck, kein Lob; bleibt, bis „Verstanden“ getippt ist (Schlüssel `Z2TargetRange.syncNoteKey`).
struct Z2RangeSyncNoteCard: View {
    var onDismiss: () -> Void
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Label(T("gp343.sync.title"), systemImage: "info.circle")
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("gp343.sync.text"))
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            Button(T("gp343.sync.ok"), action: onDismiss)
                .buttonStyle(SurfaceSecondaryButtonStyle())
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }
}
