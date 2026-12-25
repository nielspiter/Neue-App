import SwiftUI

/// GP-0291 (Soll-Video 9.12.2026, Paket 3): Kalorien-Bilanz oben auf „Heute“ in drei Formen (`Z2Balance.Variant`).
/// Zahlen nur, wo `NewTodayView` Zahlen zeigt; Farben, Abstände und Radien aus `SurfaceStyle` (Test D276).
/// Bewusst ohne Ring: Leisten und Spalten, damit „Heute“ nicht wie die bekannte Ring-Ansicht anderer Apps aussieht.
struct Z2BalanceCard: View {
    let values: Z2Balance.Values
    let variant: Z2Balance.Variant
    /// Antippen öffnet die Tagesübersicht (wie bisher der Ring).
    var onOpenDay: (() -> Void)? = nil
    /// GP-0351 (Vorschau „Nährwerte als eigenes Feld“): false = Nährwerte nicht hier, sondern im eigenen Feld 2
    /// (`Z2MacroInfoCard`). Ab Werk true, alles wie bisher.
    var showsMacros: Bool = true

    @ScaledMetric(relativeTo: .title) private var bigNumber: CGFloat = 30
    @ScaledMetric(relativeTo: .body) private var barHeight: CGFloat = 10
    @ScaledMetric(relativeTo: .body) private var pageHeight: CGFloat = 230
    /// GP-0352 (Bündel 11, Punkt 7): Form B ohne Nährwerte (eigenes Feld 2) braucht keinen Platz für die drei Zeilen.
    /// Eine kleinere Mindesthöhe bleibt, weil eine Seiten-Ansicht im Scrollbereich sonst keine eigene Höhe hat.
    @ScaledMetric(relativeTo: .body) private var compactPageHeight: CGFloat = 170
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        Group {
            switch variant {
            case .a: overview
            case .b: twoPages
            case .c: scale
            case .d: dayBar
            case .e: zones
            case .f: equation
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(Z2Balance.accessibilityText(values, includesMacros: showsMacros))
        .accessibilityAddTraits(onOpenDay == nil ? [] : .isButton)
        .onTapGesture { onOpenDay?() }
    }

    // MARK: A „Alles auf einen Blick“

    private var overview: some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            // GP-0313: bei sehr großer Schrift untereinander statt abgeschnitten.
            Z2XxlStack(alignment: .top, spacing: style.spacing.s) {
                column(T("gp291.goal"), number(values.goal), symbol: "target")
                column(T("gp291.eaten"), number(values.eaten, approx: values.hasEstimates), symbol: "fork.knife")
                column(T("gp291.burned"), values.burned.map { number($0) } ?? "–", symbol: "flame")
            }
            deltaBar
            macroBars
            activityLine
        }
        .surfaceCard()
    }

    private func column(_ title: String, _ value: String, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Label(title, systemImage: symbol)
                .font(.caption.weight(.semibold))
                .foregroundColor(style.secondaryText.color)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(value)
                .font(.system(.title3, design: style.numberDesign).weight(.bold))
                .foregroundColor(style.primaryText.color)
                .monospacedDigit()
                .fixedSize(horizontal: false, vertical: true)
            Text(Z2Units.sentence("gp291.unit"))
                .font(.caption)
                .foregroundColor(style.secondaryText.color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: B „Zwei Seiten“

    private var twoPages: some View {
        TabView {
            intakePage.padding(.bottom, style.spacing.l)
            burnPage.padding(.bottom, style.spacing.l)
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .indexViewStyle(.page(backgroundDisplayMode: .always))
        .frame(minHeight: showsMacros ? pageHeight : compactPageHeight)
        .surfaceCard()
    }

    private var intakePage: some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            Text(T("gp291.page.intake")).font(.headline).foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            HStack(alignment: .firstTextBaseline, spacing: style.spacing.xs) {
                Text(number(values.eaten, approx: values.hasEstimates))
                    .font(.system(size: bigNumber, weight: .bold, design: style.numberDesign))
                    .foregroundColor(style.primaryText.color)
                    .monospacedDigit()
                Text(Z2Units.sentence("gp291.ofGoal", number(values.goal)))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
            }
            deltaBar
            macroBars
        }
    }

    private var burnPage: some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            Text(T("gp291.page.burn")).font(.headline).foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            HStack(alignment: .top, spacing: style.spacing.s) {
                column(T("gp291.burned"), values.burned.map { number($0) } ?? "–", symbol: "flame")
                VStack(alignment: .leading, spacing: style.spacing.xs) {
                    Label(T("gp291.steps"), systemImage: "figure.walk")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(style.secondaryText.color)
                    Text(values.steps.map { "\($0)" } ?? "–")
                        .font(.system(.title3, design: style.numberDesign).weight(.bold))
                        .foregroundColor(style.primaryText.color)
                        .monospacedDigit()
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            activityList
        }
    }

    // MARK: D „Ein Tagesbalken“ (GP-0328, Platz 2 der Startseite, Satz B)

    /// Große Zahl „noch offen“ (bzw. „über dem Ziel“), ein Balken aus den drei Nährwerten (kcal-Anteile am Ziel),
    /// darunter gegessen und Ziel, die Nährwerte und die Bewegung. Lage immer mit Wort (`deltaLabel`), nicht nur Farbe.
    private var dayBar: some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            Z2TwoPart(alignment: .firstTextBaseline, minGap: style.spacing.s) {
                Text(T(values.delta >= 0 ? "gp328.open" : "gp328.over"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(style.secondaryText.color)
                    .accessibilityAddTraits(.isHeader)
            } trailing: {
                deltaLabel
            }
            HStack(alignment: .firstTextBaseline, spacing: style.spacing.xs) {
                Text(number(abs(values.delta), approx: values.hasEstimates))
                    .font(.system(size: bigNumber, weight: .bold, design: style.numberDesign))
                    .foregroundColor(style.primaryText.color)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(Z2Units.sentence("gp291.unit"))
                    .font(.headline)
                    .foregroundColor(style.secondaryText.color)
            }
            segmentBar
            Z2TwoPart(minGap: style.spacing.s) {
                Text(Z2Units.sentence("gp328.eaten", number(values.eaten)))
            } trailing: {
                Text(Z2Units.sentence("gp328.goal", number(values.goal)))
            }
            .font(.caption)
            .foregroundColor(style.secondaryText.color)
            macroBars
            activityLine
        }
        .surfaceCard()
    }

    /// GP-0352 (Bündel 11, Punkt 7): stehen die Nährwerte im eigenen Feld 2 (`showsMacros` false), zeigt der Balken
    /// keine Aufteilung in Nährwert-Farben ohne Beschriftung, sondern nur gegessen gegen das Tagesziel.
    @ViewBuilder
    private var segmentBar: some View {
        if showsMacros {
            macroSegmentBar
        } else {
            bar(share: values.share / 1.5, color: stateColor, marker: 1 / 1.5)
        }
    }

    /// Ein Balken: Eiweiß, Kohlenhydrate und Fett als kcal-Anteile am Tagesziel, in ihren Farben; Rest grau.
    private var macroSegmentBar: some View {
        let shares: [(SurfaceMacro, Double)] = Z2Balance.macroShares(values)
        return GeometryReader { geo in
            HStack(spacing: 0) {
                ForEach(shares, id: \.0) { item in
                    Rectangle()
                        .fill(style.accent(for: item.0).color)
                        .frame(width: geo.size.width * item.1)
                }
                Spacer(minLength: 0)
            }
            .background(style.cardBorder.color)
            .clipShape(Capsule())
        }
        .frame(height: barHeight * 1.4)
        .accessibilityHidden(true)
    }

    // MARK: E „Zonen um den Tagesbedarf“ (GP-0330, Platz 3 der Startseite)

    /// Leiste mit drei Zonen (darunter, im Ziel, darüber) und einer Marke für „jetzt“; darunter in Worten, wie viel noch
    /// bis in die Zone fehlt. Zonen mit Wort beschriftet, nicht nur Farbe.
    private var zones: some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            Z2TwoPart(alignment: .firstTextBaseline, minGap: style.spacing.s) {
                Text(T("gp330.title"))
                    .font(.headline)
                    .foregroundColor(style.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
            } trailing: {
                Text(Z2Units.sentence("gp328.eaten", number(values.eaten, approx: values.hasEstimates)))
                    .font(.subheadline)
                    .monospacedDigit()
                    .foregroundColor(style.secondaryText.color)
            }
            zoneBar
            HStack {
                Text(T("gp330.zone.under"))
                Spacer(minLength: style.spacing.xs)
                Text(T("gp330.zone.in")).fontWeight(.semibold)
                Spacer(minLength: style.spacing.xs)
                Text(T("gp330.zone.over"))
            }
            .font(.caption)
            .foregroundColor(style.secondaryText.color)
            Text(zoneSentence)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            macroBars
        }
        .surfaceCard()
    }

    private var zoneSentence: String {
        if let toGo = Z2Balance.toZone(values) {
            return Z2Units.sentence("gp330.toGo", number(toGo.low), number(toGo.high))
        }
        return Z2Balance.deltaText(values)
    }

    /// Strecke von 0 bis 150 % des Solls; die Zone „im Ziel“ hervorgehoben (mit Kante), Marke beim Gegessenen.
    private var zoneBar: some View {
        let top: Double = max(values.goal * 1.5, values.eaten, 1)
        let zone = Z2Balance.targetZone(values) ?? (low: 0, high: 0)
        return GeometryReader { geo in
            let w: CGFloat = geo.size.width
            let x: (Double) -> CGFloat = { CGFloat(min(max($0 / top, 0), 1)) * w }
            ZStack(alignment: .leading) {
                Capsule().fill(style.cardBorder.color)
                Rectangle()
                    .fill(style.balanceGood.color.opacity(0.35))
                    .frame(width: max(x(zone.high) - x(zone.low), 2))
                    .overlay(Rectangle().strokeBorder(style.balanceGood.color, lineWidth: 1.5))
                    .offset(x: x(zone.low))
                Rectangle()
                    .fill(style.primaryText.color)
                    .frame(width: 3)
                    .offset(x: max(x(values.eaten) - 1.5, 0))
            }
        }
        .frame(height: barHeight * 1.6)
        .accessibilityHidden(true)
    }

    // MARK: F „Bilanz als Rechenzeile“ (GP-0331, Platz 4 der Startseite)

    /// Ziel − gegessen = offen als eine Rechenzeile, darunter der Nährwert-Balken, die Nährwerte und die Bewegung.
    private var equation: some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            Z2TwoPart(alignment: .firstTextBaseline, minGap: style.spacing.s) {
                Text(T("gp331.title"))
                    .font(.headline)
                    .foregroundColor(style.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
            } trailing: {
                deltaLabel
            }
            Z2XxlStack(alignment: .firstTextBaseline, spacing: style.spacing.s) {
                equationPart(number(values.goal), T("gp291.goal"))
                Text("\u{2212}").font(.title3).foregroundColor(style.secondaryText.color)
                equationPart(number(values.eaten, approx: values.hasEstimates), T("gp291.eaten"))
                Text("=").font(.title3).foregroundColor(style.secondaryText.color)
                equationPart(number(abs(values.delta)), T(values.delta >= 0 ? "gp331.open" : "gp331.over"), strong: true)
            }
            segmentBar
            macroBars
            activityLine
        }
        .surfaceCard()
    }

    private func equationPart(_ value: String, _ label: String, strong: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.system(.title2, design: style.numberDesign).weight(strong ? .bold : .regular))
                .monospacedDigit()
                .foregroundColor(strong ? style.primaryButtonFill.color : style.primaryText.color)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(label)
                .font(.caption)
                .foregroundColor(style.secondaryText.color)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
    }

    // MARK: C „Waage“

    private var scale: some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("gp291.scale.title"))
                    .font(.headline)
                    .foregroundColor(style.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: style.spacing.s)
                deltaLabel
            }
            scaleRow(T("gp291.eaten"), value: values.eaten, approx: values.hasEstimates, color: stateColor)
            scaleRow(T("gp291.burned"), value: values.burned ?? 0, approx: false, color: style.fatAccent.color,
                     missing: values.burned == nil)
            macroBars
            activityLine
        }
        .surfaceCard()
    }

    /// Leiste von 0 bis 150 % des Solls; der Strich markiert das Soll.
    private func scaleRow(_ title: String, value: Double, approx: Bool, color: Color, missing: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Z2TwoPart(minGap: style.spacing.s) {
                Text(title).font(.subheadline).foregroundColor(style.secondaryText.color)
            } trailing: {
                Text(missing ? "–" : Z2Units.sentence("gp291.kcalOf", number(value, approx: approx), number(values.goal)))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(style.primaryText.color)
                    .monospacedDigit()
            }
            bar(share: values.goal > 0 ? min(max(value / values.goal, 0), 1.5) / 1.5 : 0, color: color,
                marker: 1 / 1.5)
        }
    }

    // MARK: Gemeinsame Teile

    private var stateColor: Color {
        switch values.state {
        case .under: return style.kcalAccent.color
        case .inTarget: return style.balanceGood.color
        case .over: return style.destructiveText.color
        }
    }

    private var deltaLabel: some View {
        Label(Z2Balance.deltaText(values), systemImage: values.state.symbol)
            .font(.subheadline.weight(.semibold))
            .foregroundColor(stateColor)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Abstand zum Soll: Leiste bis 150 %, Strich beim Soll, darunter der Satz (Farbe und Wort).
    private var deltaBar: some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            bar(share: values.share / 1.5, color: stateColor, marker: 1 / 1.5)
            deltaLabel
        }
    }

    @ViewBuilder
    private var macroBars: some View {
        if showsMacros {
            VStack(spacing: style.spacing.xs) {
                ForEach(style.macroOrder, id: \.self) { macro in
                    macroRow(macro)
                }
            }
        }
    }

    private func macroRow(_ macro: SurfaceMacro) -> some View {
        let eaten: Double
        let goal: Double?
        switch macro {
        case .protein: eaten = values.protein; goal = values.proteinGoal
        case .carbs: eaten = values.carbs; goal = values.carbsGoal
        case .fat: eaten = values.fat; goal = values.fatGoal
        }
        let share: Double = (goal ?? 0) > 0 ? min(max(eaten / (goal ?? 1), 0), 1) : 0
        return HStack(spacing: style.spacing.s) {
            Text(macroTitle(macro))
                .font(.caption.weight(.semibold))
                .foregroundColor(style.secondaryText.color)
                .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
                .layoutPriority(1)
            bar(share: share, color: style.accent(for: macro).color, marker: nil)
                .frame(maxWidth: .infinity)
            Text(goal.map { T("gp291.gramsOf", Int(eaten.rounded()), Int($0.rounded())) } ?? T("gp291.grams", Int(eaten.rounded())))
                .font(.caption)
                .foregroundColor(style.primaryText.color)
                .monospacedDigit()
                .frame(minWidth: 0, maxWidth: .infinity, alignment: .trailing)
                .layoutPriority(1)
        }
    }

    private func macroTitle(_ macro: SurfaceMacro) -> String {
        switch macro {
        case .protein: return T("gp291.macro.protein")
        case .carbs: return T("gp291.macro.carbs")
        case .fat: return T("gp291.macro.fat")
        }
    }

    /// Schritte und Bewegungen als kurze Zeile mit Symbolen.
    @ViewBuilder
    private var activityLine: some View {
        if values.steps != nil || !values.activities.isEmpty {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: style.spacing.s) { activityChips }
                VStack(alignment: .leading, spacing: style.spacing.xs) { activityChips }
            }
        }
    }

    @ViewBuilder
    private var activityChips: some View {
        if let steps = values.steps {
            chip(symbol: "figure.walk", text: T("gp291.stepsValue", steps))
        }
        ForEach(Array(values.activities.enumerated()), id: \.offset) { _, activity in
            chip(symbol: activity.symbol, text: activityText(activity))
        }
    }

    private var activityList: some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            if values.activities.isEmpty {
                Text(T("gp291.noActivity"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(Array(values.activities.enumerated()), id: \.offset) { _, activity in
                HStack(spacing: style.spacing.s) {
                    Image(systemName: activity.symbol).foregroundColor(style.secondaryText.color)
                    Text(activity.title).foregroundColor(style.primaryText.color)
                    Spacer(minLength: style.spacing.s)
                    Text(activityText(activity))
                        .foregroundColor(style.secondaryText.color)
                        .monospacedDigit()
                }
                .font(.footnote)
            }
        }
    }

    private func activityText(_ activity: Z2Balance.Activity) -> String {
        activity.kcal.map { Z2Units.sentence("gp291.activityKcal", activity.minutes, Z2Balance.energy(Double($0))) }
            ?? T("gp291.activityMin", activity.minutes)
    }

    private func chip(symbol: String, text: String) -> some View {
        Label(text, systemImage: symbol)
            .font(.caption)
            .foregroundColor(style.secondaryTextOnTint.color)
            .padding(.horizontal, style.spacing.s)
            .padding(.vertical, style.spacing.xs)
            .background(style.cardBorder.color, in: Capsule())
            .fixedSize()
    }

    /// Waagerechte Leiste; `marker` zeigt das Soll als Strich (Anteil der ganzen Breite).
    private func bar(share: Double, color: Color, marker: Double?) -> some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(style.cardBorder.color)
                Capsule().fill(color).frame(width: geo.size.width * min(max(share, 0), 1))
                if let marker {
                    Rectangle()
                        .fill(style.primaryText.color)
                        .frame(width: 2, height: geo.size.height + style.spacing.xs)
                        .offset(x: geo.size.width * marker - 1)
                }
            }
        }
        .frame(height: barHeight)
        .accessibilityHidden(true)
    }

    /// Zahl in der gewählten Energie-Einheit; Schätzungen mit „ca.“.
    private func number(_ value: Double, approx: Bool = false) -> String {
        let text: String = Z2Balance.energy(value)
        return approx ? T("gp291.approx", text) : text
    }
}
