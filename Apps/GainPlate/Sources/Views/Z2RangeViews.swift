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
    private var style: SurfaceStyle { SurfaceStyle.current }

    /// Der Richtwert steht bei drei Vierteln der Spur; darüber hinaus läuft der Balken bis ein Drittel mehr weiter.
    static let guideShare: Double = 0.75

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            // GP-0370 (D1): drei schmale Spalten nebeneinander; bei Bedienungshilfen-Schriftgrößen untereinander.
            Z2XxlStack(alignment: .top, spacing: style.spacing.m) {
                ForEach(style.macroOrder, id: \.self) { macro in
                    column(macro)
                }
            }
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

    /// Vorgelesen mit dem Wort „Richtwert“ (sichtbar steht nur „82 / 140 g“ mit dem Etikett „Nur zur Orientierung“).
    private var spoken: String {
        let parts: [String] = style.macroOrder.map { macro in
            let eaten: Int = Int(summary.eatenAmount(macro).rounded())
            let value: String = summary.targetAmount(macro).map { T("gp300.macros.value", eaten, Int($0.rounded())) }
                ?? T("gp291.grams", eaten)
            return title(macro) + " " + value
        }
        return ([T("gp300.macros.title"), T("gp300.macros.note")] + parts).joined(separator: ", ")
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
        let ratio: Double = guide.map { max(eaten / $0, 0) } ?? 0
        return VStack(alignment: .leading, spacing: style.spacing.xs) {
            Text(title(macro))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: style.spacing.xs) { amount(eaten).fixedSize(); target(guide).fixedSize() }
                VStack(alignment: .leading, spacing: 0) { amount(eaten); target(guide) }
            }
            bar(macro, ratio: ratio, hasGuide: guide != nil)
                .padding(.top, style.spacing.xs)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func amount(_ eaten: Double) -> some View {
        Text(T("gp291.grams", Int(eaten.rounded())))
            .font(.title3)
            .foregroundColor(style.primaryText.color)
    }

    @ViewBuilder private func target(_ guide: Double?) -> some View {
        if let guide {
            Text(T("gp374.macro.of", Int(guide.rounded())))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
        }
    }

    /// Spur 4 hoch, Strich am Richtwert; was darüber hinausgeht, blasser dahinter. Keine Wertung.
    private func bar(_ macro: SurfaceMacro, ratio: Double, hasGuide: Bool) -> some View {
        GeometryReader { geo in
            let width: CGFloat = geo.size.width
            let filled: CGFloat = width * CGFloat(min(ratio, 1) * Self.guideShare)
            let beyond: CGFloat = width * CGFloat(min(ratio * Self.guideShare, 1))
            ZStack(alignment: .leading) {
                Capsule().fill(Z2PlateTone.track.color).frame(height: 4)
                if ratio > 1 {
                    Capsule().fill(style.accent(for: macro).color.opacity(0.42)).frame(width: beyond, height: 4)
                }
                Capsule().fill(style.accent(for: macro).color).frame(width: filled, height: 4)
                if hasGuide {
                    Rectangle().fill(style.primaryText.color).frame(width: 2, height: 12)
                        .offset(x: width * CGFloat(Self.guideShare) - 1)
                }
            }
            .frame(height: 12)
        }
        .frame(height: 12)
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
