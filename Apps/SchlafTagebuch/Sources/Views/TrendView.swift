import SwiftUI
import SwiftData
import Combine
import PhotoCore

/// Verlauf: ein Satz aus den eigenen Einträgen, darunter die Nächte als stehende Linien mit der Sonne des Morgens, dann
/// Mittelwerte und der Vergleich der Abende.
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

    private var facts: [NightFacts] { Self.select(nights.map(\.facts), days: range.days, now: today) }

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
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 8)) : AnyLayout(HStackLayout(spacing: 8))
        return layout {
            ForEach(Range.allCases) { item in
                let on = range == item
                let locked = item != .week && !hasAccess
                Button { range = item } label: {
                    ChipLabel(text: item.title, on: on, wide: true, locked: locked)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(locked ? item.title + ", " + T("paywall.headline") : item.title)
                .accessibilityAddTraits(on ? [.isSelected, .isButton] : .isButton)
            }
        }
    }

    @ViewBuilder private var content: some View {
        let facts = self.facts
        let statement = TrendStatement.make(facts)
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(statement.text, size: 25)
            if let count = statement.compared { footnote(T("trend.say.note", count)).padding(.top, 6) }
            if let halves = TrendStatement.halves(facts) { proof(halves).padding(.top, 18) }
            chart(facts, twoTone: statement.compared != nil).padding(.top, 18)
            footnote(T("diary.legend")).padding(.top, 8)
            values(facts).padding(.top, 20)
            comparison.padding(.top, 34)
        }
    }

    @ViewBuilder private func chart(_ facts: [NightFacts], twoTone: Bool) -> some View {
        switch range {
        case .week: NightColumns(spans: BedSpan.nights(facts, short: true), twoTone: twoTone)
        case .month: MonthOfNights(facts: facts, showsFree: false, now: today, height: 190)
        case .all: NightColumns(spans: BedSpan.months(facts), twoTone: twoTone)
        }
    }

    /// Der Satz darüber als Bild: die mittlere Sonne beider Gruppen. Die Punkte erklären zugleich die zwei Töne der Linien.
    private func proof(_ halves: (early: Double, late: Double)) -> some View {
        let isBig = typeSize.isAccessibilitySize
        let layout = isBig ? AnyLayout(VStackLayout(alignment: .leading, spacing: 16)) : AnyLayout(HStackLayout(alignment: .top, spacing: 16))
        return layout {
            half(halves.early, T("trend.legend.early")) { Circle().fill(Palette.ink) }
            half(halves.late, T("trend.legend.late")) { Circle().strokeBorder(Palette.horizon, lineWidth: 2.2) }
        }
    }

    private func half<Dot: View>(_ feeling: Double, _ title: String, @ViewBuilder dot: () -> Dot) -> some View {
        let mark = dot()
        return VStack(alignment: .leading, spacing: 8) {
            SunMark(average: feeling, radius: 22, width: 72)
            HStack(alignment: .firstTextBaseline, spacing: 7) {
                // Im 30-Tage-Bild sind alle Linien gleich, dort hätte der Punkt keine Bedeutung.
                if range != .month { mark.frame(width: 10, height: 10) }
                Text(title).font(Typo.text(15)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(Feeling.title(Int(feeling.rounded())))
    }

    private func values(_ facts: [NightFacts]) -> some View {
        VStack(spacing: 0) {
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
        .keepsWhole()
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
            PageTitle(T("trend.empty"), size: 25)
            footnote(T("trend.empty.sub")).padding(.top, 6)
            NightColumns(spans: BedSpan.nights(example, short: true), isExample: true)
                .accessibilityHidden(true)
                .padding(.top, 20)
            footnote(T("preview.example")).padding(.top, 8)
            InlineAction { nightButton.padding(.top, 24) }
        }
    }

    // MARK: Vergleich der Abende (Plus)

    @ViewBuilder private var comparison: some View {
        let items = Array(SleepMath.comparisons(facts).prefix(3))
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
        let preview = PlusPreview.make(nights.map(\.facts), days: 30, now: today)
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

    /// Dieselbe Zeichnung wie später: freie Nächte dunkel, ältere hell. Eigene Nächte, sonst ein Beispiel.
    private var lockedPreview: some View {
        let preview = PlusPreview.make(nights.map(\.facts), days: range.days, now: today)
        let edge = preview.freeFrom.addingTimeInterval(-12 * 3600)
        let older = preview.facts.filter { $0.bedtime < edge }.count
        return VStack(alignment: .leading, spacing: 0) {
            PageTitle(range == .month ? T("trend.locked.title") : T("trend.locked.title.all"), size: 25)
            footnote(preview.isExample ? T("preview.example") : T("trend.locked.yours", older)).padding(.top, 6)
            Group {
                if range == .month {
                    MonthOfNights(facts: preview.facts, now: today, height: 190)
                } else {
                    let spans = BedSpan.months(preview.facts)
                    NightColumns(spans: spans, paleBefore: spans.last?.id)
                }
            }
            .padding(.top, 22)
            InlineAction { plusButton.padding(.top, 24) }
        }
    }
}
