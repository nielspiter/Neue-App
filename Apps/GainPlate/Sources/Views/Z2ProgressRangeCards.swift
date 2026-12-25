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
            // GP-0373: der Wochenschnitt als Teller: wie weit er gefüllt ist und wo der Sollbereich liegt.
            Z2XxlStack(alignment: .center, spacing: style.spacing.m) {
                if let plate = averagePlate {
                    Z2PlateRing(plate: plate, side: 92, ringWidth: 16, isFulfilled: averageInside)
                        .padding(Z2PlateRing.outset(side: 92))
                        .accessibilityHidden(true)
                }
                facts
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }

    private static let averageID = UUID()

    private var averagePlate: Z2PlateDay? {
        guard let average = weekAverage else { return nil }
        let portion = Z2PlateDay.Portion(id: Self.averageID, name: "", kcal: average, protein: 0)
        return Z2PlateDay.make(portions: [portion], shownEaten: average, goal: range.high, low: range.low, high: range.high)
    }

    private var averageInside: Bool {
        weekAverage.map { Z2TargetRange.position(eaten: $0, in: range) == .inside } ?? false
    }

    private var facts: some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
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
    /// GP-0371 (D7): Zeilen ohne Lücke, damit der Sollbereich als EIN senkrechtes Band durchläuft.
    @ScaledMetric(relativeTo: .caption) private var rowHeight: CGFloat = 24
    @ScaledMetric(relativeTo: .caption) private var nameColumn: CGFloat = 44
    @ScaledMetric(relativeTo: .caption) private var valueColumn: CGFloat = 72
    private var style: SurfaceStyle { SurfaceStyle.current }
    private var scaleMax: Double { max(range.high * 1.25, week.map(\.shownEaten).max() ?? 0, 1) }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("gp295.kcal.title")).font(.headline).foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            VStack(spacing: 0) {
                ForEach(Array(week.enumerated()), id: \.offset) { index, day in
                    row(day, position: position(index, day))
                }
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
                    Capsule().fill(style.cardBorder.color).frame(height: track / 2)
                    // GP-0326: Kanten in voller Farbe, damit das Band auch gegen die Karte erkennbar ist; nur links und
                    // rechts, so laufen die sieben Zeilen als ein Band durch (GP-0371).
                    Rectangle()
                        .fill(style.balanceGood.color.opacity(0.14))
                        .overlay(alignment: .leading) { Rectangle().fill(style.balanceGood.color).frame(width: 1.5) }
                        .overlay(alignment: .trailing) { Rectangle().fill(style.balanceGood.color).frame(width: 1.5) }
                        .frame(width: max(x(range.high) - x(range.low), 3), height: rowHeight)
                        .offset(x: x(range.low))
                    if day.hasEntries {
                        Capsule().fill(color(position)).frame(width: max(x(day.shownEaten), 2), height: track / 2)
                    }
                }
            }
            .frame(height: rowHeight)
            .frame(maxWidth: .infinity)
            .layoutPriority(2)
            // GP-0371 (D7): ohne Strich hinter der Zahl; die Lage zeigt das Band daneben, VoiceOver sagt sie als Wort.
            Text(day.hasEntries ? Z2Balance.energy(day.shownEaten) : "–")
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
        // GP-0371 (D7): kein Warnrot; beide Lagen im selben ruhigen Blau.
        case .above, .below: return style.kcalAccent.color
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

/// Felder des Monatsbilds: leere Felder vorn und die Tage in EINER Liste mit eindeutigen Kennungen.
/// GP-0371 (D7): Vorher waren es zwei Listen, deren Kennungen beide bei 0 begannen. SwiftUI zeichnet jede Kennung nur einmal:
/// so viele leere Felder vor dem 1. standen, so viele Tage fehlten am Monatsanfang (Dezember 2026: einer, der 1.; ein Monat
/// ab Sonntag: sechs). Mit der Zeitzone hatte es nichts zu tun.
enum Z2MonthCells {
    struct Cell: Identifiable, Equatable {
        /// Leere Felder −1, −2, …; Tage 1…31.
        let id: Int
        let day: Z2ProgressBoard.MonthDay?
    }

    static func make(days: [Z2ProgressBoard.MonthDay], calendar: Calendar) -> [Cell] {
        guard let first = days.first else { return [] }
        let leading: Int = (calendar.component(.weekday, from: first.date) - calendar.firstWeekday + 7) % 7
        return (0..<leading).map { Cell(id: -1 - $0, day: nil) }
            + days.enumerated().map { Cell(id: $0.offset + 1, day: $0.element) }
    }

    /// Kurze Wochentage ab dem ersten Tag der Woche.
    static func weekdays(calendar: Calendar) -> [String] {
        let symbols: [String] = calendar.shortWeekdaySymbols
        guard symbols.count == 7 else { return symbols }
        let start: Int = calendar.firstWeekday - 1
        return (0..<7).map { symbols[(start + $0) % 7] }
    }
}

/// Kalorien im Monat: ein Feld je Tag, Farbe nach acht Stufen und dazu ein Zeichen (Farbe allein reicht nicht).
struct Z2MonthLevelsCard: View {
    let days: [Z2ProgressBoard.MonthDay]
    let month: Date
    private var style: SurfaceStyle { SurfaceStyle.current }
    private var cal: Calendar { Z2CalendarZoom.calendar() }

    var body: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: style.spacing.xs), count: 7)
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("gp300.progress.month", month.formatted(.dateTime.month(.wide))))
                .font(.headline)
                .foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
                // GP-0316: Gesamtansage für VoiceOver, bevor man die einzelnen Tage durchgeht.
                .accessibilityValue(monthSummary)
            HStack(spacing: style.spacing.xs) {
                ForEach(Array(Z2MonthCells.weekdays(calendar: cal).enumerated()), id: \.offset) { _, name in
                    Text(name)
                        .font(.caption)
                        .foregroundColor(style.secondaryText.color)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity)
                }
            }
            .accessibilityHidden(true)
            LazyVGrid(columns: columns, spacing: style.spacing.xs) {
                ForEach(Z2MonthCells.make(days: days, calendar: cal)) { item in
                    if let day = item.day {
                        cell(day)
                    } else {
                        Color.clear.aspectRatio(1, contentMode: .fit).accessibilityHidden(true)
                    }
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
            // GP-0373: jeder Tag ein kleiner Teller in seiner Farbe.
            Circle().fill(fill)
            Circle().strokeBorder(style.cardBorder.color, lineWidth: 1)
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
        // GP-0371 (D7): eine kurze Zeile statt Farbskala und Absatz.
        Text(T("gp300.progress.legend"))
            .font(.footnote)
            .foregroundColor(style.secondaryText.color)
            .fixedSize(horizontal: false, vertical: true)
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

