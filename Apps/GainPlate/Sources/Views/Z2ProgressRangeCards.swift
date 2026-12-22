import SwiftUI

/// GP-0300 (Rückmeldung Niels 9.12., Teile 3 und 4): Fortschritt mit Sollbereich (nur mit Schalter `Z2TargetRange.isOn`).
/// Ziel und Sollbereich oben, Tageskalorien mit Sollband, Kalorien im Monat in acht Stufen mit Zeichen, am Ende alle Zahlen.
/// Farben und Maße aus `SurfaceStyle` (Test D276).

/// Oben: Ziel, Sollbereich, Wochenschnitt mit Lage und Annäherung.
struct Z2GoalRangeSummaryCard: View {
    let range: Z2TargetRange.Range
    let weekAverage: Double?
    let daysInRange: Int
    let loggedDays: Int
    let approaching: Bool?
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("gp300.progress.goal")).font(.headline).foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            Text(goalTitle).font(.subheadline.weight(.semibold)).foregroundColor(style.secondaryText.color)
            Text(Z2Units.sentence("gp300.range.band", Z2Balance.energy(range.low), Z2Balance.energy(range.high)))
                .font(.system(.title3, design: style.numberDesign).weight(.bold))
                .monospacedDigit()
                .foregroundColor(style.primaryText.color)
            if let average = weekAverage {
                Label(Z2Units.relabel(statusLine(average)), systemImage: symbol(average))
                    .font(.subheadline)
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                // GP-0370 (D5): „0 von 6 Tagen“ entmutigt nur; die Zeile steht ab dem ersten Tag im Bereich.
                if daysInRange > 0 {
                    Text(T("gp300.progress.daysIn", daysInRange, loggedDays))
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                }
                // GP-0347 (Text-Runde, Bündel A, Schutzfall): nur die gute Nachricht. „Nicht näher als in der Woche davor“
                // meldete einen Rückschritt und entfällt; ohne Annäherung steht hier nichts.
                if approaching == true {
                    Text(T("gp300.progress.closer"))
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }

    private var goalTitle: String {
        switch range.goal {
        case .lose: return T("gp300.goal.lose")
        case .hold: return T("gp300.goal.hold")
        case .gain: return T("gp300.goal.gain")
        }
    }

    private func statusLine(_ average: Double) -> String {
        switch Z2TargetRange.position(eaten: average, in: range) {
        // GP-0348: Zahl schon in der gewählten Einheit, darum `Z2Units.sentence` statt `T()`.
        case .below: return Z2Units.sentence("gp300.progress.below", Z2Balance.energy(average))
        case .inside: return Z2Units.sentence("gp300.progress.inside", Z2Balance.energy(average))
        case .above: return Z2Units.sentence("gp300.progress.above", Z2Balance.energy(average))
        }
    }

    private func symbol(_ average: Double) -> String {
        switch Z2TargetRange.position(eaten: average, in: range) {
        case .below: return "arrow.down.right"
        case .inside: return "checkmark"
        case .above: return "arrow.up.right"
        }
    }
}

/// Tageskalorien mit Sollband: je Tag eine Leiste, das Band zeigt den Sollbereich.
struct Z2KcalBandWeekCard: View {
    let week: [NewProgressSummary.DayBar]
    let range: Z2TargetRange.Range
    /// GP-0343 (H5): Wertung je Tag aus `Z2ProgressBoard.ratedWeek` (laufender Tag neutral, unvollständige Tage ohne
    /// Wertung, alte Tage mit dem damaligen Bereich). `nil` = wie bisher.
    var rated: Z2ProgressBoard.RatedWeek? = nil
    @ScaledMetric(relativeTo: .body) private var track: CGFloat = 10
    @ScaledMetric(relativeTo: .caption) private var nameColumn: CGFloat = 44
    @ScaledMetric(relativeTo: .caption) private var valueColumn: CGFloat = 72
    private var style: SurfaceStyle { SurfaceStyle.current }
    private var scaleMax: Double { max(range.high * 1.25, week.map(\.shownEaten).max() ?? 0, 1) }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("gp295.kcal.title")).font(.headline).foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            ForEach(Array(week.enumerated()), id: \.offset) { index, day in
                row(day, position: position(index, day))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private func position(_ index: Int, _ day: NewProgressSummary.DayBar) -> Z2TargetRange.Position? {
        if let rated, rated.days.indices.contains(index) { return rated.days[index].position }
        return day.hasEntries ? Z2TargetRange.position(eaten: day.shownEaten, in: range) : nil
    }

    private func row(_ day: NewProgressSummary.DayBar, position: Z2TargetRange.Position?) -> some View {
        let name: String = day.isToday ? T("today.today") : NewTodayWeek.weekdayLabel(day.date)
        return HStack(spacing: style.spacing.s) {
            // GP-0360 (Design-Prüfung 16.12.): feste Spalte statt Breite 0 – sonst brach der Name Buchstabe für Buchstabe
            // um, die Zeilen wurden hoch und Tag und Zahl waren unsichtbar.
            Text(name)
                .font(.caption.weight(day.isToday ? .bold : .regular))
                .foregroundColor(style.secondaryText.color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(width: nameColumn, alignment: .leading)
            GeometryReader { geo in
                let w: CGFloat = geo.size.width
                let x: (Double) -> CGFloat = { CGFloat(min(max($0 / scaleMax, 0), 1)) * w }
                ZStack(alignment: .leading) {
                    Capsule().fill(style.cardBorder.color)
                    Rectangle()
                        .fill(style.balanceGood.color.opacity(0.35))
                        .frame(width: max(x(range.high) - x(range.low), 2), height: track + style.spacing.xs)
                        // GP-0326: Kante in voller Farbe, damit das Band auch gegen die Karte erkennbar ist (Fläche allein 1,98:1).
                        .overlay(Rectangle().strokeBorder(style.balanceGood.color, lineWidth: 1.5))
                        .offset(x: x(range.low))
                    if day.hasEntries {
                        Capsule().fill(color(position)).frame(width: max(x(day.shownEaten), 2), height: track / 2)
                    }
                }
            }
            .frame(height: track + style.spacing.xs)
            .frame(maxWidth: .infinity)
            .layoutPriority(2)
            // GP-0313: Zeichen neben der Zahl (−/✓/+), nicht nur Farbe.
            Text(day.hasEntries ? (Z2Balance.energy(day.shownEaten) + " " + Z2Signs.sign(position))
                                    .trimmingCharacters(in: .whitespaces) : "–")
                .font(.caption)
                .monospacedDigit()
                .foregroundColor(style.primaryText.color)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .fixedSize()
                .frame(minWidth: valueColumn, alignment: .trailing)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(day.hasEntries
            ? Z2Units.sentence("gp300.progress.day.a11y", name, Z2Balance.energy(day.shownEaten), positionWord(position))
            : T("gp295.kcal.a11y.none", name))
    }

    private func color(_ position: Z2TargetRange.Position?) -> Color {
        switch position {
        case .inside: return style.balanceGood.color
        case .above: return style.destructiveText.color
        case .below: return style.kcalAccent.color
        // GP-0343 (H5): nicht gewertet (laufender Tag, unvollständig): neutral, wie „unterwegs“ auf „Heute“.
        case .none: return style.secondaryText.color
        }
    }

    private func positionWord(_ position: Z2TargetRange.Position?) -> String {
        switch position {
        case .below: return T("gp300.word.below")
        case .inside: return T("gp300.word.inside")
        case .above: return T("gp300.word.above")
        case .none: return T("gp343.word.notRated")
        }
    }
}

/// Kalorien im Monat: ein Feld je Tag, Farbe nach acht Stufen und dazu ein Zeichen (Farbe allein reicht nicht).
struct Z2MonthLevelsCard: View {
    let days: [Z2ProgressBoard.MonthDay]
    let month: Date
    private var style: SurfaceStyle { SurfaceStyle.current }
    private var cal: Calendar { Z2CalendarZoom.calendar() }

    var body: some View {
        let leading: Int = days.first.map { (cal.component(.weekday, from: $0.date) - cal.firstWeekday + 7) % 7 } ?? 0
        let columns = Array(repeating: GridItem(.flexible(), spacing: 2), count: 7)
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("gp300.progress.month", month.formatted(.dateTime.month(.wide))))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
                // GP-0316: Gesamtansage für VoiceOver, bevor man die einzelnen Tage durchgeht.
                .accessibilityValue(monthSummary)
            LazyVGrid(columns: columns, spacing: 2) {
                ForEach(0..<leading, id: \.self) { _ in Color.clear.aspectRatio(1, contentMode: .fit) }
                ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                    cell(day)
                }
            }
            legend
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }

    private var monthSummary: String {
        let count = Z2ProgressBoard.monthSummary(days)
        return T("gp300.progress.daysIn", count.inside, count.rated)
    }

    private func cell(_ day: Z2ProgressBoard.MonthDay) -> some View {
        let fill: Color = day.level.map { style.levelColors[$0.rawValue].color } ?? style.background.color
        return ZStack {
            Rectangle().fill(fill)
            VStack(spacing: 0) {
                Text("\(cal.component(.day, from: day.date))")
                    .font(.system(.caption2, design: style.numberDesign))
                    .monospacedDigit()
                Text(sign(day.position))
                    .font(.caption2.weight(.bold))
            }
            .foregroundColor(textColor(day.level))
            .lineLimit(1)
            .minimumScaleFactor(0.5)
        }
        .aspectRatio(1, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(day.date.formatted(.dateTime.day().month(.wide)))
        .accessibilityValue(day.eaten.map { Z2Units.sentence("gp300.progress.cell.a11y", Z2Balance.energy($0), word(day.position)) }
                            ?? T("gp300.progress.cell.none"))
    }

    /// Die Stufen-Farben sind so gewählt, dass `primaryText` hell und dunkel mindestens 4,5:1 erreicht (Test GP-0318).
    private func textColor(_ level: Z2TargetRange.Level?) -> Color { style.primaryText.color }

    private func sign(_ position: Z2TargetRange.Position?) -> String {
        switch position {
        case .below: return "−"
        case .inside: return "✓"
        case .above: return "+"
        case .none: return " "
        }
    }

    private func word(_ position: Z2TargetRange.Position?) -> String {
        switch position {
        case .below: return T("gp300.word.below")
        case .inside: return T("gp300.word.inside")
        case .above: return T("gp300.word.above")
        case .none: return ""
        }
    }

    private var legend: some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            HStack(spacing: 2) {
                ForEach(Z2TargetRange.Level.allCases, id: \.self) { level in
                    Rectangle().fill(style.levelColors[level.rawValue].color).frame(height: 8)
                }
            }
            .accessibilityHidden(true)
            Text(T("gp300.progress.legend"))
                .font(.caption)
                .foregroundColor(style.secondaryText.color)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Am Ende: alle Zahlen als Tabelle (Name links, Wert rechts).
struct Z2AllNumbersCard: View {
    let rows: [(title: String, value: String)]
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("gp300.progress.numbers")).font(.headline).foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            ForEach(Array(rows.enumerated()), id: \.offset) { index, row in
                if index > 0 { Divider() }
                Z2TwoPart(minGap: style.spacing.s) {
                    Text(row.title).foregroundColor(style.secondaryText.color)
                } trailing: {
                    Text(row.value).monospacedDigit().foregroundColor(style.primaryText.color)
                }
                .font(.subheadline)
                .accessibilityElement(children: .combine)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
    }
}

/// GP-0313: Zeichen für die Lage (−/✓/+), überall gleich, damit nie nur Farbe die Bedeutung trägt.
enum Z2Signs {
    static func sign(_ position: Z2TargetRange.Position?) -> String {
        switch position {
        case .below: return "\u{2212}"
        case .inside: return "\u{2713}"
        case .above: return "+"
        case .none: return ""
        }
    }

    static func sign(_ state: Z2Balance.State?) -> String {
        switch state {
        case .under: return "\u{2212}"
        case .inTarget: return "\u{2713}"
        case .over: return "+"
        case .none: return ""
        }
    }
}

