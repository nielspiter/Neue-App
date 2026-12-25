import SwiftUI
import SwiftData
import Combine
import PhotoCore

/// Verlauf: ein Satz aus den eigenen Einträgen, darunter als Beleg die Sonnen der Nächte (sieben Tage getrennt nach vor und nach
/// Mitternacht, 30 Tage in Kalenderfolge mit einem Punkt an späten Tagen), dann Mittelwerte und der
/// Vergleich der Abende. Mit Plus steht über 30 Tagen und allen Monaten zuerst der Vergleich, den die Bezahlseite verspricht.
struct TrendView: View {
    var onNight: () -> Void = {}

    @Environment(CoreServices.self) private var core
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.scenePhase) private var scenePhase
    /// Bezugstag der Zeiträume; rückt über Mitternacht und beim Zurückkehren in die App weiter.
    @State private var today = Date.now
    @Query(sort: \Night.bedtime, order: .reverse) private var nights: [Night]
    @State private var range = Range(rawValue: UserDefaults.standard.string(forKey: "shotRange") ?? "") ?? .week

    enum Range: String, CaseIterable, Identifiable {
        case week, month, all
        var id: String { rawValue }
        var title: String {
            switch self {
            case .week: return T("trend.7")
            case .month: return T("trend.30")
            case .all: return T("trend.all")
            }
        }
        var days: Int? {
            switch self {
            case .week: return 7
            case .month: return 30
            case .all: return nil
            }
        }
    }

    private var hasAccess: Bool {
        #if DEBUG
        // Nur für Bildschirmfotos: Ansicht mit Tintono Plus.
        if UserDefaults.standard.bool(forKey: "shotPlus") { return true }
        #endif
        return core.purchases.hasAccess
    }

    private var isLocked: Bool { range != .week && !hasAccess }

    /// Nächte mit offener Bettzeit zählen nirgends mit.
    private var usable: [NightFacts] { nights.filter(\.isUsable).map(\.facts) }

    private var facts: [NightFacts] { Self.select(usable, days: range.days, now: today) }

    /// Nächte im Zeitraum, ab Mitternacht vor (days − 1) Tagen: jeder Wochentag höchstens einmal in der 7-Tage-Ansicht.
    static func select(_ nights: [NightFacts], days: Int?, now: Date = .now, calendar: Calendar = .current) -> [NightFacts] {
        let finished = nights.filter { $0.wakeTime != nil }
        guard let days else { return finished }
        let start = calendar.date(byAdding: .day, value: -(days - 1), to: calendar.startOfDay(for: now)) ?? now
        return finished.filter { ($0.wakeTime ?? .distantPast) >= start }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                TabHeader(title: T("tab.trend")) {}
                rangeTabs.padding(.top, 12)
                if isLocked {
                    lockedPreview.padding(.top, 24)
                } else if facts.isEmpty {
                    empty.padding(.top, 24)
                } else {
                    content.padding(.top, 24)
                }
            }
            .padding(.horizontal, Metrics.side)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if isLocked {
                FixedAction(content: plusButton)
            } else if facts.isEmpty {
                FixedAction(content: nightButton)
            }
        }
        .nachtBackground()
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in today = .now }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { today = .now }
        }
    }

    private var plusButton: some View {
        Button(T("trend.locked.button")) { core.isPaywallPresented = true }.buttonStyle(MainButtonStyle())
    }

    private var nightButton: some View { Button(T("diary.empty.go"), action: onNight).buttonStyle(MainButtonStyle()) }

    private var rangeTabs: some View {
        // Sehr große Schrift: untereinander, damit kein Wort gequetscht wird.
        let isBig = typeSize.isAccessibilitySize
        let layout = isBig ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
        return layout {
            ForEach(Range.allCases) { item in
                let on = range == item
                let locked = item != .week && !hasAccess
                Button { range = item } label: { tabLabel(item.title, on: on, locked: locked) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(locked ? item.title + ", " + T("paywall.headline") : item.title)
                    .accessibilityAddTraits(on ? [.isSelected, .isButton] : .isButton)
            }
        }
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private func tabLabel(_ title: String, on: Bool, locked: Bool) -> some View {
        HStack(spacing: 7) {
            if locked { Image(systemName: "lock.fill").font(.system(size: 12)).foregroundStyle(on ? Palette.onPick : Palette.muted) }
            Text(title).font(Typo.text(16, bold: on)).lineLimit(1).minimumScaleFactor(0.65)
        }
        .foregroundStyle(on ? Palette.onPick : Palette.ink)
        .padding(.horizontal, 6)
        .frame(maxWidth: .infinity, minHeight: 44)
        .background(on ? Palette.pick : .clear, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .contentShape(Rectangle())
    }

    @ViewBuilder private var content: some View {
        let facts = self.facts
        let statement = TrendStatement.make(facts)
        let lead = range != .week && hasAccess ? Self.lead(SleepMath.comparisons(facts)) : nil
        VStack(alignment: .leading, spacing: 0) {
            if let lead { leading(lead).padding(.bottom, 34) }
            PageTitle(Self.broken(statement.text), size: lead == nil ? 28 : 21)
            footnote(T("diary.legend")).padding(.top, 6)
            suns(facts).padding(.top, 20)
            if let count = statement.compared { footnote(T("trend.say.note", count)).padding(.top, range == .month ? 12 : 20) }
            values(facts).padding(.top, 18)
            comparison(without: lead?.note)
        }
    }

    /// Der Vergleich, der oben steht: am liebsten einer, der guttat, sonst der deutlichste. Zu kleine Unterschiede sagen nichts.
    static func lead(_ items: [SleepMath.NoteComparison]) -> SleepMath.NoteComparison? {
        let clear = items.filter { abs($0.withNote - $0.withoutNote) >= TrendStatement.minimumDifference }
        return clear.first { $0.withNote > $0.withoutNote } ?? clear.first
    }

    /// Nach dem Doppelpunkt beginnt eine neue Zeile: oben worum es geht, darunter die Aussage.
    static func broken(_ title: String) -> String {
        guard let colon = title.range(of: ": ") else { return title }
        return title.replacingCharacters(in: colon, with: ":\n")
    }

    private func leading(_ item: SleepMath.NoteComparison) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(Self.broken(T(item.withNote > item.withoutNote ? "trend.note.better" : "trend.note.worse", item.note.title)), size: 28)
            PaywallSuns(item: item, radius: 74, with: T("trend.compare.on"), without: T("trend.compare.off")).padding(.top, 20)
            footnote(T("trend.compare.nights", item.nightsWith, item.nightsWithout) + ". " + T("trend.compare.note")).padding(.top, 12)
        }
    }

    /// Der Beleg zum Satz. Sieben Tage: Nächte vor und nach Mitternacht in eigenen Reihen, die bessere Gruppe oben. 30 Tage: jeder Tag
    /// in Kalenderfolge, damit man ihn findet; ein Punkt heißt nach Mitternacht im Bett.
    @ViewBuilder private func suns(_ facts: [NightFacts], paleBefore: Date? = nil) -> some View {
        switch range {
        case .all:
            SunRows(items: Self.monthItems(facts, paleBefore: paleBefore))
        case .month:
            VStack(alignment: .leading, spacing: 16) {
                SunRows(items: SunGroup.days(facts, paleBefore: paleBefore), isDense: true)
                lateKey(facts)
            }
        case .week:
            VStack(alignment: .leading, spacing: 32) {
                ForEach(SunGroup.make(facts, paleBefore: paleBefore)) { group in
                    VStack(alignment: .leading, spacing: 10) {
                        if let title = group.title { groupTitle(title) }
                        SunRows(items: group.items)
                    }
                }
            }
        }
    }

    private func groupTitle(_ title: String) -> some View {
        Text(title).font(Typo.text(17, bold: true)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }

    /// Erklärt den Punkt und nennt je Seite den Schnitt, wenn der Unterschied etwas sagt.
    @ViewBuilder private func lateKey(_ facts: [NightFacts]) -> some View {
        let halves = TrendStatement.halves(facts)
        let words = halves.map { Feeling.contrast($0.early, $0.late) }
        VStack(alignment: .leading, spacing: 6) {
            if let words { keyRow(T("trend.group.early"), average: words.0, isLate: false) }
            if facts.contains(where: { !TrendStatement.isEarly($0) }) {
                keyRow(T("trend.group.late"), average: words?.1, isLate: true)
            }
        }
    }

    private func keyRow(_ title: String, average: String?, isLate: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            if isLate { Circle().fill(Palette.ink).frame(width: 7, height: 7).offset(y: -2).accessibilityHidden(true) }
            Text(title).foregroundStyle(Palette.ink)
            Spacer(minLength: 8)
            if let average { Text(T("trend.average", average)).foregroundStyle(Palette.muted) }
        }
        .font(Typo.text(17))
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }

    static func monthItems(_ facts: [NightFacts], paleBefore: Date?) -> [SunItem] {
        BedSpan.months(facts).map { month in
            var item = month.item
            item.isPale = paleBefore != nil && !month.isLast
            return item
        }
    }

    private func values(_ facts: [NightFacts]) -> some View {
        VStack(spacing: 0) {
            // Die Monatssonnen zeigen nicht, was die Überschrift sagt: Hier steht der Beleg.
            if range == .all {
                ForEach(SunGroup.make(facts)) { group in
                    if let title = group.title, let word = group.average { valueRow(title, word) }
                }
            }
            if let average = SleepMath.averageInBed(facts) {
                valueRow(T("trend.inbed"), SleepMath.durationText(average))
            }
            if let bed = SleepMath.bedtimeRegularity(facts) {
                valueRow(T("trend.bedtime"), SleepMath.clockLabel(minutesOfDay: bed.eveningMinutes + 18 * 60),
                         detail: facts.count > 1 ? T("trend.spread.short", bed.spread) : nil)
            }
            if let feeling = SleepMath.averageFeeling(facts) {
                valueRow(T("trend.feeling"), Feeling.title(Int(feeling.rounded())), sun: feeling)
            }
            if let sleep = SleepMath.averageDuration(facts) {
                valueRow(T("trend.duration"), SleepMath.durationText(sleep))
                footnote(T("trend.duration.sub", SleepMath.nightsWithDuration(facts)))
            }
        }
    }

    private func valueRow(_ title: String, _ value: String, detail: String? = nil, sun: Double? = nil) -> some View {
        ListRow(title: title, arrow: false) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                if let detail { Text(detail).font(Typo.text(15)).foregroundStyle(Palette.muted) }
                Text(value).font(Typo.text(17, bold: true)).foregroundStyle(Palette.ink)
                if let sun { SunMark(average: sun).accessibilityHidden(true) }
            }
            .monospacedDigit()
        }
        .accessibilityElement(children: .combine)
    }

    private func footnote(_ text: String) -> some View {
        Text(text).font(Typo.text(15)).foregroundStyle(Palette.muted)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Leer: eine blasse Beispielwoche, die auch so heißt, und der Weg zur ersten Nacht.
    private var empty: some View {
        let example = PlusPreview.example(days: 7, step: 1, now: today)
        return VStack(alignment: .leading, spacing: 0) {
            PageTitle(T("trend.empty"), size: 28)
            footnote(T("trend.empty.sub")).padding(.top, 6)
            SunRows(items: SunGroup.items(example), isExample: true)
                .accessibilityHidden(true)
                .padding(.top, 20)
            footnote(T("preview.example")).padding(.top, 16)
            InlineAction { nightButton.padding(.top, 24) }
        }
    }

    // MARK: Vergleich der Abende (Plus)

    /// `shown` steht schon oben; ohne weitere Vergleiche entfällt der Teil dann.
    @ViewBuilder private func comparison(without shown: EveningNote?) -> some View {
        let items = Array(SleepMath.comparisons(facts).filter { $0.note != shown }.prefix(shown == nil ? 3 : 2))
        if shown == nil || !items.isEmpty { comparisonList(items).padding(.top, 34) }
    }

    private func comparisonList(_ items: [SleepMath.NoteComparison]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            PageTitle(T("trend.compare"), size: 21)
            if !hasAccess {
                footnote(T("trend.compare.locked.sub"))
                comparisonPreview
                Button(T("trend.locked.button")) { core.isPaywallPresented = true }.buttonStyle(QuietButtonStyle())
            } else if items.isEmpty {
                footnote(T("trend.compare.empty"))
            } else {
                ForEach(items, id: \.note) { item in
                    VStack(alignment: .leading, spacing: 10) {
                        Text(item.note.title).font(Typo.text(17, bold: true))
                        CompareSuns(item: item)
                        footnote(T("trend.compare.nights", item.nightsWith, item.nightsWithout))
                    }
                    .padding(.vertical, 8)
                    .accessibilityElement(children: .combine)
                }
                footnote(T("trend.compare.note"))
            }
        }
    }

    /// Ein Vergleich ohne Zahlen, damit man sieht, was dort steht.
    @ViewBuilder private var comparisonPreview: some View {
        let preview = PlusPreview.make(usable, days: 30, now: today)
        if let item = preview.comparison {
            VStack(alignment: .leading, spacing: 10) {
                Text(item.note.title).font(Typo.text(17, bold: true))
                CompareSuns(item: item, locked: true)
                if preview.isExample { footnote(T("preview.example")) }
            }
            .padding(.vertical, 6)
            .accessibilityHidden(true)
        }
    }

    // MARK: Gesperrter Zeitraum

    /// Dieselbe Zeichnung wie später: freie Nächte in Sonnenfarbe, ältere grau. Eigene Nächte, sonst ein Beispiel.
    private var lockedPreview: some View {
        let preview = PlusPreview.make(usable, days: range.days, now: today)
        let edge = preview.freeFrom.addingTimeInterval(-12 * 3600)
        let older = preview.facts.filter { $0.bedtime < edge }.count
        return VStack(alignment: .leading, spacing: 0) {
            PageTitle(range == .month ? T("trend.locked.title") : T("trend.locked.title.all"), size: 28)
            footnote(preview.isExample ? T("preview.example") : T("trend.locked.yours", older)).padding(.top, 6)
            suns(preview.facts, paleBefore: edge).padding(.top, 22)
            InlineAction { plusButton.padding(.top, 24) }
        }
    }
}

/// Nächte im Verlauf, die zusammen stehen.
struct SunGroup: Identifiable {
    let id: Int
    /// `nil` = keine Aufteilung.
    let title: String?
    let items: [SunItem]
    /// Mittleres Gefühl als Wort (bei gleichen Wörtern als Zahl).
    var average: String?

    static func items(_ nights: [NightFacts], paleBefore: Date? = nil, calendar: Calendar = .current) -> [SunItem] {
        nights.filter { $0.wakeTime != nil }.sorted { $0.bedtime < $1.bedtime }.map { night in
            let bed = night.bedtime.local(date: .omitted, time: .shortened)
            return SunItem(id: night.bedtime, feeling: Double(night.feeling), label: BedSpan.nightDays(night, calendar: calendar), detail: bed,
                           spoken: Feeling.title(night.feeling) + ", " + bed, day: night.wakeTime ?? night.bedtime,
                           isPale: paleBefore.map { night.bedtime < $0 } ?? false,
                           isLate: !TrendStatement.isEarly(night, calendar: calendar))
        }
    }

    /// Jeder Tag von der ersten bis zur letzten Nacht, auch Tage ohne Eintrag: So springt kein Datum.
    static func days(_ nights: [NightFacts], paleBefore: Date? = nil, calendar: Calendar = .current) -> [SunItem] {
        let own = items(nights, paleBefore: paleBefore, calendar: calendar)
        let byDay = Dictionary(grouping: own) { calendar.startOfDay(for: $0.day) }
        guard var day = byDay.keys.min(), let last = byDay.keys.max() else { return [] }
        var result: [SunItem] = []
        while day <= last {
            result += byDay[day] ?? [SunItem(id: day, feeling: 0, label: "", detail: "", spoken: "", day: day, isMissing: true)]
            guard let next = calendar.date(byAdding: .day, value: 1, to: day) else { break }
            day = calendar.startOfDay(for: next)
        }
        return result
    }

    /// Zwei Gruppen nur, wenn der Vergleich etwas sagt (`TrendStatement.halves`), die bessere zuerst.
    static func make(_ nights: [NightFacts], paleBefore: Date? = nil, calendar: Calendar = .current) -> [SunGroup] {
        guard let halves = TrendStatement.halves(nights, calendar: calendar) else {
            return [SunGroup(id: 0, title: nil, items: items(nights, paleBefore: paleBefore, calendar: calendar))]
        }
        let words = Feeling.contrast(halves.early, halves.late)
        func side(_ isEarly: Bool) -> SunGroup {
            let own = nights.filter { TrendStatement.isEarly($0, calendar: calendar) == isEarly }
            return SunGroup(id: isEarly ? 1 : 2, title: T(isEarly ? "trend.group.early" : "trend.group.late"),
                            items: items(own, paleBefore: paleBefore, calendar: calendar), average: isEarly ? words.0 : words.1)
        }
        return halves.early > halves.late ? [side(true), side(false)] : [side(false), side(true)]
    }
}
