import SwiftUI
import PhotoCore

// Die neue Gestaltung (`LookVariant.bold`) des Verlaufs: oben das Urteil und das Ziel in Worten, darunter eine ruhige Tabelle, die Mittel zuerst.
// Unter jeder Zahl läuft eine feine Linie auf ihr Ziel zu. Was es verfehlt, steht in Himbeere, mit einem Dreieck davor, und die Linie geht darüber hinaus.

/// Reine Rechnung: Maße der Tabelle.
struct BoldHistoryTable: Equatable {
    static let dayWidth: CGFloat = 66
    static let arrowWidth: CGFloat = 15
    /// Platz vor jeder Zahl für das Dreieck.
    static let mark: CGFloat = 18

    /// Breite für eine Zahl mit ihren Linien.
    let room: CGFloat
    /// Größe aller Zahlen in den Zeilen.
    let number: CGFloat
    /// Größe der zwei Mittel, bevor sie eingepasst werden.
    let mean: CGFloat

    init(width: CGFloat, isFew: Bool, isLow: Bool) {
        let column: CGFloat = (width - 2 * Praxis.gutter - Self.dayWidth - Self.arrowWidth) / 2
        room = max(column - Self.mark - 2, 60)
        let base: CGFloat = isFew ? 31 : 25
        // Die Linien wachsen mit der Zahl und bleiben in ihrer Spalte.
        number = min(Praxis.size(base, max: base + 5), 25 * room / BoldHistoryTrack.width)
        mean = isLow ? 34 : 38
    }

    static let most: CGFloat = 64

    /// Höhe einer Zeile, so gewählt, dass unten nie eine halbe steht: Alle Tage passen in den Platz oder eine ganze Zahl von ihnen.
    static func rowHeight(room: CGFloat, days: Int, least: CGFloat) -> CGFloat {
        guard days > 0, room >= 2 * least else { return max(54, least) }
        let whole = min(CGFloat(days), (room / least).rounded(.down))
        return max(min(room / whole, most), least)
    }
}

/// Reine Rechnung: die zwei Linien unter „140/88“, für Zahlen in Größe 25. Jede beginnt links und läuft auf den Strich ihres Ziels zu.
struct BoldHistoryTrack: Equatable {
    static let width: CGFloat = 93
    /// Hier beginnt die Linie des unteren Werts, unter seiner Zahl.
    static let lowerStart: CGFloat = 53
    static let upperGoal: CGFloat = 34
    static let lowerGoal: CGFloat = 24
    /// So weit reicht eine Linie höchstens über ihr Ziel.
    static let upperOver: CGFloat = 15
    static let lowerOver: CGFloat = 16
    /// So viel fehlt im Ziel mindestens, so viel ragt sonst mindestens hinaus: Auch knapp ist zu sehen, auf welcher Seite.
    static let least: CGFloat = 4

    let upper: CGFloat
    let lower: CGFloat

    /// Geprüft mit der einen Regel der App (`TargetRange.check`).
    init(_ mean: Average, target: TargetRange) {
        let check = target.check(mean)
        upper = Self.length(mean.exactSystolic - Double(target.systolicBelow), isOver: check.isUpperOver, goal: Self.upperGoal, over: Self.upperOver)
        lower = Self.length(mean.exactDiastolic - Double(target.diastolicBelow), isOver: check.isLowerOver, goal: Self.lowerGoal, over: Self.lowerOver)
    }

    /// Weit entfernte Werte rücken immer weniger, bleiben aber verschieden.
    private static func length(_ difference: Double, isOver: Bool, goal: CGFloat, over: CGFloat) -> CGFloat {
        let way = CGFloat(abs(difference)) * 1.6
        if isOver { return goal + max(eased(way, over), least) }
        return goal - max(eased(way, goal - 6), least)
    }

    private static func eased(_ way: CGFloat, _ room: CGFloat) -> CGFloat { room * (1 - exp(-way / room)) }
}

/// Wie viele Tageszeiten im Ziel lagen, und welche nicht.
struct BoldHistoryCount: Equatable {
    struct Miss: Equatable {
        let day: Date
        let part: Daypart
    }

    var hits = 0
    var misses: [Miss] = []
    var total: Int { hits + misses.count }

    init(_ days: [HistoryDay], target: TargetRange) {
        for item in days {
            for found in item.parts {
                if Insights.isInTarget(found.readings, target: target) {
                    hits += 1
                } else {
                    misses.append(Miss(day: item.day, part: found.part))
                }
            }
        }
    }

    /// Bis zu so vielen stehen Tag und Tageszeit im Satz, sonst nur, wie viele es sind.
    static let mostNamed = 3

    /// „Nicht im Ziel: Mi und Fr am Morgen“. Ein Wochentag allein ist nur in den letzten sieben Tagen eindeutig. `nil`: alles im Ziel.
    func text(now: Date, calendar: Calendar = TextLanguage.calendar) -> String? {
        guard !misses.isEmpty else { return nil }
        let first = Insights.start(days: 7, now: now, calendar: calendar)
        guard misses.count <= Self.mostNamed, misses.allSatisfy({ $0.day >= first }) else { return T("history.misses", "\(misses.count)") }
        let list = ListFormatter()
        list.locale = LanguageChoice.locale
        let groups: [String] = [Daypart.morning, .daytime, .evening, .night].compactMap { part in
            let days: [String] = misses.filter { $0.part == part }.map { miss in
                calendar.isDate(miss.day, inSameDayAs: now) ? T("tab.today") : miss.day.weekdayShort
            }
            guard !days.isEmpty else { return nil }
            return T("history.on.\(part.rawValue)", list.string(from: days) ?? days.joined(separator: ", "))
        }
        return T("history.misses", groups.joined(separator: "; "))
    }
}

/// Alles unter dem Kopf der Seite.
struct BoldHistoryPage<Start: View>: View {
    /// Alle Messungen der Person, neueste zuerst.
    let all: [ReadingValue]
    /// Die Messungen dieser Auswahl.
    let shown: [ReadingValue]
    let person: Person
    let isFiltered: Bool
    @Binding var period: Period
    let onOpen: (Date) -> Void
    let onAdd: () -> Void
    /// Was dasteht, wenn die Auswahl leer ist.
    @ViewBuilder var start: Start
    /// Höhe von allem über der ersten Zeile.
    @State private var headHeight: CGFloat = 0
    @Environment(VeryHighNotes.self) private var notes
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var target: TargetRange? { person.homeTarget }
    private var isLarge: Bool { dynamicTypeSize.isAccessibilitySize }

    var body: some View {
        let days = HistoryDay.days(shown)
        let urgent = notes.current(all, person: person.id)
        // Erst wenige Tage, nichts gefiltert: große Zeilen und der Knopf zum Eintragen.
        let isFew = (1...2).contains(days.count) && !isFiltered && period == .week
        VStack(spacing: 0) {
            GeometryReader { geo in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 0) {
                        let isLow = geo.size.height < 575
                        let table = BoldHistoryTable(width: geo.size.width, isFew: isFew, isLow: isLow)
                        top(days, urgent: urgent, table: table, isLow: isLow)
                            .background {
                                GeometryReader { inner in
                                    Color.clear
                                        .onAppear { headHeight = inner.size.height }
                                        .onChange(of: inner.size.height) { _, height in headHeight = height }
                                }
                            }
                        if days.isEmpty {
                            start.padding(.horizontal, Praxis.gutter)
                        } else {
                            list(days, table: table, height: isFew ? (isLow ? 68 : 88) : rowHeight(geo.size.height, days: days.count))
                                .padding(.horizontal, Praxis.gutter)
                        }
                    }
                    .padding(.bottom, isFew ? 16 : (isLarge || days.isEmpty ? 32 : 0))
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            if isFew, urgent == nil { more }
        }
        // Eine klare Kante über der Leiste: Darunter rollt die Liste weg.
        .overlay(alignment: .bottom) { Rectangle().fill(Praxis.line).frame(height: 1) }
    }

    private func rowHeight(_ page: CGFloat, days: Int) -> CGFloat {
        let date = Praxis.lineHeight(Praxis.size(17, max: 40)) + Praxis.lineHeight(Praxis.size(14, relativeTo: .footnote, max: 32))
        return BoldHistoryTable.rowHeight(room: page - headHeight, days: days, least: max(46, date + 8))
    }

    /// Zeitraum, Hinweis, Urteil und Mittel.
    private func top(_ days: [HistoryDay], urgent: ReadingValue?, table: BoldHistoryTable, isLow: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            UnderlineTabs(items: Period.allCases, title: \.title, selection: $period)
                .padding(.top, isLarge ? 12 : 0)
                .padding(.horizontal, Praxis.gutter)
            // Auch wenn ein Filter nichts findet.
            if let urgent { notice(urgent) }
            if !days.isEmpty {
                verdict(days, isLow: isLow).padding(.horizontal, Praxis.gutter)
                Group {
                    if isLarge { means } else { meanRow(table) }
                }
                .padding(.horizontal, Praxis.gutter)
                .padding(.bottom, isLarge ? 20 : 12)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Derselbe Hinweis wie auf „Heute“; er steht, bis er geschlossen wird.
    private func notice(_ urgent: ReadingValue) -> some View {
        VeryHighNotice(value: "\(urgent.pressure), \(TodayView.when(urgent.date, now: AppClock.now))", onClose: { notes.close(all, person: person.id) })
            .padding(.horizontal, Praxis.gutter)
            .padding(.top, 16)
    }

    /// Unten fest: wie weit die Messwoche ist, und der Knopf.
    private var more: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let week = Insights.measuringWeek(all) {
                Text(T("history.week", Insights.weekCount(week), Insights.weekGoal)).font(Praxis.text(16)).foregroundStyle(Praxis.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Button(T("entry.add"), action: onAdd).buttonStyle(ActionButtonStyle()).accessibilityIdentifier("history.add")
        }
        .padding(.horizontal, Praxis.gutter)
        .padding(.top, 10)
        .padding(.bottom, 12)
    }

    // MARK: Kopf

    /// „10 von 12 im Ziel“, darunter das Ziel und in Worten, was es verfehlt. Ohne Ziel nur, wie viele Messungen es sind.
    private func verdict(_ days: [HistoryDay], isLow: Bool) -> some View {
        let count = target.map { BoldHistoryCount(days, target: $0) }
        let title = count.map { T("history.single", $0.hits, $0.total) } ?? TN("count.readings", shown.count)
        return VStack(alignment: .leading, spacing: 5) {
            Text(title)
                .font(Praxis.text(isLow ? 28 : 34, .semibold, relativeTo: .largeTitle, max: 56)).kerning(-0.8)
                .foregroundStyle(Praxis.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("history.count")
            if let target { goalLine(target) }
            if let misses = count?.text(now: AppClock.now) { missLine(misses) }
            if Insights.hidesVeryHigh(shown, target: target) { SingleHighNote() }
            PracticeReason(person: person)
            if isFiltered, let mean = Insights.average(shown) {
                Text("\(TN("count.readings", mean.count)) · \(T("history.mean", mean.shown(target).text))")
                    .font(Praxis.text(16)).foregroundStyle(Praxis.ink)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, isLow ? 8 : 16)
        .padding(.bottom, isLow ? 12 : 18)
    }

    /// „Ziel: oben unter 135, unten unter 85“, davor im Kleinen die Linie, die in der Tabelle auf ihr Ziel zuläuft.
    private func goalLine(_ target: TargetRange) -> some View {
        // Eine Zahl bricht nie allein um.
        let line: String = [target.systolicBelow, target.diastolicBelow].reduce(T("history.goal", target.systolicBelow, target.diastolicBelow)) {
            $0.replacingOccurrences(of: " \($1)", with: "\u{00A0}\($1)")
        }
        return HStack(alignment: .firstTextBaseline, spacing: 6) {
            if !isLarge { BoldHistoryLine(length: 9, goal: 13, color: Praxis.data, scale: 1).frame(width: 15, alignment: .leading) }
            Text(line).font(Praxis.text(16)).foregroundStyle(Praxis.ink)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("history.goal")
    }

    private func missLine(_ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            MissMark().frame(minWidth: 15, alignment: .leading)
            Text(text).font(Praxis.text(16, .medium)).foregroundStyle(Praxis.over)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("history.misses")
    }

    /// Erste Zeile der Tabelle: das Mittel morgens und abends, und wie oft es im Ziel war.
    private func meanRow(_ table: BoldHistoryTable) -> some View {
        let parts: [Daypart] = [.morning, .evening]
        let texts: [String] = parts.compactMap { Insights.average(shown, $0)?.shown(target).text }
        let size = InkMetrics.fitting(texts, size: table.mean, width: table.room)
        let counts: [String] = parts.compactMap { countText($0) }
        return HStack(alignment: .top, spacing: 0) {
            VStack(alignment: .leading, spacing: 13) {
                Text(T("report.avg.all")).font(Praxis.text(17, .semibold)).foregroundStyle(Praxis.ink).frame(minHeight: 20)
                Text(verbatim: "mmHg").font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
            }
            .lineLimit(1).minimumScaleFactor(0.6)
            .padding(.trailing, 6)
            .frame(width: BoldHistoryTable.dayWidth, alignment: .leading)
            ForEach(parts, id: \.self) { part in meanCell(part, size: size, count: Self.countSize(counts, room: table.room)) }
            Color.clear.frame(width: BoldHistoryTable.arrowWidth, height: 1)
        }
    }

    private func meanCell(_ part: Daypart, size: CGFloat, count: CGFloat) -> some View {
        let mean = Insights.average(shown, part)
        let check = mean.flatMap { found in target?.check(found) } ?? TargetCheck()
        let hits = countText(part)
        let spoken = mean.map { Spoken.mean($0, target: target) } ?? T("history.nothing")
        return VStack(alignment: .leading, spacing: 9) {
            HStack(spacing: 0) {
                DotMark(color: part.color).frame(width: BoldHistoryTable.mark, alignment: .leading)
                Text(part.title).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                    .lineLimit(1).minimumScaleFactor(0.7)
            }
            .frame(minHeight: 20)
            HStack(spacing: 0) {
                BoldHistorySlot(isMissed: !check.isUnder)
                if let mean {
                    InkNumber(mean.shown(target), size: size, check: check)
                } else {
                    InkNumber("–", size: size)
                }
            }
            if let hits {
                Text(hits).font(.system(size: count)).foregroundStyle(Praxis.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.leading, BoldHistoryTable.mark)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(["\(T("report.avg.all")), \(part.title), \(spoken)", hits].compactMap { $0 }.joined(separator: ". "))
    }

    /// „5 von 7 im Ziel“. Ohne Ziel oder ohne Messung `nil`.
    private func countText(_ part: Daypart) -> String? {
        guard let target, Insights.average(shown, part) != nil else { return nil }
        let found = Insights.daysInTarget(shown, part, target: target)
        return T("history.single", found.hits, found.days)
    }

    /// Beide Zählungen gleich groß: etwas kleiner, wenn dann beide in eine Zeile passen, sonst volle Größe in zwei Zeilen.
    private static func countSize(_ texts: [String], room: CGFloat) -> CGFloat {
        let full = Praxis.size(15, relativeTo: .footnote)
        let small = Praxis.size(12.5, relativeTo: .footnote)
        let atFull = texts.map { Praxis.width($0, full) }.max() ?? 0
        let atSmall = texts.map { Praxis.width($0, small) }.max() ?? 0
        return atFull > room && atSmall <= room ? small : full
    }

    /// Größte Schrift: „Morgens im Mittel 133/84, 5 von 7 im Ziel“, dasselbe abends.
    private var means: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach([Daypart.morning, .evening], id: \.self) { part in
                if let mean = Insights.average(shown, part) { meanLine(part, mean) }
            }
        }
    }

    private func meanLine(_ part: Daypart, _ mean: Average) -> some View {
        let number = mean.shown(target).text
        let count = countText(part)
        let isMissed = target.map { !$0.check(mean).isUnder } ?? false
        let line = ["\(part.title) \(T("history.mean", number))", count].compactMap { $0 }.joined(separator: ", ")
        var text = AttributedString(line)
        // Liegt das Mittel nicht im Ziel, ist seine Zahl himbeerfarben, wie überall.
        if isMissed, let range = text.range(of: number) {
            text[range].foregroundColor = Praxis.over
        }
        return HStack(alignment: .center, spacing: 10) {
            if isMissed { MissMark() } else { DotMark(color: part.color) }
            Text(text).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(["\(T("report.avg.all")), \(part.title). \(Spoken.mean(mean, target: target))", count]
            .compactMap { $0 }.joined(separator: ". "))
    }

    // MARK: Liste

    private func list(_ days: [HistoryDay], table: BoldHistoryTable, height: CGFloat) -> some View {
        ForEach(days) { item in
            Button { onOpen(item.day) } label: {
                if isLarge {
                    BoldHistoryLargeRow(item: item, target: target, isFiltered: isFiltered)
                } else {
                    BoldHistoryRow(item: item, target: target, table: table, height: height, isFiltered: isFiltered)
                }
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("history.open"))
        }
    }
}

/// Nicht im Ziel: ein Dreieck nach oben. Farbe und Form sagen dasselbe.
private struct MissMark: View {
    var body: some View {
        Image(systemName: "triangle.fill").font(Praxis.text(11, relativeTo: .footnote, max: 26)).foregroundStyle(Praxis.over)
            .accessibilityHidden(true)
    }
}

/// Der Platz vor einer Zahl, leer oder mit dem Dreieck.
private struct BoldHistorySlot: View {
    let isMissed: Bool

    var body: some View {
        Color.clear.frame(width: BoldHistoryTable.mark, height: 1)
            .overlay(alignment: .leading) {
                if isMissed {
                    Image(systemName: "triangle.fill").font(.system(size: 12)).foregroundStyle(Praxis.over).fixedSize()
                }
            }
            .accessibilityHidden(true)
    }
}

/// Eine feine Linie von links bis zum Wert, quer darüber der Strich des Ziels. Nur das Stück dahinter ist himbeerfarben.
private struct BoldHistoryLine: View {
    let length: CGFloat
    let goal: CGFloat
    let color: Color
    let scale: CGFloat

    var body: some View {
        let inside: CGFloat = min(length, goal) * scale
        let over: CGFloat = max(length - goal, 0) * scale
        ZStack(alignment: .leading) {
            Capsule().fill(color).frame(width: inside, height: 2)
            if over > 0 { Capsule().fill(Praxis.over).frame(width: over, height: 3).offset(x: goal * scale) }
            Rectangle().fill(Praxis.goal).frame(width: 1.5, height: 9).offset(x: goal * scale - 0.75)
        }
        .frame(height: 9, alignment: .leading)
        .accessibilityHidden(true)
    }
}

/// Ein Tag: Wochentag und Datum, daneben morgens und abends.
private struct BoldHistoryRow: View {
    let item: HistoryDay
    let target: TargetRange?
    let table: BoldHistoryTable
    let height: CGFloat
    /// Bei einem Filter heißt ein leerer Platz nicht „keine Messung“, er bleibt leer.
    let isFiltered: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 0) {
                BoldHistoryDate(day: item.day).padding(.trailing, 6)
                    .frame(width: BoldHistoryTable.dayWidth, alignment: .leading)
                cell(.morning)
                cell(.evening)
                Chevron().frame(width: BoldHistoryTable.arrowWidth, alignment: .trailing)
            }
            .frame(minHeight: height)
            // Tagsüber und nachts sind selten: eine eigene Zeile im selben Tag, mit diesem Wort.
            ForEach([Daypart.night, .daytime], id: \.self) { part in
                if !item.measured(part).isEmpty { other(part) }
            }
        }
        .overlay(alignment: .top) { Rectangle().fill(Praxis.line).frame(height: 1) }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private func other(_ part: Daypart) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(part.title).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
                .padding(.leading, BoldHistoryTable.mark)
                .accessibilityHidden(true)
            cell(part)
        }
        .padding(.leading, BoldHistoryTable.dayWidth)
        .padding(.top, 2)
        .padding(.bottom, 12)
    }

    @ViewBuilder
    private func cell(_ part: Daypart) -> some View {
        let readings = item.measured(part)
        Group {
            if let mean = Insights.average(readings) {
                figure(part, mean, isMissed: target.map { !Insights.isInTarget(readings, target: $0) } ?? false)
            } else if !isFiltered {
                gap(part)
            } else {
                Color.clear.frame(height: 1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Das Dreieck sagt dasselbe wie die Zählung oben: Auch eine Tageszeit mit einem sehr hohen Einzelwert ist nicht im Ziel.
    private func figure(_ part: Daypart, _ mean: Average, isMissed: Bool) -> some View {
        let shown = mean.shown(target)
        let size = InkMetrics.fitting([shown.text], size: table.number, width: table.room)
        let values = "\(part.title), \(Spoken.mean(mean, target: target))"
        return VStack(alignment: .leading, spacing: 5) {
            HStack(spacing: 0) {
                BoldHistorySlot(isMissed: isMissed)
                InkNumber(shown, size: size, check: target?.check(mean) ?? TargetCheck())
            }
            if let target {
                lines(BoldHistoryTrack(mean, target: target), color: part.color).padding(.leading, BoldHistoryTable.mark)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isMissed ? "\(values). \(T("today.notunder"))" : values)
    }

    private func lines(_ track: BoldHistoryTrack, color: Color) -> some View {
        let scale: CGFloat = table.number / 25
        return ZStack(alignment: .leading) {
            BoldHistoryLine(length: track.upper, goal: BoldHistoryTrack.upperGoal, color: color, scale: scale)
            BoldHistoryLine(length: track.lower, goal: BoldHistoryTrack.lowerGoal, color: color, scale: scale)
                .offset(x: BoldHistoryTrack.lowerStart * scale)
        }
        .frame(width: BoldHistoryTrack.width * scale, alignment: .leading)
    }

    /// Noch offen oder ausgelassen, in Worten.
    private func gap(_ part: Daypart) -> some View {
        let text = Insights.isOpen(part, on: item.day, now: AppClock.now) ? T("today.open") : T("history.nothing")
        return Text(text).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.leading, BoldHistoryTable.mark)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel("\(part.title), \(text)")
    }
}

/// Wochentag und Datum.
private struct BoldHistoryDate: View {
    let day: Date

    private var isToday: Bool { TextLanguage.calendar.isDate(day, inSameDayAs: AppClock.now) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(isToday ? T("tab.today") : day.weekdayShort)
                .font(Praxis.text(17, .semibold, max: 40)).foregroundStyle(Praxis.ink)
            Text(day.dayMonth()).font(Praxis.text(14, relativeTo: .footnote, max: 32)).foregroundStyle(Praxis.mute)
        }
        .lineLimit(1)
        .minimumScaleFactor(0.6)
    }
}

/// Größte Schrift: derselbe Tag als Liste zum Lesen, jede Tageszeit mit Namen, Zahl und in Worten, wenn sie nicht im Ziel ist.
private struct BoldHistoryLargeRow: View {
    let item: HistoryDay
    let target: TargetRange?
    let isFiltered: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) { BoldHistoryDate(day: item.day); Spacer(minLength: 0); Chevron() }
            ForEach([Daypart.night, .morning, .daytime, .evening], id: \.self) { part in cell(part) }
        }
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) { Rectangle().fill(Praxis.line).frame(height: 1) }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func cell(_ part: Daypart) -> some View {
        let readings = item.measured(part)
        if let mean = Insights.average(readings) {
            let isMissed = target.map { !Insights.isInTarget(readings, target: $0) } ?? false
            let shown = mean.shown(target)
            VStack(alignment: .leading, spacing: 6) {
                name(part)
                InkNumber(shown, size: InkMetrics.fitting([shown.text], size: 46, width: 260), check: target?.check(mean) ?? TargetCheck())
                if isMissed {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        MissMark()
                        Text(T("today.notunder")).font(Praxis.text(15, .semibold, relativeTo: .footnote)).foregroundStyle(Praxis.over)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(["\(part.title), \(Spoken.mean(mean, target: target))", isMissed ? T("today.notunder") : nil]
                .compactMap { $0 }.joined(separator: ". "))
        } else if !isFiltered, part == .morning || part == .evening {
            VStack(alignment: .leading, spacing: 6) {
                name(part)
                Text(Insights.isOpen(part, on: item.day, now: AppClock.now) ? T("today.open") : T("history.nothing"))
                    .font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func name(_ part: Daypart) -> some View {
        Text(part.title).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.mute)
            .fixedSize(horizontal: false, vertical: true)
    }
}
