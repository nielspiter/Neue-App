import SwiftUI
import PhotoCore

// Die neue Gestaltung (`LookVariant.bold`) des Verlaufs: Die Liste ist das Bild. Jede Tageszeit ist ein liegender Körper, sein linkes Ende
// ist der obere, sein rechtes der untere Wert. Im Ziel liegt er ganz zwischen den zwei Ziellinien. Nur was das Ziel verfehlt, ragt darüber.

/// Reine Rechnung: wo ein Körper in seiner Zeile beginnt und endet.
struct BoldHistoryScale: Equatable {
    /// Breite für Wochentag und Datum.
    static let dayWidth: CGFloat = 62
    /// So weit rückt ein Ende im Ziel höchstens nach innen. Dahinter stehen die Zahlen, immer auf derselben Kante.
    static let innerRoom: CGFloat = 22
    static let inset: CGFloat = 32
    /// So viel bleibt im Ziel mindestens frei, damit der Körper die Linie nicht berührt.
    static let leastInside: CGFloat = 2
    /// Auch ein Wert genau auf der Grenze ist als Stück in Himbeere zu sehen.
    static let leastOver: CGFloat = 7

    /// Linie für den oberen Wert.
    let upper: CGFloat
    /// Linie für den unteren Wert.
    let lower: CGFloat
    private let leftRoom: CGFloat
    private let rightRoom: CGFloat = 28

    init(width: CGFloat) {
        leftRoom = min(max(width * 0.08, 20), 33)
        upper = Praxis.gutter + Self.dayWidth + 2 + leftRoom
        lower = max(width - 60, upper + 150)
    }

    var span: CGFloat { lower - upper }

    struct Ends: Equatable {
        var left: CGFloat
        var right: CGFloat
        /// Länge der Stücke jenseits der Linien. Null: im Ziel.
        var leftOver: CGFloat = 0
        var rightOver: CGFloat = 0
        var width: CGFloat { right - left }
    }

    /// Mit Ziel: gemessen von den zwei Grenzen, geprüft mit der einen Regel der App (`TargetRange.check`).
    func ends(_ mean: Average, target: TargetRange) -> Ends {
        let check = target.check(mean)
        let up = shift(mean.exactSystolic - Double(target.systolicBelow), isOver: check.isUpperOver, room: leftRoom)
        let down = shift(mean.exactDiastolic - Double(target.diastolicBelow), isOver: check.isLowerOver, room: rightRoom)
        return Ends(left: upper - up, right: lower + down, leftOver: max(up, 0), rightOver: max(down, 0))
    }

    /// Ohne Ziel: gemessen vom höchsten Mittel der Liste. Nichts ragt heraus, nichts wird verglichen.
    func ends(_ mean: Average, highest: Average) -> Ends {
        let up = shift(min(mean.exactSystolic - highest.exactSystolic, 0), isOver: false, room: leftRoom)
        let down = shift(min(mean.exactDiastolic - highest.exactDiastolic, 0), isOver: false, room: rightRoom)
        return Ends(left: upper - up, right: lower + down)
    }

    /// Nach außen positiv. Weit entfernte Werte rücken immer weniger, bleiben aber verschieden und auf dem Bildschirm.
    private func shift(_ difference: Double, isOver: Bool, room: CGFloat) -> CGFloat {
        let way = CGFloat(abs(difference)) * span / 50
        if isOver { return max(Self.eased(way, room), Self.leastOver) }
        return -max(Self.eased(way, Self.innerRoom), Self.leastInside)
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

extension HistoryDay {
    /// Das höchste Mittel oben und das höchste unten. Nur für die Liste ohne Ziel.
    static func highest(_ days: [HistoryDay]) -> Average {
        let means = days.flatMap(\.parts).compactMap { Insights.average($0.readings) }
        return Average(exactSystolic: means.map(\.exactSystolic).max() ?? 0, exactDiastolic: means.map(\.exactDiastolic).max() ?? 0,
                       pulse: 0, count: means.count)
    }

    /// „Morgens“ und „Abends“ stehen nur einmal im Bild: im obersten Körper ihrer Tageszeit.
    static func named(_ days: [HistoryDay]) -> [Daypart: Date] {
        var result: [Daypart: Date] = [:]
        for item in days {
            for found in item.parts where result[found.part] == nil { result[found.part] = item.day }
        }
        return result
    }
}

/// Maße einer Zeile: groß bei wenigen Tagen, etwas kleiner auf niedrigen Bildschirmen.
struct BoldHistoryLook: Equatable {
    let morning: CGFloat
    let other: CGFloat
    let morningText: CGFloat
    let otherText: CGFloat
    let padding: CGFloat

    init(isFew: Bool, isLow: Bool) {
        if isFew {
            morning = isLow ? 54 : 72
            other = isLow ? 40 : 54
            morningText = isLow ? 26 : 31
            otherText = isLow ? 22 : 26
            padding = isLow ? 12 : 17
        } else {
            morning = isLow ? 30 : 35
            other = isLow ? 24 : 27
            morningText = isLow ? 20 : 23
            otherText = isLow ? 16 : 18
            padding = isLow ? 5 : 6.5
        }
    }

    /// Höhe und Zahl wachsen mit der eingestellten Schrift.
    func height(_ part: Daypart) -> CGFloat {
        let base = part == .morning ? morning : other
        return max(base, Praxis.lineHeight(text(part)))
    }

    func text(_ part: Daypart) -> CGFloat {
        let base = part == .morning ? morningText : otherText
        return Praxis.size(base, max: base + 7)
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
                        UnderlineTabs(items: Period.allCases, title: \.title, selection: $period)
                            .padding(.top, isLarge ? 12 : 0)
                            .padding(.horizontal, Praxis.gutter)
                        // Auch wenn ein Filter nichts findet.
                        if let urgent { notice(urgent) }
                        if days.isEmpty {
                            start.padding(.horizontal, Praxis.gutter)
                        } else {
                            head(days, isLow: geo.size.height < 575).padding(.horizontal, Praxis.gutter)
                            list(days, width: geo.size.width, isFew: isFew, isLow: geo.size.height < 575)
                            if days.count > 2, days.count <= 7 { means.padding(.horizontal, Praxis.gutter).padding(.top, 20) }
                        }
                    }
                    .padding(.bottom, isFew ? 16 : 32)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            if isFew, urgent == nil { more }
        }
        // Eine klare Kante über der Leiste: Darunter rollt die Liste weg.
        .overlay(alignment: .bottom) { Rectangle().fill(Praxis.line).frame(height: 1) }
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

    /// „10 von 12 im Ziel“ und darunter in Worten, was nicht. Ohne Ziel nur, wie viele Messungen es sind.
    private func head(_ days: [HistoryDay], isLow: Bool) -> some View {
        let count = target.map { BoldHistoryCount(days, target: $0) }
        let title = count.map { T("history.single", $0.hits, $0.total) } ?? TN("count.readings", shown.count)
        return VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(Praxis.text(isLow ? 28 : 34, .semibold, relativeTo: .largeTitle, max: 56)).kerning(-0.8)
                .foregroundStyle(Praxis.ink)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("history.count")
            if let misses = count?.text(now: AppClock.now) { missLine(misses) }
            if Insights.hidesVeryHigh(shown, target: target) { SingleHighNote() }
            PracticeReason(person: person)
            if isFiltered, let mean = Insights.average(shown) {
                Text("\(TN("count.readings", mean.count)) · \(T("history.mean", mean.shown(target).text))")
                    .font(Praxis.text(16)).foregroundStyle(Praxis.ink)
            }
            // Bei vielen Tagen läge das Mittel am Ende der Liste zu weit weg.
            if days.count > 7 { means.padding(.top, 4) }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(.top, isLow ? 10 : 18)
        .padding(.bottom, isLow ? 10 : 14)
    }

    private func missLine(_ text: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Capsule().fill(Praxis.over).frame(width: 16, height: 7).offset(y: -2).accessibilityHidden(true)
            Text(text).font(Praxis.text(16)).foregroundStyle(Praxis.ink)
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("history.misses")
    }

    /// „Morgens im Mittel 133/84, 5 von 7 im Ziel“, dasselbe abends.
    private var means: some View {
        VStack(alignment: .leading, spacing: 8) {
            ForEach([Daypart.morning, .evening], id: \.self) { part in
                if let mean = Insights.average(shown, part) { meanLine(part, mean) }
            }
        }
    }

    private func meanLine(_ part: Daypart, _ mean: Average) -> some View {
        let number = mean.shown(target).text
        let hits = target.map { Insights.daysInTarget(shown, part, target: $0) }
        let count = hits.map { T("history.single", $0.hits, $0.days) }
        let line = ["\(part.title) \(T("history.mean", number))", count].compactMap { $0 }.joined(separator: ", ")
        var text = AttributedString(line)
        // Liegt das Mittel nicht im Ziel, ist seine Zahl himbeerfarben, wie überall.
        if let target, !target.check(mean).isUnder, let range = text.range(of: number) {
            text[range].foregroundColor = Praxis.over
        }
        return HStack(alignment: .center, spacing: 10) {
            PartMark(part: part)
            Text(text).font(Praxis.text(15, relativeTo: .footnote)).foregroundStyle(Praxis.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(["\(T("report.avg.all")), \(part.title). \(Spoken.mean(mean, target: target))", count]
            .compactMap { $0 }.joined(separator: ". "))
    }

    // MARK: Liste

    @ViewBuilder
    private func list(_ days: [HistoryDay], width: CGFloat, isFew: Bool, isLow: Bool) -> some View {
        if isLarge {
            ForEach(days) { item in
                Button { onOpen(item.day) } label: {
                    BoldHistoryLargeRow(item: item, target: target, isFiltered: isFiltered)
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("history.open"))
            }
        } else {
            let scale = BoldHistoryScale(width: width)
            let look = BoldHistoryLook(isFew: isFew, isLow: isLow)
            let highest = HistoryDay.highest(days)
            let named = HistoryDay.named(days)
            BoldHistoryAxis(scale: scale, width: width, target: target)
            ForEach(days) { item in
                Button { onOpen(item.day) } label: {
                    BoldHistoryRow(item: item, target: target, highest: highest, scale: scale, look: look, width: width,
                                   isFiltered: isFiltered, isFirst: item.day == days.first?.day,
                                   named: Set(named.filter { $0.value == item.day }.map(\.key)))
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("history.open"))
            }
        }
    }
}

/// Über der Liste: welche Linie welche Grenze ist.
private struct BoldHistoryAxis: View {
    let scale: BoldHistoryScale
    let width: CGFloat
    let target: TargetRange?

    var body: some View {
        HStack(spacing: 0) {
            Text(verbatim: "mmHg").frame(width: scale.upper - Praxis.gutter, alignment: .leading)
            label("value.top", target?.systolicBelow)
            Spacer(minLength: 8)
            label("value.bottom", target?.diastolicBelow)
        }
        .font(Praxis.text(14, relativeTo: .footnote, max: 18))
        .foregroundStyle(Praxis.mute)
        .lineLimit(1)
        .minimumScaleFactor(0.65)
        .padding(.horizontal, Praxis.gutter)
        .padding(.bottom, 7)
        .frame(width: width, alignment: .leading)
        .accessibilityHidden(true)
    }

    private func label(_ name: String, _ goal: Int?) -> Text {
        let word = Text(T(name)).fontWeight(.semibold)
        guard let goal else { return word }
        return word + Text(verbatim: " ") + Text(T("goal.limit", goal))
    }
}

/// Ein Tag: links Wochentag und Datum, daneben seine Tageszeiten untereinander.
private struct BoldHistoryRow: View {
    let item: HistoryDay
    let target: TargetRange?
    let highest: Average
    let scale: BoldHistoryScale
    let look: BoldHistoryLook
    let width: CGFloat
    /// Bei einem Filter heißt ein fehlender Körper nicht „keine Messung“.
    let isFiltered: Bool
    let isFirst: Bool
    /// Tageszeiten, deren Name hier im Körper steht.
    let named: Set<Daypart>

    private var parts: [Daypart] {
        [Daypart.night, .morning, .daytime, .evening].filter { part in
            if !item.measured(part).isEmpty { return true }
            return !isFiltered && (part == .morning || part == .evening)
        }
    }

    var body: some View {
        ZStack(alignment: .leading) {
            BoldHistoryDate(day: item.day)
                .frame(width: BoldHistoryScale.dayWidth, alignment: .leading)
                .padding(.leading, Praxis.gutter)
            VStack(alignment: .leading, spacing: 4) {
                ForEach(parts, id: \.self) { part in line(part) }
            }
        }
        .padding(.vertical, look.padding)
        .frame(width: width, alignment: .leading)
        .frame(minHeight: 58)
        .overlay(alignment: .trailing) { Chevron().padding(.trailing, 14) }
        .background { ground }
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    /// Die zwei Zielbereiche mit ihren Linien. Ohne Lücke von Zeile zu Zeile, so laufen sie durch die ganze Liste.
    private var ground: some View {
        ZStack(alignment: .topLeading) {
            if target != nil {
                zone(from: scale.upper, length: 130)
                zone(from: scale.lower, length: width - scale.lower)
            }
            if !isFirst {
                Rectangle().fill(Praxis.line).frame(width: max(width - 2 * Praxis.gutter, 1), height: 1).offset(x: Praxis.gutter)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .accessibilityHidden(true)
    }

    private func zone(from x: CGFloat, length: CGFloat) -> some View {
        LinearGradient(colors: [BoldSky.zone, BoldSky.zone.opacity(0)], startPoint: .leading, endPoint: .trailing)
            .frame(width: max(length, 1))
            .overlay(alignment: .leading) { Rectangle().fill(Praxis.goal).frame(width: 1.5) }
            .offset(x: x)
    }

    @ViewBuilder
    private func line(_ part: Daypart) -> some View {
        let readings = item.measured(part)
        if let mean = Insights.average(readings) {
            let ends = target.map { scale.ends(mean, target: $0) } ?? scale.ends(mean, highest: highest)
            let isMissed = target.map { !Insights.isInTarget(readings, target: $0) } ?? false
            BoldHistoryBody(part: part, mean: mean.shown(target), ends: ends, scale: scale, look: look, word: word(part, isMissed: isMissed))
                .overlay(alignment: .leading) {
                    // Das Mittel läge im Ziel, aber eine Messung war sehr hoch: Der Punkt steht vor der Linie, warum, sagt der Satz oben.
                    if isMissed, ends.leftOver == 0, ends.rightOver == 0 { DotMark(color: Praxis.over).offset(x: scale.upper - 17) }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(spoken(part, mean, isMissed: isMissed))
        } else {
            gap(part)
        }
    }

    /// Tagsüber und nachts sind selten, ihr Name steht immer da.
    private func word(_ part: Daypart, isMissed: Bool) -> String? {
        if named.contains(part) || part == .daytime || part == .night { return part.title }
        return isMissed ? T("today.notunder") : nil
    }

    private func spoken(_ part: Daypart, _ mean: Average, isMissed: Bool) -> String {
        let values = "\(part.title), \(Spoken.mean(mean, target: target))"
        return isMissed ? "\(values). \(T("today.notunder"))" : values
    }

    /// Gestrichelt von Linie zu Linie: noch offen oder ausgelassen, in Worten.
    private func gap(_ part: Daypart) -> some View {
        let isOpen = Insights.isOpen(part, on: item.day, now: AppClock.now)
        let text = T("history.gap", part.title, isOpen ? T("today.open") : T("history.nothing"))
        return Capsule().fill(BoldSky.open)
            .overlay { Capsule().strokeBorder(Praxis.radio, style: StrokeStyle(lineWidth: 1.3, lineCap: .round, dash: [3, 4])) }
            .overlay {
                Text(text).font(Praxis.text(14, relativeTo: .footnote, max: 19)).foregroundStyle(Praxis.mute)
                    .lineLimit(1).minimumScaleFactor(0.65)
                    .padding(.horizontal, 12)
            }
            .frame(width: scale.span - 4, height: look.height(part))
            .offset(x: scale.upper + 2)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(text)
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

/// Ein liegender Körper: links endet er am oberen, rechts am unteren Wert. In Himbeere nur die Stücke jenseits der Linien.
private struct BoldHistoryBody: View {
    let part: Daypart
    let mean: ShownMean
    let ends: BoldHistoryScale.Ends
    let scale: BoldHistoryScale
    let look: BoldHistoryLook
    let word: String?

    private var height: CGFloat { look.height(part) }
    private var size: CGFloat { look.text(part) }

    var body: some View {
        ZStack(alignment: .leading) {
            shape.frame(width: ends.width, height: height).offset(x: ends.left)
            figures.frame(width: scale.span - 2 * BoldHistoryScale.inset, height: height)
                .offset(x: scale.upper + BoldHistoryScale.inset)
        }
        .frame(height: height, alignment: .leading)
    }

    private var shape: some View {
        HStack(spacing: 0) {
            if ends.leftOver > 0 { fill(BoldSky.over).frame(width: ends.leftOver) }
            fill(BoldSky.body(part))
            if ends.rightOver > 0 { fill(BoldSky.over).frame(width: ends.rightOver) }
        }
        .clipShape(Capsule())
        .overlay { Capsule().strokeBorder(Color.white.opacity(0.16), lineWidth: 1.5) }
        .background { Capsule().fill(BoldSky.shadow).blur(radius: 5).offset(y: 5).padding(.horizontal, 3) }
    }

    private func fill(_ colors: [Color]) -> LinearGradient {
        LinearGradient(gradient: BoldSky.light(colors), startPoint: .top, endPoint: .bottom)
    }

    /// Die Zahlen stehen in jeder Zeile auf derselben Kante, dazwischen höchstens ein Wort.
    private var figures: some View {
        HStack(spacing: 0) {
            number(mean.systolic)
            Spacer(minLength: 0)
            if let word, let wordSize { Text(word).font(.system(size: wordSize)) }
            Spacer(minLength: 0)
            number(mean.diastolic)
        }
        .foregroundStyle(BoldSky.onBody)
        .lineLimit(1)
    }

    private func number(_ value: Int) -> some View {
        Text(verbatim: "\(value)").font(.system(size: size, weight: size > 25 ? .regular : .medium)).monospacedDigit().fixedSize()
    }

    /// So groß, dass das Wort zwischen die Zahlen passt. Würde es zu klein, bleibt es weg; oben und für VoiceOver steht es ohnehin.
    private var wordSize: CGFloat? {
        guard let word else { return nil }
        let digits = Praxis.width("\(mean.systolic)", size) + Praxis.width("\(mean.diastolic)", size)
        let room = scale.span - 2 * BoldHistoryScale.inset - digits * 1.05 - 10
        let most = Praxis.size(14, relativeTo: .footnote, max: 17)
        let wide = Praxis.width(word, most)
        guard wide > room, wide > 0 else { return most }
        let fitted = most * room / wide
        return fitted >= 10.5 ? fitted : nil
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
        .padding(.horizontal, Praxis.gutter)
        .frame(maxWidth: .infinity, alignment: .leading)
        .overlay(alignment: .top) { Rectangle().fill(Praxis.line).frame(height: 1).padding(.horizontal, Praxis.gutter) }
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
                    Text(T("today.notunder")).font(Praxis.text(15, .semibold, relativeTo: .footnote)).foregroundStyle(Praxis.over)
                        .fixedSize(horizontal: false, vertical: true)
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
