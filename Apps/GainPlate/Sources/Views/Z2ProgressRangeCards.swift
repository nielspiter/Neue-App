import SwiftUI

/// GP-0300 (Rückmeldung Niels 9.12., Teile 3 und 4): Fortschritt mit Sollbereich (nur mit Schalter `Z2TargetRange.isOn`).
/// Ziel und Sollbereich oben, Tageskalorien mit Sollband, Kalorien im Monat in acht Stufen mit Zeichen, am Ende alle Zahlen.
/// Farben und Maße aus `SurfaceStyle` (Test D276).

/// Oben: Ziel und Zielbereich in einer Zeile, dazu nur die gute Nachricht. Den Wochenschnitt zeigt die Woche darunter.
struct Z2GoalRangeSummaryCard: View {
    let range: Z2TargetRange.Range
    let approaching: Bool?
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Text(goalTitle + " · "
                 + Z2Units.sentence("gp300.range.band", Z2Balance.energy(range.low), Z2Balance.energy(range.high)))
            // GP-0347 (Text-Runde, Bündel A, Schutzfall): nur die gute Nachricht. „Nicht näher als in der Woche davor“
            // meldete einen Rückschritt und entfällt; ohne Annäherung steht hier nichts.
            if approaching == true { Text(T("gp300.progress.closer")) }
        }
        .font(.body)
        .foregroundColor(style.secondaryText.color)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var goalTitle: String {
        switch range.goal {
        case .lose: return T("gp300.goal.lose")
        case .hold: return T("gp300.goal.hold")
        case .gain: return T("gp300.goal.gain")
        }
    }
}

/// Die Woche: je Tag eine Säule vor dem grünen Band (Zielbereich), oben der Schnitt mit seiner Lage in Worten.
struct Z2KcalBandWeekCard: View {
    let week: [NewProgressSummary.DayBar]
    let range: Z2TargetRange.Range
    /// GP-0343 (H5): Wertung je Tag aus `Z2ProgressBoard.ratedWeek` (laufender Tag neutral, unvollständige Tage ohne
    /// Wertung, alte Tage mit dem damaligen Bereich). `nil` = wie bisher.
    var rated: Z2ProgressBoard.RatedWeek? = nil
    @Environment(\.dynamicTypeSize) private var typeSize
    private var style: SurfaceStyle { SurfaceStyle.current }
    private var scaleMax: Double { Self.top(range: range, eaten: week.map(\.shownEaten)) }
    static let barsHeight: CGFloat = 210

    /// Oberes Ende der Säulen: etwas über dem Zielbereich, nie unter der höchsten Säule.
    static func top(range: Z2TargetRange.Range, eaten: [Double]) -> Double {
        max(range.high * 1.06, eaten.max() ?? 0, 1)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.m) {
            Z2TwoPart(alignment: .firstTextBaseline, minGap: style.spacing.s) {
                Text(T("gp375.week.kcal"))
                    .font(.title3.weight(.semibold))
                    .foregroundColor(style.primaryText.color)
                    .accessibilityAddTraits(.isHeader)
            } trailing: {
                if let average = rated?.average {
                    Text(statusLine(average))
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(isInside(average) ? style.balanceGood.color : style.primaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            if typeSize.isAccessibilitySize {
                VStack(spacing: style.spacing.m) {
                    ForEach(Array(week.enumerated()), id: \.offset) { index, day in wideRow(day, position: position(index, day)) }
                }
            } else {
                HStack(alignment: .bottom, spacing: 0) {
                    ForEach(Array(week.enumerated()), id: \.offset) { index, day in column(day, position: position(index, day)) }
                }
                .background(alignment: .top) { band }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func isInside(_ average: Double) -> Bool { Z2TargetRange.position(eaten: average, in: range) == .inside }

    private func statusLine(_ average: Double) -> String {
        switch Z2TargetRange.position(eaten: average, in: range) {
        // GP-0348: Zahl schon in der gewählten Einheit, darum `Z2Units.sentence` statt `T()`.
        case .below: return Z2Units.sentence("gp300.progress.below", Z2Balance.energy(average))
        case .inside: return Z2Units.sentence("gp300.progress.inside", Z2Balance.energy(average))
        case .above: return Z2Units.sentence("gp300.progress.above", Z2Balance.energy(average))
        }
    }

    private func position(_ index: Int, _ day: NewProgressSummary.DayBar) -> Z2TargetRange.Position? {
        if let rated, rated.days.indices.contains(index) { return rated.days[index].position }
        return day.hasEntries ? Z2TargetRange.position(eaten: day.shownEaten, in: range) : nil
    }

    private func height(_ value: Double) -> CGFloat { Self.barsHeight * CGFloat(min(max(value / scaleMax, 0), 1)) }

    /// Der Zielbereich als EIN Band hinter allen Säulen, oben und unten mit einer Kante in voller Farbe.
    private var band: some View {
        Rectangle()
            .fill(Z2PlateTone.range.color.opacity(0.45))
            .frame(height: max(height(range.high) - height(range.low), 4))
            .overlay(alignment: .top) { Rectangle().fill(style.balanceGood.color).frame(height: 1.5) }
            .overlay(alignment: .bottom) { Rectangle().fill(style.balanceGood.color).frame(height: 1.5) }
            .padding(.top, Self.barsHeight - height(range.high))
            .accessibilityHidden(true)
    }

    private func name(_ day: NewProgressSummary.DayBar) -> String {
        day.isToday ? T("today.today") : NewTodayWeek.weekdayLabel(day.date)
    }

    private func column(_ day: NewProgressSummary.DayBar, position: Z2TargetRange.Position?) -> some View {
        VStack(spacing: 0) {
            RoundedRectangle(cornerRadius: GPRadius.tag, style: .continuous)
                .fill(style.kcalAccent.color.opacity(day.isToday ? 0.45 : 1))
                .frame(height: day.hasEntries ? max(height(day.shownEaten), 4) : 0)
                .padding(.horizontal, style.spacing.s)
                .frame(height: Self.barsHeight, alignment: .bottom)
            Text(name(day))
                .font(.footnote.weight(day.isToday ? .semibold : .regular))
                .foregroundColor(day.isToday ? style.primaryText.color : style.secondaryText.color)
                .padding(.top, style.spacing.s)
            Text(day.hasEntries ? Z2Balance.energy(day.shownEaten) : "–")
                .font(.caption)
                .foregroundColor(style.secondaryText.color)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(day, position: position))
    }

    /// Bedienungshilfen-Schriftgrößen: je Tag eine Zeile mit waagerechter Säule.
    private func wideRow(_ day: NewProgressSummary.DayBar, position: Z2TargetRange.Position?) -> some View {
        VStack(alignment: .leading, spacing: style.spacing.xs) {
            Z2TwoPart(minGap: style.spacing.s) {
                Text(name(day)).foregroundColor(style.secondaryText.color)
            } trailing: {
                Text(day.hasEntries ? Z2Balance.energy(day.shownEaten) : "–").foregroundColor(style.primaryText.color)
            }
            .font(.body)
            GeometryReader { geo in
                let width: CGFloat = geo.size.width
                let low: CGFloat = width * CGFloat(range.low / scaleMax)
                let high: CGFloat = width * CGFloat(min(range.high / scaleMax, 1))
                ZStack(alignment: .leading) {
                    Capsule().fill(Z2PlateTone.track.color).frame(height: 10)
                    Rectangle().fill(Z2PlateTone.range.color.opacity(0.45))
                        .frame(width: max(high - low, 3), height: 24).offset(x: low)
                    if day.hasEntries {
                        Capsule().fill(style.kcalAccent.color.opacity(day.isToday ? 0.45 : 1))
                            .frame(width: max(width * CGFloat(min(day.shownEaten / scaleMax, 1)), 4), height: 10)
                    }
                }
                .frame(height: 24)
            }
            .frame(height: 24)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(day, position: position))
    }

    private func spoken(_ day: NewProgressSummary.DayBar, position: Z2TargetRange.Position?) -> String {
        day.hasEntries
            ? Z2Units.sentence("gp300.progress.day.a11y", name(day), Z2Balance.energy(day.shownEaten), positionWord(position))
            : T("gp295.kcal.a11y.none", name(day))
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

    /// Der ganze Monat: nach heute kommen die Tage ohne Wert dazu.
    static func whole(_ days: [Z2ProgressBoard.MonthDay], month: Date, calendar: Calendar) -> [Z2ProgressBoard.MonthDay] {
        guard let interval = calendar.dateInterval(of: .month, for: month) else { return days }
        var out: [Z2ProgressBoard.MonthDay] = days
        var next: Date = days.last.flatMap { calendar.date(byAdding: .day, value: 1, to: $0.date) } ?? interval.start
        while next < interval.end {
            out.append(Z2ProgressBoard.MonthDay(date: next, eaten: nil, level: nil, position: nil))
            guard let after = calendar.date(byAdding: .day, value: 1, to: next) else { break }
            next = after
        }
        return out
    }

    /// Kurze Wochentage ab dem ersten Tag der Woche.
    static func weekdays(calendar: Calendar) -> [String] {
        let symbols: [String] = calendar.shortWeekdaySymbols
        guard symbols.count == 7 else { return symbols }
        let start: Int = calendar.firstWeekday - 1
        return (0..<7).map { symbols[(start + $0) % 7] }
    }
}

/// Kalorien im Monat: je Tag ein Ring mit seiner Zahl in denselben Farben und mit denselben Zeichen wie die kleinen Teller
/// (Haken, Pfeil hoch, Pfeil runter). Kommende Tage nur als Zahl.
struct Z2MonthLevelsCard: View {
    let days: [Z2ProgressBoard.MonthDay]
    let month: Date
    private var style: SurfaceStyle { SurfaceStyle.current }
    private var cal: Calendar { Z2CalendarZoom.calendar() }

    var body: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: style.spacing.xs), count: 7)
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("gp300.progress.month", month.formatted(.dateTime.month(.wide))))
                .font(.title3.weight(.semibold))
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
                ForEach(Z2MonthCells.make(days: Z2MonthCells.whole(days, month: month, calendar: cal), calendar: cal)) { item in
                    if let day = item.day {
                        cell(day)
                    } else {
                        Color.clear.aspectRatio(1, contentMode: .fit).accessibilityHidden(true)
                    }
                }
            }
            Z2LevelLegend(counts: counts)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var monthSummary: String {
        let count = Z2ProgressBoard.monthSummary(days)
        return T("gp300.progress.daysIn", count.inside, count.rated)
    }

    private var counts: Z2LevelLegend.Counts {
        Z2LevelLegend.Counts.make(days.map { (date: $0.date, level: Self.level($0.position)) })
    }

    /// Dieselben drei Lagen wie auf dem Teller und im Kalender.
    static func level(_ position: Z2TargetRange.Position?) -> Z2PlateDay.Level? {
        switch position {
        case .below: return .below
        case .inside: return .inside
        case .above: return .over
        case .none: return nil
        }
    }

    private func cell(_ day: Z2ProgressBoard.MonthDay) -> some View {
        let isToday: Bool = cal.isDateInToday(day.date)
        let isFuture: Bool = day.date > .now
        return ZStack {
            ring(Self.level(day.position), isToday: isToday)
            Text("\(cal.component(.day, from: day.date))")
                .font(.subheadline.weight(isToday ? .semibold : .regular))
                .foregroundColor(isToday ? style.kcalAccent.color : (isFuture ? style.secondaryText.color : style.primaryText.color))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(style.spacing.xs)
        }
        .aspectRatio(1, contentMode: .fit)
        .overlay(alignment: .bottomTrailing) {
            if let level = Self.level(day.position) {
                Z2LevelMark(level: level, side: 14)
                    .padding(1)
                    .background(style.background.color, in: Circle())
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(day.date.formatted(.dateTime.day().month(.wide)))
        .accessibilityValue(day.eaten.map { Z2Units.sentence("gp300.progress.cell.a11y", Z2Balance.energy($0), word(day.position)) }
                            ?? T("gp300.progress.cell.none"))
        .accessibilityHidden(isFuture)
    }

    @ViewBuilder private func ring(_ level: Z2PlateDay.Level?, isToday: Bool) -> some View {
        if isToday, level == nil {
            Circle().fill(Z2PlateTone.accentSoft.color)
        } else {
            switch level {
            case .inside:
                Circle().fill(style.card.color)
                Circle().strokeBorder(Z2PlateTone.range.color, lineWidth: 4)
            case .below:
                Circle().fill(style.card.color)
                Circle().strokeBorder(Z2PlateTone.open.color, lineWidth: 4)
            case .over:
                Circle().fill(style.card.color)
                Circle().strokeBorder(Z2PlateTone.over.color, lineWidth: 4)
            case nil:
                EmptyView()
            }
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
}

/// Am Ende: alle Zahlen als Tabelle (Name links, Wert rechts), zugeklappt; klappt an Ort und Stelle auf.
struct Z2AllNumbersCard: View {
    let rows: [(title: String, value: String)]
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        Z2Fold(title: T("gp300.progress.numbers")) {
            VStack(alignment: .leading, spacing: style.spacing.s) {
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
        }
        .padding(.horizontal, style.spacing.m)
        .background(style.card.color, in: RoundedRectangle(cornerRadius: style.cardRadius, style: .continuous))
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

