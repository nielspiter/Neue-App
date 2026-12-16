import SwiftUI

/// GP-0295 (Soll-Video 9.12.2026, Paket 5): Karten für „Fortschritt“ mit eigenen Formen (Strecke, Skala, Leisten), Regeln in
/// `Z2ProgressBoard`. Farben, Abstände und Radien aus `SurfaceStyle` (Test D276), keine eigenen Animationen (Test D283).

/// Gewichtsweg: Start, jetzt, Ziel auf einer Strecke.
struct Z2WeightJourneyCard: View {
    let journey: Z2ProgressBoard.Journey
    @ScaledMetric(relativeTo: .body) private var track: CGFloat = 12
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            HStack(alignment: .firstTextBaseline) {
                Text(T("gp295.journey.title"))
                    .font(.headline)
                    .foregroundColor(style.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: style.spacing.s)
                Text(T("gp295.journey.percent", Int((journey.progress * 100).rounded())))
                    .font(.headline)
                    .monospacedDigit()
                    .foregroundColor(style.balanceGood.color)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(style.cardBorder.color)
                    Capsule().fill(style.balanceGood.color)
                        .frame(width: max(track, geo.size.width * journey.progress))
                    Circle()
                        .fill(style.card.color)
                        .overlay(Circle().strokeBorder(style.primaryText.color, lineWidth: 2))
                        .frame(width: track + style.spacing.xs, height: track + style.spacing.xs)
                        .offset(x: min(max(geo.size.width * journey.progress - (track + style.spacing.xs) / 2, 0),
                                       geo.size.width - track - style.spacing.xs))
                }
            }
            .frame(height: track + style.spacing.xs)
            .accessibilityHidden(true)
            HStack(alignment: .top) {
                point(T("gp295.journey.start"), Units.massText(journey.startKg), alignment: .leading)
                Spacer(minLength: style.spacing.s)
                point(T("gp295.journey.now"), Units.massText(journey.currentKg), alignment: .center)
                Spacer(minLength: style.spacing.s)
                point(T("gp295.journey.goal"), Units.massText(journey.goalKg), alignment: .trailing)
            }
            Text(T("gp295.journey.change", Units.massText(journey.changeKg, signed: true)))
                .font(.subheadline)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }

    private func point(_ title: String, _ value: String, alignment: HorizontalAlignment) -> some View {
        VStack(alignment: alignment, spacing: style.spacing.xs) {
            Text(title).font(.caption).foregroundColor(style.secondaryText.color)
            Text(value).font(.subheadline.weight(.semibold)).monospacedDigit().foregroundColor(style.primaryText.color)
        }
    }
}

/// BMI als durchgehende Skala mit den üblichen Grenzen und einer Markierung.
struct Z2BmiScaleCard: View {
    let bmi: Double
    var onExplain: (() -> Void)? = nil
    @ScaledMetric(relativeTo: .body) private var track: CGFloat = 10
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let band: Int = NewProgressSummary.bmiBand(bmi)
        let names: [String] = ["ns.bmi.band0", "ns.bmi.band1", "ns.bmi.band2", "ns.bmi.band3"]
        VStack(alignment: .leading, spacing: style.spacing.s) {
            VStack(alignment: .leading, spacing: style.spacing.s) {
                HStack(alignment: .firstTextBaseline, spacing: style.spacing.s) {
                    Text(T("ns.bmi.title"))
                        .font(.headline)
                        .foregroundColor(style.primaryText.color)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: style.spacing.s)
                    Text(bmi.formatted(.number.precision(.fractionLength(1))))
                        .font(.title2.weight(.bold))
                        .monospacedDigit()
                        .foregroundColor(style.primaryText.color)
                }
                Text(T(names[band]))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(style.secondaryText.color)
                scale(band: band)
                HStack {
                    ForEach(Array([Z2ProgressBoard.bmiLow] + Z2ProgressBoard.bmiLimits + [Z2ProgressBoard.bmiHigh]).enumerated()
                                .map { $0 }, id: \.offset) { index, value in
                        if index > 0 { Spacer(minLength: 0) }
                        Text(value.formatted(.number.precision(.fractionLength(0...1))))
                            .font(.caption2)
                            .monospacedDigit()
                            .foregroundColor(style.secondaryText.color)
                    }
                }
                .accessibilityHidden(true)
                Text(T("ns.bmi.note"))
                    .font(.footnote)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .accessibilityElement(children: .combine)
            if let onExplain {
                Button(action: onExplain) {
                    Text(T("z2.bmi.link"))
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                }
                .buttonStyle(.plain)
                .foregroundColor(style.primaryText.color)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    /// Vier Abschnitte in der Breite ihrer BMI-Spanne; der eigene Abschnitt kräftig, ein Strich markiert den Wert.
    private func scale(band: Int) -> some View {
        let edges: [Double] = [Z2ProgressBoard.bmiLow] + Z2ProgressBoard.bmiLimits + [Z2ProgressBoard.bmiHigh]
        let span: Double = Z2ProgressBoard.bmiHigh - Z2ProgressBoard.bmiLow
        return GeometryReader { geo in
            ZStack(alignment: .leading) {
                HStack(spacing: 2) {
                    ForEach(0..<4, id: \.self) { index in
                        Rectangle()
                            .fill(index == band ? style.kcalAccent.color : style.cardBorder.color)
                            .frame(width: max(geo.size.width * (edges[index + 1] - edges[index]) / span - 2, 0))
                    }
                }
                Rectangle()
                    .fill(style.balanceGood.color)
                    .frame(width: 4, height: track + style.spacing.s)
                    .offset(x: geo.size.width * Z2ProgressBoard.bmiPosition(bmi) - 2)
            }
        }
        .frame(height: track + style.spacing.s)
        .accessibilityHidden(true)
    }
}

/// Tageskalorien Soll gegen Ist: je Tag eine Leiste, der Strich zeigt das Soll.
struct Z2KcalWeekCard: View {
    let week: [NewProgressSummary.DayBar]
    let isBudget: Bool
    /// GP-0349: Wertung je Tag aus `Z2ProgressBoard.targetWeek` (laufender Tag erst, wenn er vorbei ist; unvollständige
    /// Tage und Schutztage nie). `nil` = wie bisher.
    var counted: Z2ProgressBoard.TargetWeek? = nil
    @ScaledMetric(relativeTo: .body) private var track: CGFloat = 10
    @ScaledMetric(relativeTo: .caption) private var nameColumn: CGFloat = 44
    @ScaledMetric(relativeTo: .caption) private var valueColumn: CGFloat = 72
    private var style: SurfaceStyle { SurfaceStyle.current }

    /// Zeilen mit der Wertung aus `counted` (sonst je Tag mit Eintrag, wie bisher).
    private var rows: [Z2ProgressBoard.DayRow] {
        var rows: [Z2ProgressBoard.DayRow] = Z2ProgressBoard.dayRows(week, isBudget: isBudget)
        if let counted {
            for index in rows.indices where counted.days.indices.contains(index) {
                rows[index].state = counted.days[index].state
            }
        }
        return rows
    }

    /// Schnitt und Zähler „x von y Tagen im Tagesziel“: mit `counted` nur gewertete Tage.
    private var line: (average: Double, inside: Int, rated: Int)? {
        if let counted {
            guard let average = counted.average else { return nil }
            return (average, counted.inTarget, counted.ratedCount)
        }
        let plain: [Z2ProgressBoard.DayRow] = Z2ProgressBoard.dayRows(week, isBudget: isBudget)
        guard let average = Z2ProgressBoard.averageEaten(week) else { return nil }
        return (average, Z2ProgressBoard.daysInTarget(plain), plain.filter(\.hasEntries).count)
    }

    var body: some View {
        let rows: [Z2ProgressBoard.DayRow] = self.rows
        let line: (average: Double, inside: Int, rated: Int)? = self.line
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("gp295.kcal.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            if let line {
                Text(Z2Units.sentence("gp295.kcal.average", Z2Balance.energy(line.average), line.inside, line.rated))
                    .font(.subheadline)
                    .foregroundColor(style.secondaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
            }
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                dayRow(row)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private func color(_ state: Z2Balance.State?) -> Color {
        switch state {
        case .inTarget: return style.balanceGood.color
        case .over: return style.destructiveText.color
        case .under: return style.kcalAccent.color
        // GP-0349: nicht gewertet (laufender Tag, unvollständig, Schutztag): neutral wie auf der Sollbereich-Karte.
        case .none: return style.secondaryText.color
        }
    }

    private func dayRow(_ row: Z2ProgressBoard.DayRow) -> some View {
        let name: String = row.isToday ? T("today.today") : NewTodayWeek.weekdayLabel(row.date)
        // GP-0313: Zeichen neben der Zahl, damit „im Ziel“ und „darüber“ nicht nur an der Farbe hängen.
        let value: String = row.hasEntries ? Z2Balance.energy(row.eaten) + " " + Z2Signs.sign(row.state) : "–"
        return HStack(spacing: style.spacing.s) {
            // GP-0360: feste Spalte statt Breite 0 (Name und Zahl waren sonst unsichtbar).
            Text(name)
                .font(.caption.weight(row.isToday ? .bold : .regular))
                .foregroundColor(style.secondaryText.color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(width: nameColumn, alignment: .leading)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(style.cardBorder.color)
                    Capsule().fill(color(row.state)).frame(width: geo.size.width * row.share)
                    Rectangle()
                        .fill(style.primaryText.color)
                        .frame(width: 2, height: track + style.spacing.xs)
                        .offset(x: geo.size.width / 1.5 - 1)
                }
            }
            .frame(height: track)
            .frame(maxWidth: .infinity)
            .layoutPriority(2)
            Text(value)
                .font(.caption)
                .monospacedDigit()
                .foregroundColor(style.primaryText.color)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .fixedSize()
                .frame(minWidth: valueColumn, alignment: .trailing)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(row.hasEntries
            ? Z2Units.sentence("gp295.kcal.a11y", name, Z2Balance.energy(row.eaten), Z2Balance.energy(row.target))
            : T("gp295.kcal.a11y.none", name))
    }
}

/// Energiebilanz: Ø zugeführt gegen geschätzten Verbrauch, Abstand je Tag.
struct Z2EnergyBalanceCard: View {
    let balance: Z2ProgressBoard.Balance
    @ScaledMetric(relativeTo: .body) private var track: CGFloat = 12
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let top: Double = max(balance.intake, balance.expenditure, 1)
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("gp295.balance.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            bar(T("gp295.balance.intake"), value: balance.intake, share: balance.intake / top, color: style.kcalAccent.color)
            bar(T("gp295.balance.spent"), value: balance.expenditure, share: balance.expenditure / top,
                color: style.fatAccent.color)
            Text(Z2ProgressBoard.balanceText(balance))
                .font(.subheadline.weight(.semibold))
                .foregroundColor(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("gp295.balance.note"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }

    private func bar(_ title: String, value: Double, share: Double, color: Color) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Z2TwoPart(minGap: style.spacing.s) {
                Text(title).font(.subheadline).foregroundColor(style.secondaryText.color)
            } trailing: {
                Text(Z2Units.sentence("gp295.kcalPerDay", Z2Balance.energy(value)))
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                    .foregroundColor(style.primaryText.color)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(style.cardBorder.color)
                    Capsule().fill(color).frame(width: geo.size.width * min(max(share, 0), 1))
                }
            }
            .frame(height: track)
            .accessibilityHidden(true)
        }
    }
}

/// GP-0297/GP-0324: „Änderungen im Energieverbrauch“ als Leisten um eine Mittellinie (gehört zum Aussehen „Tiefgrün und
/// Salbei“). Mehr Verbrauch nach rechts, weniger nach links; die Zahl steht mit Vorzeichen daneben (nicht nur Farbe).
struct Z2EnergyChangesCard: View {
    let changes: [(days: Int, kcal: Double)]
    @ScaledMetric(relativeTo: .body) private var track: CGFloat = 10
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        let top: Double = max(changes.map { abs($0.kcal) }.max() ?? 1, 1)
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("ns.energy.title"))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            ForEach(Array(changes.enumerated()), id: \.offset) { _, item in
                HStack(spacing: style.spacing.s) {
                    Text(T("ns.changes.days", item.days))
                        .font(.caption)
                        .foregroundColor(style.secondaryText.color)
                        .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
                        .layoutPriority(1)
                    GeometryReader { geo in
                        let half: CGFloat = geo.size.width / 2
                        let length: CGFloat = half * CGFloat(min(abs(item.kcal) / top, 1))
                        ZStack(alignment: .leading) {
                            Capsule().fill(style.cardBorder.color)
                            Capsule()
                                .fill(item.kcal >= 0 ? style.balanceGood.color : style.kcalAccent.color)
                                .frame(width: max(length, 2))
                                .offset(x: item.kcal >= 0 ? half : half - length)
                            Rectangle()
                                .fill(style.primaryText.color)
                                .frame(width: 2, height: track + style.spacing.xs)
                                .offset(x: half - 1)
                        }
                    }
                    .frame(height: track)
                    .frame(maxWidth: .infinity)
                    .layoutPriority(2)
                    Text(NewProgressSummary.energyText(item.kcal))
                        .font(.caption)
                        .monospacedDigit()
                        .foregroundColor(style.primaryText.color)
                        .frame(minWidth: 0, maxWidth: .infinity, alignment: .trailing)
                        .layoutPriority(1)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(NewProgressSummary.energyA11yLine(period: T("ns.changes.days", item.days), kcal: item.kcal))
            }
            Text(T("ns.energy.note"))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }
}

/// GP-0324 (Vorschau „Fortschritt: Gewichtsstrecke“, Satz B): große aktuelle Zahl, Veränderung seit dem Start, was bis zum
/// Ziel fehlt, darunter die Strecke Start → jetzt → Ziel. Gleiche Daten wie `Z2WeightJourneyCard`.
struct Z2WeightStripCard: View {
    let journey: Z2ProgressBoard.Journey
    @ScaledMetric(relativeTo: .body) private var track: CGFloat = 8
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("gp324.strip.title"))
                .font(.subheadline.weight(.semibold))
                .foregroundColor(style.secondaryText.color)
                .accessibilityAddTraits(.isHeader)
            Text(Units.massText(journey.currentKg))
                .font(.system(.largeTitle, design: style.numberDesign).weight(.bold))
                .monospacedDigit()
                .foregroundColor(style.primaryText.color)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Text(T("gp324.strip.change", Units.massText(journey.changeKg, signed: true)))
                .font(.subheadline.weight(.semibold))
                .foregroundColor(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            Text(T("gp324.strip.left", Units.massText(abs(journey.leftKg))))
                .font(.footnote)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(style.cardBorder.color)
                    Capsule().fill(style.balanceGood.color).frame(width: max(track, geo.size.width * journey.progress))
                }
            }
            .frame(height: track)
            .accessibilityHidden(true)
            HStack {
                Text(T("gp324.strip.start", Units.massText(journey.startKg)))
                Spacer(minLength: style.spacing.s)
                Text(T("gp324.strip.goal", Units.massText(journey.goalKg)))
            }
            .font(.caption)
            .foregroundColor(style.secondaryText.color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }
}

