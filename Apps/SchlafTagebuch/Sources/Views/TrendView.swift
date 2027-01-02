import SwiftUI
import SwiftData
import Combine
import PhotoCore

/// Verlauf. 7 Tage: zuerst der Satz aus den eigenen Einträgen mit Beleg und Vorbehalt, darunter groß die Woche als Sonnen im Morgenlicht zum Wählen, darunter
/// eine Zeile zur angetippten Nacht. 30 Tage: der Satz mit zwei großen Durchschnittssonnen, vor und nach Mitternacht; alle Monate: je Monat eine.
/// Dann, mit eigener Überschrift, der Schnitt und der Vergleich der Abende. Mit Plus steht über 30 Tagen und allen Monaten zuerst der Vergleich, den die Bezahlseite verspricht.
struct TrendView: View {
    var onNight: () -> Void = {}
    /// Zum Tagebuch: Dort stehen die Einträge, die hier nicht mitzählen.
    var onDiary: () -> Void = {}
    /// Nacht nachtragen, aus dem leeren Verlauf der neuen Gestaltung.
    var onEdit: (MorningDraft) -> Void = { _ in }

    @Environment(CoreServices.self) private var core
    @Environment(AlarmEngine.self) private var engine
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var marks
    /// Bezugstag der Zeiträume; rückt über Mitternacht und beim Zurückkehren in die App weiter.
    @State private var today = Date.now
    @Query(sort: \Night.bedtime, order: .reverse) private var nights: [Night]
    @State private var range = Range(rawValue: UserDefaults.standard.string(forKey: "shotRange") ?? "") ?? .week
    /// Angetippte Nacht der 7 Tage; ohne Wahl die jüngste.
    @State private var selectedNight: Date?
    @AppStorage(LookVariant.key) private var look = ""
    /// Nur neue Gestaltung: Höhe des Satzes über den Sonnen, Seite gerollt, Sonnen aufgegangen.
    @State private var skyText: CGFloat = 0
    @State private var isScrolled = false
    @State private var isRisen = false
    /// Höhe des Inhalts unter dem Bild im leeren Verlauf.
    @State private var firstGround: CGFloat = 0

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

    /// Nächte mit offener Zeit und Schläfchen zählen nirgends mit.
    private var usable: [NightFacts] { nights.counted.map(\.facts) }

    /// Was im Zeitraum im Tagebuch steht und hier nicht mitzählt.
    static func left(_ nights: [Night], days: Int?, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> (naps: Int, open: Int) {
        let naps = nights.napIDs
        func count(_ some: [Night]) -> Int { select(some.map(\.facts), days: days, now: now, calendar: calendar).count }
        return (count(nights.filter { naps.contains($0.id) }), count(nights.filter { $0.isOpen && !naps.contains($0.id) }))
    }

    /// „Nicht mitgezählt: 5 × Schläfchen“, führt ins Tagebuch.
    @ViewBuilder private var leftRow: some View {
        let left = Self.left(nights, days: range.days, now: today)
        if let text = SleepProtocol.leftText(naps: left.naps, open: left.open) {
            Button(action: onDiary) { ListRow(T("trend.left"), text) }
                .buttonStyle(.plain)
                .accessibilityHint(T("tab.diary"))
        }
    }

    private var facts: [NightFacts] { Self.select(usable, days: range.days, now: today) }

    /// Nächte im Zeitraum, ab Mitternacht vor (days − 1) Tagen: jeder Wochentag höchstens einmal in der 7-Tage-Ansicht.
    static func select(_ nights: [NightFacts], days: Int?, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [NightFacts] {
        let finished = nights.filter { $0.wakeTime != nil }
        guard let days else { return finished }
        let start = calendar.date(byAdding: .day, value: -(days - 1), to: calendar.startOfDay(for: now)) ?? now
        return finished.filter { $0.wakeDay(calendar) >= start }
    }

    var body: some View {
        Group {
            if isBold, range == .week, facts.isEmpty {
                GeometryReader { proxy in firstWeek(proxy) }
            } else if isBold, showsWeekPicture {
                boldPage
            } else if isBold, range == .month, !typeSize.isAccessibilitySize, let month = monthPicture {
                boldMonth(month)
            } else {
                classicPage
            }
        }
        .nachtBackground()
        .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in today = .now }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active { today = .now }
        }
    }

    private var classicPage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                TabHeader(title: T("tab.trend")) {}
                rangeTabs().padding(.top, 12)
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
            .padding(.bottom, Metrics.softEdge(isBig: typeSize.isAccessibilitySize))
        }
        .softBottom()
        .shotScroll()
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if isLocked {
                FixedAction(content: plusButton)
            } else if facts.isEmpty {
                FixedAction(content: nightButton)
            }
        }
        .coversStatusBar()
    }

    private var plusButton: some View {
        Button(T("trend.locked.button")) { core.isPaywallPresented = true }.buttonStyle(MainButtonStyle())
    }

    private var nightButton: some View { Button(T("diary.empty.go"), action: onNight).buttonStyle(MainButtonStyle()) }

    private func rangeTabs(fill: Color = Palette.card) -> some View {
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
        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: range)
        .background(fill, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
    }

    private func tabLabel(_ title: String, on: Bool, locked: Bool) -> some View {
        HStack(spacing: 7) {
            if locked { Image(systemName: "lock.fill").font(.system(size: 12)).foregroundStyle(on ? Palette.onPick : Palette.muted) }
            Text(title).font(Typo.text(16, bold: on)).lineLimit(1).minimumScaleFactor(0.65)
        }
        .foregroundStyle(on ? Palette.onPick : Palette.ink)
        .padding(.horizontal, 6)
        .frame(maxWidth: .infinity, minHeight: 44)
        .background {
            // Die Auswahl gleitet zum neuen Zeitraum.
            if on {
                RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Palette.pick).matchedGeometryEffect(id: "zeitraum", in: marks)
            }
        }
        .contentShape(Rectangle())
    }

    @ViewBuilder private var content: some View {
        let facts = self.facts
        let statement = TrendStatement.make(facts)
        let lead = range != .week && hasAccess ? Self.lead(SleepMath.comparisons(facts)) : nil
        VStack(alignment: .leading, spacing: 0) {
            if let lead { leading(lead).padding(.bottom, 34) }
            if range == .week {
                PageTitle(Self.broken(statement.text), size: 28)
                // Beleg und Vorbehalt gehören zusammen: eine ruhige Stufe unter dem Satz.
                if let proof = Self.proof(facts) { footnote(proof).padding(.top, 10) }
                if let count = statement.compared { footnote(T("trend.say.note", count)).padding(.top, 2) }
                week(facts).padding(.top, 20)
            } else {
                // Unter einem ersten Vergleich nennt der Titel nur noch, worum es geht; das Ergebnis steht an den Sonnen.
                PageTitle(lead != nil && statement.compared != nil ? T("trend.midnight") : Self.broken(statement.text), size: lead == nil ? 28 : 21)
                // Bei 30 Tagen steht das Wort groß an der Sonne, das erklärt die Höhe.
                if range == .all { footnote(T("diary.legend")).padding(.top, 6) }
                suns(facts).padding(.top, range == .all ? 20 : 14)
            }
            if range != .week, let count = statement.compared { footnote(T("trend.say.note", count)).padding(.top, range == .all ? 20 : 12) }
            values(facts).padding(.top, range == .week ? 28 : 36)
            leftRow
            comparison(without: lead?.note)
        }
    }

    /// Der Vergleich, der oben steht: am liebsten einer, der guttat, sonst der deutlichste. Zu kleine Unterschiede sagen nichts.
    /// Eigene Notizen nie: „Medikament: morgens ging es besser“ wäre eine Aussage, die die App nicht machen darf. Sie stehen unten in der Liste.
    static func lead(_ items: [SleepMath.NoteComparison]) -> SleepMath.NoteComparison? {
        let clear = items.filter { !$0.note.isOwn && abs($0.withNote - $0.withoutNote) >= TrendStatement.minimumDifference }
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
            PaywallSuns(item: item, radius: Self.bigSun, with: T("trend.compare.on"), without: T("trend.compare.off"),
                        isAlwaysAbove: true).padding(.top, 14)
            footnote(T("trend.compare.nights", item.nightsWith, item.nightsWithout) + ". " + T("trend.compare.note")).padding(.top, 12)
        }
    }

    private static let bigSun: CGFloat = 64

    /// Der Beleg zum Satz, die bessere Gruppe zuerst.
    @ViewBuilder private func suns(_ facts: [NightFacts]) -> some View {
        if range == .all {
            SunRows(items: Self.monthItems(facts, paleBefore: nil))
        } else {
            let sides = Self.averages(facts)
            if !sides.isEmpty { PaywallSuns(sides: sides, radius: Self.bigSun, isAlwaysAbove: true) }
        }
    }

    /// 7 Tage: derselbe Beleg als eine Zeile, die bessere Gruppe zuerst. Die Sonnen gehören hier den einzelnen Nächten.
    static func proof(_ facts: [NightFacts], calendar: Calendar = TextLanguage.calendar) -> String? {
        let pair = PaywallSuns(sides: averages(facts, calendar: calendar), radius: 0)
        guard !pair.sides.isEmpty else { return nil }
        return zip(pair.sides, pair.words).map { $0.caption + ": " + $1 }.joined(separator: " · ")
    }

    /// Die Woche als großes Bild: jede der sieben Nächte als Sonne auf einem Horizont von Rand zu Rand. Darunter die angetippte Nacht in einer Zeile.
    @ViewBuilder private func week(_ facts: [NightFacts]) -> some View {
        let items = SunGroup.items(facts)
        if let shown = WeekSuns.shown(items, selected: selectedNight) {
            VStack(alignment: .leading, spacing: 0) {
                WeekSuns(items: items, selected: shown.id) { id in
                    withAnimation(reduceMotion ? nil : .easeOut(duration: 0.3)) { selectedNight = id }
                }
                chosen(shown).padding(.top, 12)
            }
        }
    }

    private func chosen(_ shown: SunItem) -> some View {
        let night = Text(T("trend.night", shown.label)).font(Typo.text(15)).foregroundStyle(Palette.muted)
        let word = Text(Feeling.title(Int(shown.feeling.rounded()))).font(Typo.title(26)).foregroundStyle(Palette.ink)
        let bed = Text(T("plan.short.bed") + " " + shown.detail).font(Typo.text(17)).monospacedDigit().foregroundStyle(Palette.ink)
        return ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                night.fixedSize()
                word.fixedSize()
                Spacer(minLength: 8)
                bed.fixedSize()
            }
            VStack(alignment: .leading, spacing: 2) {
                night
                word
                bed
            }
            .fixedSize(horizontal: false, vertical: true)
            .padding(.vertical, 8)
        }
        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
        // Jede Sonne der Woche liest beides schon vor.
        .accessibilityHidden(true)
    }

    /// Vier ganze Wochen.
    static let weekDays = 28

    /// 30 Tage gesperrt: je Woche eine große Sonne, die älteste zuerst. Jede umfasst genau sieben Tage, die jüngste endet heute und zeigt
    /// die freien sieben. Ältere Nächte als vier Wochen bleiben weg.
    static func weekItems(_ facts: [NightFacts], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [SunItem] {
        let today = calendar.startOfDay(for: now)
        var weeks: [Int: [NightFacts]] = [:]
        for night in select(facts, days: weekDays, now: now, calendar: calendar) {
            let back = calendar.dateComponents([.day], from: night.wakeDay(calendar), to: today).day ?? 0
            weeks[max(0, back) / 7, default: []].append(night)
        }
        return weeks.keys.sorted(by: >).compactMap { week -> SunItem? in
            guard let average = SleepMath.averageFeeling(weeks[week] ?? []) else { return nil }
            guard let first = calendar.date(byAdding: .day, value: -(week * 7 + 6), to: today),
                  let last = calendar.date(byAdding: .day, value: -week * 7, to: today) else { return nil }
            let word = Feeling.title(Int(average.rounded()))
            return SunItem(id: first, feeling: average, label: days(first, last, calendar: calendar), detail: "", spoken: word, day: last,
                           isPale: week > 0)
        }
    }

    /// „20.–26. Dez.“ in der gewählten Sprache.
    private static func days(_ first: Date, _ last: Date, calendar: Calendar) -> String {
        let format = DateIntervalFormatter()
        var locale = AppSprache.locale
        if calendar.identifier != .gregorian {
            // Die Region brächte sonst ihren eigenen Kalender mit.
            var parts = Locale.Components(locale: locale)
            parts.calendar = .gregorian
            locale = Locale(components: parts)
        }
        format.locale = locale
        format.calendar = AppSprache.calendar(device: calendar)
        format.timeZone = calendar.timeZone
        format.dateTemplate = "dMMM"
        return format.string(from: first, to: last)
    }

    /// Durchschnitt nach Abenden vor und nach Mitternacht, die bessere Gruppe zuerst. Sagt der Unterschied nichts, ein Schnitt für alle;
    /// ohne ein einziges Gefühl keiner.
    static func averages(_ facts: [NightFacts], calendar: Calendar = TextLanguage.calendar) -> [PaywallSuns.Side] {
        if let halves = TrendStatement.halves(facts, calendar: calendar) {
            let early = PaywallSuns.Side(average: halves.early, caption: T("trend.group.early"))
            let late = PaywallSuns.Side(average: halves.late, caption: T("trend.group.late"))
            return halves.early > halves.late ? [early, late] : [late, early]
        }
        return SleepMath.averageFeeling(facts).map { [PaywallSuns.Side(average: $0, caption: T("trend.feeling"))] } ?? []
    }

    static func monthItems(_ facts: [NightFacts], paleBefore: Date?) -> [SunItem] {
        BedSpan.months(facts).map { month in
            var item = month.item
            item.isPale = paleBefore != nil && !month.isLast
            return item
        }
    }

    private func values(_ facts: [NightFacts]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            // Trennt den Schnitt von der einzelnen Nacht darüber.
            if range != .all { PageTitle(T("trend.mean", range.title), size: 20).padding(.bottom, 4) }
            // Die Monatssonnen zeigen nicht, was die Überschrift sagt: Hier steht der Beleg.
            if range == .all {
                ForEach(SunGroup.make(facts)) { group in
                    if let title = group.title, let word = group.average { valueRow(title, word) }
                }
            }
            averageNight(facts)
            if let sleep = SleepMath.averageDuration(facts) {
                valueRow(T("trend.duration"), SleepMath.durationText(sleep)).padding(.top, 14)
                footnote(T("trend.duration.sub", SleepMath.nightsWithDuration(facts)))
            }
        }
    }

    /// Zeit im Bett, Zubettgehzeit und Gefühl als eine gezeichnete Nacht. Bei 7 und 30 Tagen steht sie unter der Leiste
    /// angeschnitten, bei sehr großer Schrift ist sie zu breit: dann als Zeilen. Das Gefühl steht bei 7 und 30 Tagen schon darüber.
    @ViewBuilder private func averageNight(_ facts: [NightFacts]) -> some View {
        let length = SleepMath.averageInBed(facts).map { SleepMath.durationText($0) }
        let regular = SleepMath.bedtimeRegularity(facts)
        let bed = regular.map { SleepMath.clockLabel(minutesOfDay: $0.eveningMinutes + 18 * 60) }
        let spread = facts.count > 1 ? regular.map { T("trend.spread.short", $0.spread) } : nil
        let feeling = SleepMath.averageFeeling(facts)
        if range == .all, !typeSize.isAccessibilitySize, let length, let bed {
            AverageNight(bed: bed, spread: spread, length: length, feeling: feeling)
                .padding(.top, 24)
        } else {
            if let length { valueRow(T(range == .all ? "trend.inbed" : "trend.inbed.short"), length, line: range == .all) }
            if let bed { valueRow(T("trend.bedtime"), bed, detail: spread) }
            if range == .all, let feeling { valueRow(T("trend.feeling"), Feeling.title(Int(feeling.rounded())), sun: feeling.rounded()) }
        }
    }

    private func valueRow(_ title: String, _ value: String, detail: String? = nil, sun: Double? = nil, line: Bool = true) -> some View {
        ListRow(title: title, arrow: false, line: line) {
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

    /// Leer: eine graue Woche zeigt, was hier stehen wird, und heißt auch Beispiel.
    private var empty: some View {
        let example = SunGroup.items(PlusPreview.example(days: 7, step: 1, now: today), paleBefore: .distantFuture)
        return VStack(alignment: .leading, spacing: 0) {
            PageTitle(T("trend.empty"), size: 28)
            footnote(T("trend.empty.sub")).padding(.top, 6)
            leftRow.padding(.top, 14)
            // Vor den Sonnen, sonst liest man „Gut“ und „Okay“ zuerst als eigene Nächte.
            Text(T("preview.example")).font(Typo.text(17, bold: true)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 32)
            SunRows(items: example)
                .accessibilityHidden(true)
                .padding(.top, 14)
            InlineAction { nightButton.padding(.top, 24) }
        }
    }

    // MARK: Vergleich der Abende (Plus)

    /// Die deutlichsten Vergleiche, dazu alle eigenen Notizen: Wer eine anlegt, will sie hier sehen.
    static func listed(_ items: [SleepMath.NoteComparison], without shown: EveningNote?) -> [SleepMath.NoteComparison] {
        let rest = items.filter { $0.note != shown }
        let count = shown == nil ? 3 : 2
        return Array(rest.prefix(count)) + rest.dropFirst(count).filter(\.note.isOwn)
    }

    /// `shown` steht schon oben; ohne weitere Vergleiche entfällt der Teil dann.
    @ViewBuilder private func comparison(without shown: EveningNote?) -> some View {
        let items = Self.listed(SleepMath.comparisons(facts), without: shown)
        if shown == nil || !items.isEmpty { comparisonList(items).padding(.top, 34) }
    }

    private func comparisonList(_ items: [SleepMath.NoteComparison]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            PageTitle(T("trend.compare"), size: 21)
            // Neue Gestaltung: Wartezeit und Tintono Plus stehen hier, wo der Vergleich angeboten wird, nicht im Tagebuch.
            if isBold, let wait = comparisonWait { footnote(wait) }
            if !hasAccess {
                if isBold {
                    boldPreview
                } else {
                    footnote(T("trend.compare.locked.sub"))
                    comparisonPreview
                }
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

    /// Frühestens in so vielen Nächten; `nil`, sobald genug bewertet sind.
    private var comparisonWait: String? {
        let left: Int = SleepMath.nightsUntilComparison(usable)
        return left > 0 ? DiaryView.waitText(left) : nil
    }

    /// Ein Vergleich ohne Zahlen, damit man sieht, was dort steht.
    @ViewBuilder private var comparisonPreview: some View {
        let preview = PlusPreview.make(usable, days: 30, now: today)
        if let item = preview.comparison {
            VStack(alignment: .leading, spacing: 10) {
                if preview.isExample { footnote(T("preview.example")) }
                Text(item.note.title).font(Typo.text(17, bold: true))
                CompareSuns(item: item, locked: true)
            }
            .padding(.vertical, 6)
            .accessibilityHidden(true)
        }
    }

    /// Neue Gestaltung: ein Vergleich aus den eigenen Nächten, ganz lesbar mit Wort und Zahl der Nächte; die übrigen gehören zu Tintono Plus.
    /// Fehlen eigene Nächte, ein Beispiel, das auch so heißt.
    @ViewBuilder private var boldPreview: some View {
        let preview = PlusPreview.make(usable, days: 30, now: today)
        let item = Self.previewed(SleepMath.comparisons(preview.facts))
        footnote(T(item == nil || preview.isExample ? "trend.compare.locked.sub" : "trend.compare.first"))
        if let item {
            VStack(alignment: .leading, spacing: 10) {
                if preview.isExample { footnote(T("preview.example")) }
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.note.title).font(Typo.text(17, bold: true)).foregroundStyle(Palette.ink)
                    footnote(T("trend.feeling"))
                }
                CompareSuns(item: item)
                footnote(T("trend.compare.nights", item.nightsWith, item.nightsWithout) + ". " + T("trend.compare.note"))
            }
            .padding(.vertical, 6)
            .accessibilityElement(children: .combine)
        }
    }

    /// Der deutlichste Vergleich, nie eine eigene Notiz (siehe `lead`).
    static func previewed(_ items: [SleepMath.NoteComparison]) -> SleepMath.NoteComparison? { items.first { !$0.note.isOwn } }

    // MARK: Gesperrter Zeitraum

    /// Was schon da ist: die eigenen Wochen (30 Tage) oder Monate (alle), freie in Sonnenfarbe, ältere grau. Ohne genug eigene Nächte ein
    /// Beispiel.
    private var lockedPreview: some View {
        let preview = PlusPreview.make(usable, days: range.days, now: today)
        let edge = preview.freeFrom.addingTimeInterval(-12 * 3600)
        // Gezählt wird nur, was auch in den Sonnen steckt.
        let shown = range == .month ? Self.select(preview.facts, days: Self.weekDays, now: today) : preview.facts
        let older = shown.filter { $0.bedtime < edge }.count
        return VStack(alignment: .leading, spacing: 0) {
            PageTitle(range == .month ? T("trend.locked.title") : T("trend.locked.title.all"), size: 28)
            footnote(preview.isExample ? T("preview.example") : T(range == .month ? "trend.locked.weeks" : "trend.locked.yours", older))
                .padding(.top, 6)
            Group {
                if range == .month {
                    SunRows(items: Self.weekItems(shown, now: today), isWide: true)
                } else {
                    SunRows(items: Self.monthItems(preview.facts, paleBefore: edge))
                }
            }
            .padding(.top, 22)
            InlineAction { plusButton.padding(.top, 24) }
        }
    }
}

// MARK: Neue Gestaltung

/// Die Woche als randloses Bild: der Satz am Himmel, darunter die Nächte als aufgehende Sonnen über dem Tal, nach der Bettzeit geordnet.
/// Ganz oben stehen die Zeiträume, direkt unter dem Bild die gewählte Nacht; der Schnitt der Woche ragt schon ins erste Bild. 30 Tage stehen im selben Bild mit den großen
/// Durchschnittssonnen, gesperrt mit je einer Sonne pro Woche. Alle Monate, leere Seite und sehr große Schrift zeigen die bisherige Ansicht.
extension TrendView {
    private var isBold: Bool { LookVariant.make(look) == .bold }

    private var showsWeekPicture: Bool {
        range == .week && !typeSize.isAccessibilitySize && facts.contains { Feeling.range.contains($0.feeling) }
    }

    private var boldPage: some View {
        GeometryReader { proxy in boldWeek(proxy) }
    }

    private func boldWeek(_ proxy: GeometryProxy) -> some View {
        let facts = self.facts
        let nights = DawnWeek.order(facts)
        let statement = TrendStatement.make(facts)
        let width = proxy.size.width, top = proxy.safeAreaInsets.top
        let plan = DawnWeek.make(width: width, height: proxy.size.height, text: skyText, count: nights.count)
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                skyHead { skyTitle(facts, statement: statement, size: min(32, width * 0.076)) }
                    .readsHeight($skyText)
                    .frame(height: plan.horizon, alignment: .top)
                groups(nights, plan: plan, width: width)
                    .padding(.top, plan.captionTop)
                VStack(alignment: .leading, spacing: 0) {
                    // Direkt unter ihren Sonnen: Zwischen der gewählten Nacht und ihrem Ergebnis steht nichts.
                    if let shown = chosenNight(facts) { chosen(shown).padding(.top, plan.isCompact ? 6 : 10) }
                    values(facts).padding(.top, plan.valuesGap)
                    if statement.compared != nil, let proof = Self.proof(facts) { footnote(proof).padding(.top, 8) }
                    leftRow
                    comparison(without: nil)
                }
                .padding(.horizontal, Metrics.side)
                .padding(.bottom, Metrics.softEdge(isBig: false))
            }
            .overlay(alignment: .topLeading) { levels(nights, plan: plan, width: width) }
            .overlay(alignment: .topLeading) { columns(nights, plan: plan) }
            .skyPicture(top: top) { weekPicture(nights, plan: plan, width: width, top: top) }
            .tracksScroll($isScrolled)
        }
        .coordinateSpace(name: SkyPage.space)
        .softBottom()
        .shotScroll()
        // Kurz zu sehen: Unter dem Bild geht es weiter.
        .scrollIndicatorsFlash(onAppear: true)
        .modifier(SkyPage(isScrolled: isScrolled))
        .onAppear {
            // Die eine Bewegung der Seite: Beim Öffnen gehen die Sonnen auf.
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.9)) { isRisen = true }
        }
    }

    /// Oben immer zuerst der Zeitraum, dann der Satz dazu.
    private func skyHead<Title: View>(@ViewBuilder _ title: () -> Title) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            rangeTabs(fill: Palette.skyButton)
                .padding(.horizontal, Metrics.side)
                .padding(.top, 4)
                .padding(.bottom, 12)
            title()
        }
    }

    private func skyTitle(_ facts: [NightFacts], statement: TrendStatement, size: CGFloat) -> some View {
        let note: String? = statement.compared.map { T("trend.say.note", $0) } ?? Self.proof(facts)
        return skyTitle(Self.broken(statement.text), note: note, size: size)
    }

    private func skyTitle(_ title: String, note: String?, size: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            PageTitle(title, size: size)
            if let note {
                Text(note).font(Typo.text(15)).foregroundStyle(Palette.onSky)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Metrics.side)
        .padding(.top, 4)
    }

    private func weekPicture(_ nights: [DawnWeek.Night], plan: DawnWeek, width: CGFloat, top: CGFloat) -> some View {
        let horizon: CGFloat = top + plan.horizon
        // Ohne Angabe zum Morgen bleibt der Platz leer.
        let rated: [Int] = nights.indices.filter { nights[$0].feeling > 0 }
        let centers: [CGPoint] = nights.indices.map { index -> CGPoint in
            let lift: CGFloat = isRisen ? plan.lift(nights[index].feeling) : -plan.radius * 1.3
            return CGPoint(x: plan.x(index), y: horizon - lift)
        }
        let guides: [DawnWeek.Guide] = plan.guides(scale(nights, plan: plan, width: width), width: width)
        let middle: CGFloat? = plan.middle(nights)
        return DawnPicture(width: width, horizon: horizon, fadeStart: plan.fade.start, fadeLength: plan.fade.length) {
            weekGuides(guides, horizon: horizon)
            weekSuns(rated, centers: centers, radius: plan.radius, horizon: horizon)
            if let middle { weekMiddle(middle, plan: plan, horizon: horizon) }
        }
    }

    private func weekGuides(_ guides: [DawnWeek.Guide], horizon: CGFloat) -> some View {
        ForEach(guides) { guide in
            let length: CGFloat = max(0, guide.end - guide.start)
            let center: CGFloat = (guide.start + guide.end) / 2
            Rectangle().fill(Palette.skyWord.opacity(0.22))
                .frame(width: length, height: 1)
                .position(x: center, y: horizon - guide.lift)
        }
    }

    /// Erst alle Lichtsäulen, dann die Sonnen davor.
    @ViewBuilder private func weekSuns(_ rated: [Int], centers: [CGPoint], radius: CGFloat, horizon: CGFloat) -> some View {
        ForEach(rated, id: \.self) { index in
            DawnBeam(x: centers[index].x, top: centers[index].y, bottom: horizon + 30, width: radius * 1.44)
        }
        ForEach(rated, id: \.self) { index in
            DawnSun(center: centers[index], radius: radius, glow: 0.45)
        }
    }

    /// Trennt die Nächte vor und nach Mitternacht.
    private func weekMiddle(_ middle: CGFloat, plan: DawnWeek, horizon: CGFloat) -> some View {
        let height: CGFloat = plan.lift(4) + plan.radius
        return Rectangle().fill(Palette.ink.opacity(0.28))
            .frame(width: 1, height: height)
            .position(x: middle, y: horizon - height / 2)
    }

    private func scale(_ nights: [DawnWeek.Night], plan: DawnWeek, width: CGFloat) -> [DawnWeek.Level] {
        plan.scale(nights.map(\.feeling), width: width) { Feeling.title($0) }
    }

    /// Die Skala: jede Stufe, die in der Woche vorkommt, mit ihrem Wort, alle in derselben Farbe.
    private func levels(_ nights: [DawnWeek.Night], plan: DawnWeek, width: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(scale(nights, plan: plan, width: width)) { level in
                Text(Feeling.title(level.feeling)).font(Typo.scaled(15, weight: .semibold, limit: 18))
                    .foregroundStyle(Palette.skyWord)
                    .lineLimit(1).minimumScaleFactor(0.8)
                    .padding(.horizontal, 6)
                    .frame(width: level.width, height: DawnWeek.Level.height)
                    .background { SkyWordPlate() }
                    .position(x: level.x, y: plan.horizon - level.lift)
            }
        }
        .frame(width: width, height: plan.horizon, alignment: .topLeading)
        .environment(\.layoutDirection, .leftToRight)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Je Nacht eine Spalte von der höchsten Sonne bis zur Bettzeit, ganz antippbar.
    private func columns(_ nights: [DawnWeek.Night], plan: DawnWeek) -> some View {
        let sky: CGFloat = plan.lift(5) + plan.radius
        let chosenID: Date? = chosenNight(facts)?.id
        let left: CGFloat = plan.first - plan.step / 2
        return HStack(spacing: 0) {
            ForEach(nights) { night in
                column(night, on: night.id == chosenID, plan: plan, sky: sky)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .offset(x: left, y: plan.horizon - sky)
    }

    private func column(_ night: DawnWeek.Night, on: Bool, plan: DawnWeek, sky: CGFloat) -> some View {
        let height: CGFloat = sky + plan.timeTop + DawnWeek.timeHeight
        let traits: AccessibilityTraits = on ? [.isButton, .isSelected] : .isButton
        return Button { choose(night.id) } label: {
            columnTime(night, on: on)
                .frame(width: plan.step, height: height, alignment: .bottom)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(columnLabel(night))
        .accessibilityAddTraits(traits)
        .accessibilityAction { choose(night.id) }
    }

    /// Die Bettzeit unter der Sonne, gewählt als dunkle Pille.
    private func columnTime(_ night: DawnWeek.Night, on: Bool) -> some View {
        let weight: UIFont.Weight = on || night.isEarly ? .semibold : .regular
        let ink: Color = on ? Palette.onPick : Palette.ink
        let fill: Color = on ? Palette.pick : Color.clear
        return Text(night.item.detail)
            .font(Typo.scaled(14, weight: weight, limit: 17)).monospacedDigit()
            .foregroundStyle(ink)
            .lineLimit(1).minimumScaleFactor(0.6)
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity, minHeight: DawnWeek.timeHeight, maxHeight: DawnWeek.timeHeight)
            .background(fill, in: Capsule())
            .padding(.horizontal, 1)
    }

    private func columnLabel(_ night: DawnWeek.Night) -> String {
        let date: String = night.item.day.local(.dateTime.day().month(.wide))
        return [night.item.label, date, night.item.spoken].joined(separator: ", ")
    }

    private func choose(_ id: Date) {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { selectedNight = id }
    }

    /// Die angetippte Nacht, sonst wie bisher die jüngste.
    private func chosenNight(_ facts: [NightFacts]) -> SunItem? { WeekSuns.shown(SunGroup.items(facts), selected: selectedNight) }

    /// „Vor Mitternacht“ und „Nach Mitternacht“, jedes unter seinen Nächten.
    @ViewBuilder private func groups(_ nights: [DawnWeek.Night], plan: DawnWeek, width: CGFloat) -> some View {
        Group {
            if let middle = plan.middle(nights) {
                // Auch unter einer einzelnen Nacht am Rand braucht das Wort Platz.
                let left = min(max(middle, 124), width - 124)
                HStack(spacing: 0) {
                    groupTitle(isEarly: true).frame(width: left)
                    groupTitle(isEarly: false).frame(width: width - left)
                }
            } else {
                groupTitle(isEarly: nights.first?.isEarly == true).frame(maxWidth: .infinity)
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .accessibilityHidden(true)
    }

    /// Sagt auch, was die Uhrzeiten darüber sind: „Ins Bett vor Mitternacht“. Unter wenigen Nächten bleibt nur „Nach Mitternacht“.
    private func groupTitle(isEarly: Bool) -> some View {
        ViewThatFits(in: .horizontal) {
            Text(T(isEarly ? "trend.group.early.bed" : "trend.group.late.bed"))
            Text(T(isEarly ? "trend.group.early" : "trend.group.late")).minimumScaleFactor(0.7)
        }
        .font(Typo.scaled(15, weight: .regular, limit: 19)).foregroundStyle(Palette.muted)
        .lineLimit(1)
        .padding(.horizontal, 6)
    }
}

// MARK: Neue Gestaltung, noch keine Nacht

/// Dasselbe Bild wie mit Einträgen, die sieben Plätze noch leer. Darunter die drei Schritte zur ersten Sonne. Nichts Erfundenes, keine Beispielnächte.
/// Steht älteres im Tagebuch oder zählt etwas nicht mit, sagt der Titel nur, dass in diesem Zeitraum nichts ist.
extension TrendView {
    private func firstWeek(_ proxy: GeometryProxy) -> some View {
        let size = proxy.size, top = proxy.safeAreaInsets.top
        let isBig = typeSize.isAccessibilitySize
        let first = FirstWeek.make(hasNights: nights.contains { $0.wakeTime != nil }, now: ShotClock.now())
        let ground: CGFloat = firstGround > 0 ? firstGround : 336
        let plan = DawnFirst.make(size: size, text: skyText, ground: ground)
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                skyHead { skyTitle(first.title, note: T("diary.legend"), size: min(32, size.width * 0.076)) }
                    .readsHeight($skyText)
                    .frame(height: plan.horizon, alignment: .top)
                VStack(alignment: .leading, spacing: 0) {
                    firstDays(first, plan: plan, width: size.width)
                    VStack(alignment: .leading, spacing: 0) {
                        firstSteps(first, plan: plan).padding(.top, plan.isCompact ? 8 : 22)
                        leftRow
                        Button(T("diary.empty.go"), action: onNight)
                            .buttonStyle(MainButtonStyle(height: plan.isCompact ? 52 : 56))
                            .padding(.top, 20)
                        Button(T("diary.add")) { onEdit(.missed(existing: nights.filter { $0.wakeTime != nil }.mainDays())) }
                            .buttonStyle(TextButtonStyle())
                            .padding(.top, isBig ? 10 : 2)
                    }
                    .padding(.horizontal, Metrics.side)
                }
                .readsHeight($firstGround)
                .padding(.top, plan.hill)
                .padding(.bottom, isBig ? Metrics.softEdge(isBig: true) : DawnFirst.bottom)
            }
            .skyPicture(top: top) { firstPicture(plan, width: size.width, top: top) }
            .tracksScroll($isScrolled)
        }
        .coordinateSpace(name: SkyPage.space)
        .softBottom(onlyBig: true)
        .shotScroll()
        .scrollBounceBehavior(.basedOnSize)
        .modifier(SkyPage(isScrolled: isScrolled))
    }

    /// Sieben leere Plätze, der nächste größer und kräftiger.
    private func firstPicture(_ plan: DawnFirst, width: CGFloat, top: CGFloat) -> some View {
        let horizon: CGFloat = top + plan.horizon
        let start: CGFloat = plan.hill * 0.32
        let length: CGFloat = plan.hill - start - 4
        return DawnPicture(width: width, horizon: horizon, fadeStart: start, fadeLength: length) {
            ForEach(0..<7, id: \.self) { index in
                let radius: CGFloat = index == 0 ? plan.next : plan.rest
                DashedSun(radius: radius, ink: index == 0 ? Palette.ink : Palette.skyIdle, line: index == 0 ? 2.4 : 1.6)
                    .position(x: plan.x(index), y: horizon - plan.lift)
            }
        }
    }

    private func firstDays(_ first: FirstWeek, plan: DawnFirst, width: CGFloat) -> some View {
        HStack(spacing: 0) {
            ForEach(first.days.indices, id: \.self) { index in
                Text(first.days[index].local(.dateTime.weekday(.abbreviated)))
                    .font(Typo.scaled(15, weight: index == 0 ? .semibold : .regular, limit: 19))
                    .foregroundStyle(index == 0 ? Palette.ink : Palette.muted)
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .frame(width: plan.step)
            }
        }
        .frame(width: width)
        .environment(\.layoutDirection, .leftToRight)
        // Leere Plätze sagen vorgelesen nichts; der Titel sagt es.
        .accessibilityHidden(true)
    }

    private func firstSteps(_ first: FirstWeek, plan: DawnFirst) -> some View {
        let isSet: Bool = engine.isSet
        return VStack(alignment: .leading, spacing: 0) {
            ForEach(first.steps.indices, id: \.self) { index in
                let isDone: Bool = index == 0 && isSet
                FirstStep(number: index + 1, text: isDone ? "*" + T("night.set") + "*" : first.steps[index], isDone: isDone, isCompact: plan.isCompact)
            }
        }
    }
}

/// Ein Schritt mit Nummer; erledigt trägt er den Haken.
private struct FirstStep: View {
    let number: Int
    let text: String
    let isDone: Bool
    let isCompact: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let isBig: Bool = typeSize.isAccessibilitySize
        let mark: CGFloat = isBig ? 40 : 30
        HStack(spacing: 14) {
            if isDone {
                StateCircle(on: true, size: mark)
            } else {
                Text("\(number)").font(Typo.scaled(16, weight: .semibold, limit: 24)).foregroundStyle(Palette.ink)
                    .frame(width: mark, height: mark)
                    .background(Palette.card, in: Circle())
            }
            FirstWeek.styled(text, size: isCompact ? 16 : 17)
                .foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.vertical, isBig ? 8 : 4)
        .frame(maxWidth: .infinity, minHeight: isCompact ? 42 : 56, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

// MARK: Neue Gestaltung, 30 Tage

/// Was im Bild der 30 Tage steht.
struct MonthPicture {
    let title: String
    let note: String?
    let suns: [DawnMonth.Sun]
    /// Der Vergleich, der schon im Bild steht.
    var lead: SleepMath.NoteComparison?
    var best: Double { Self.best(suns) }

    /// Höchste Sonne im Bild.
    static func best(_ suns: [DawnMonth.Sun]) -> Double { suns.map(\.height).max() ?? 5 }

    /// Eine oder zwei Durchschnittssonnen, mit denselben Wörtern und Höhen wie in der bisherigen Ansicht.
    @MainActor static func suns(_ pair: PaywallSuns) -> [DawnMonth.Sun] {
        let words = pair.words, heights = pair.heights
        return pair.sides.indices.map { index -> DawnMonth.Sun in
            DawnMonth.Sun(id: index, height: heights[index], word: words[index], caption: pair.sides[index].caption)
        }
    }

    /// Je Woche eine Sonne, ältere grau.
    static func suns(_ weeks: [SunItem]) -> [DawnMonth.Sun] {
        weeks.enumerated().map { index, week -> DawnMonth.Sun in
            DawnMonth.Sun(id: index, height: week.feeling.rounded(), word: week.spoken, caption: week.label, isPale: week.isPale)
        }
    }
}

extension TrendView {
    /// `nil` = nichts zu zeigen, dann steht die bisherige Seite da.
    private var monthPicture: MonthPicture? {
        let picture = isLocked ? lockedMonth : openMonth
        return picture.suns.isEmpty ? nil : picture
    }

    private var openMonth: MonthPicture {
        let facts = self.facts
        if let lead = Self.lead(SleepMath.comparisons(facts)) {
            let title = T(lead.withNote > lead.withoutNote ? "trend.note.better" : "trend.note.worse", lead.note.title)
            let note = T("trend.compare.nights", lead.nightsWith, lead.nightsWithout) + ". " + T("trend.compare.note")
            let pair = PaywallSuns(item: lead, radius: 0, with: T("trend.compare.on"), without: T("trend.compare.off"))
            return MonthPicture(title: Self.broken(title), note: note, suns: MonthPicture.suns(pair), lead: lead)
        }
        let statement = TrendStatement.make(facts)
        let note: String? = statement.compared.map { T("trend.say.note", $0) }
        let pair = PaywallSuns(sides: Self.averages(facts), radius: 0)
        return MonthPicture(title: Self.broken(statement.text), note: note, suns: MonthPicture.suns(pair))
    }

    private var lockedMonth: MonthPicture {
        let preview = PlusPreview.make(usable, days: 30, now: today)
        let edge = preview.freeFrom.addingTimeInterval(-12 * 3600)
        let shown = Self.select(preview.facts, days: Self.weekDays, now: today)
        let older = shown.filter { $0.bedtime < edge }.count
        let note = preview.isExample ? T("preview.example") : T("trend.locked.weeks", older)
        return MonthPicture(title: T("trend.locked.title"), note: note, suns: MonthPicture.suns(Self.weekItems(shown, now: today)))
    }

    private func boldMonth(_ month: MonthPicture) -> some View {
        GeometryReader { proxy in monthPage(month, proxy: proxy) }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if isLocked { FixedAction(content: plusButton) }
            }
    }

    private func monthPage(_ month: MonthPicture, proxy: GeometryProxy) -> some View {
        let width = proxy.size.width, top = proxy.safeAreaInsets.top
        let plan = DawnMonth.make(width: width, height: proxy.size.height, text: skyText, count: month.suns.count,
                                  best: month.best, isLocked: isLocked)
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                skyHead { skyTitle(month.title, note: month.note, size: min(32, width * 0.076)) }
                    .readsHeight($skyText)
                    .frame(height: plan.horizon, alignment: .top)
                monthCaptions(month.suns, plan: plan, width: width)
                    .padding(.top, plan.caption)
                VStack(alignment: .leading, spacing: 0) {
                    if !isLocked {
                        monthRest(lead: month.lead, width: width)
                    } else if !plan.isCompact {
                        lockedRows.padding(.top, 14)
                    }
                }
                .padding(.horizontal, Metrics.side)
                .padding(.bottom, Metrics.softEdge(isBig: false))
            }
            .overlay(alignment: .topLeading) { monthWords(month.suns, plan: plan, width: width) }
            .skyPicture(top: top) { monthSky(month.suns, plan: plan, width: width, top: top) }
            .tracksScroll($isScrolled)
        }
        .coordinateSpace(name: SkyPage.space)
        .softBottom()
        .shotScroll()
        .modifier(SkyPage(isScrolled: isScrolled))
        .onAppear {
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.9)) { isRisen = true }
        }
    }

    /// Unter dem Bild dasselbe wie in der bisherigen Ansicht. Steht oben ein Vergleich, folgt hier zuerst die Zeit des Zubettgehens.
    @ViewBuilder private func monthRest(lead: SleepMath.NoteComparison?, width: CGFloat) -> some View {
        let facts = self.facts
        let statement = TrendStatement.make(facts)
        if lead != nil {
            PageTitle(statement.compared != nil ? T("trend.midnight") : Self.broken(statement.text), size: 21).padding(.top, 28)
            monthBand(facts, width: width)
            if let count = statement.compared { footnote(T("trend.say.note", count)).padding(.top, 12) }
        }
        values(facts).padding(.top, lead == nil ? 22 : 36)
        leftRow
        comparison(without: lead?.note)
    }

    /// Vor und nach Mitternacht im selben Tal wie das Bild oben, von Rand zu Rand; oben läuft der Himmel in den Grund aus.
    @ViewBuilder private func monthBand(_ facts: [NightFacts], width: CGFloat) -> some View {
        let suns = MonthPicture.suns(PaywallSuns(sides: Self.averages(facts), radius: 0))
        if !suns.isEmpty {
            let plan = DawnMonth.band(width: width, count: suns.count, best: MonthPicture.best(suns))
            monthCaptions(suns, plan: plan, width: width)
                .padding(.top, plan.horizon + plan.caption)
                .overlay(alignment: .topLeading) { monthWords(suns, plan: plan, width: width) }
                .background(alignment: .topLeading) {
                    monthSky(suns, plan: plan, width: width, top: 0)
                        .mask {
                            LinearGradient(stops: [.init(color: .clear, location: 0), .init(color: .black, location: 0.24)],
                                           startPoint: .top, endPoint: .bottom)
                        }
                }
                .padding(.horizontal, -Metrics.side)
        }
    }

    /// Gesperrt: was dazukommt. Der Knopf dafür steht fest darunter.
    private var lockedRows: some View {
        VStack(alignment: .leading, spacing: 0) {
            ListRow(T("paywall.b.history"), height: 48, arrow: false, line: false)
            ListRow(T("paywall.b.pdf"), height: 48, arrow: false)
        }
    }

    private func monthSky(_ suns: [DawnMonth.Sun], plan: DawnMonth, width: CGFloat, top: CGFloat) -> some View {
        let horizon = top + plan.horizon
        func center(_ sun: DawnMonth.Sun) -> CGPoint {
            let lift = isRisen ? plan.lift(sun) : -plan.radius * 1.3
            return CGPoint(x: plan.centers[sun.id], y: horizon - lift)
        }
        return DawnPicture(width: width, horizon: horizon, fadeStart: plan.fade.start, fadeLength: plan.fade.length) {
            ForEach(suns) { sun in
                DawnSun(center: center(sun), radius: plan.radius, glow: 0.45)
                    // Wie bisher: Grau sind die älteren Wochen.
                    .saturation(sun.isPale ? 0 : 1)
                    .opacity(sun.isPale ? 0.7 : 1)
            }
        }
    }

    /// Das Wort über jeder Sonne, alle in derselben Farbe.
    private func monthWords(_ suns: [DawnMonth.Sun], plan: DawnMonth, width: CGFloat) -> some View {
        let isWide = suns.count < 3
        let size: CGFloat = isWide ? 22 : 16, limit: CGFloat = isWide ? 25 : 19, inset: CGFloat = isWide ? 12 : 7
        return ZStack(alignment: .topLeading) {
            ForEach(suns) { sun in
                Text(sun.word).font(Typo.scaled(size, weight: .semibold, limit: limit))
                    .foregroundStyle(Palette.skyWord)
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .padding(.horizontal, inset)
                    .frame(height: DawnMonth.word - 2)
                    .background { SkyWordPlate() }
                    .frame(width: plan.share, height: DawnMonth.word)
                    .position(x: plan.centers[sun.id], y: plan.horizon - plan.wordLift(sun))
            }
        }
        .frame(width: width, height: plan.horizon, alignment: .topLeading)
        .environment(\.layoutDirection, .leftToRight)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    /// Jede Unterschrift mittig unter ihrer Sonne; VoiceOver liest das Wort dazu.
    private func monthCaptions(_ suns: [DawnMonth.Sun], plan: DawnMonth, width: CGFloat) -> some View {
        let isWide = suns.count < 3
        let size: CGFloat = isWide ? 16 : 14, limit: CGFloat = isWide ? 20 : 17
        let weight: UIFont.Weight = isWide ? .semibold : .regular
        let ink: Color = isWide ? Palette.ink : Palette.muted
        return ZStack(alignment: .topLeading) {
            ForEach(suns) { sun in
                Text(sun.caption).font(Typo.scaled(size, weight: weight, limit: limit))
                    .foregroundStyle(ink)
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .padding(.horizontal, 2)
                    .frame(width: plan.share, height: 26)
                    .accessibilityLabel(sun.caption + ": " + sun.word)
                    .offset(x: plan.centers[sun.id] - plan.share / 2)
            }
        }
        .frame(width: width, height: 26, alignment: .topLeading)
        .environment(\.layoutDirection, .leftToRight)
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

    static func items(_ nights: [NightFacts], paleBefore: Date? = nil, calendar: Calendar = TextLanguage.calendar) -> [SunItem] {
        nights.filter { $0.wakeTime != nil }.sorted { $0.bedtime < $1.bedtime }.map { night in
            let bed = night.bedtime.local(date: .omitted, time: .shortened, zone: night.bedZone)
            return SunItem(id: night.bedtime, feeling: Double(night.feeling), label: BedSpan.nightDays(night, calendar: calendar), detail: bed,
                           spoken: Feeling.title(night.feeling) + ", " + bed, day: night.wakeDay(calendar),
                           isPale: paleBefore.map { night.bedtime < $0 } ?? false)
        }
    }

    /// Zwei Gruppen nur, wenn der Vergleich etwas sagt (`TrendStatement.halves`), die bessere zuerst.
    static func make(_ nights: [NightFacts], paleBefore: Date? = nil, calendar: Calendar = TextLanguage.calendar) -> [SunGroup] {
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
