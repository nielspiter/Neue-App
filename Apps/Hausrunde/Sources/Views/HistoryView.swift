import SwiftUI
import SwiftData
import PhotoCore

/// Verlauf (Platz 1 „Verlauf-2“): gestapelte Wochenbänder, darunter die Einheiten mit Herkunft. Monat und Jahr gehören zu Plus.
struct HistoryView: View {
    /// Der heutige Tag; seine Woche ist im Wochenbild schwarz.
    let today: Date
    @Environment(CoreServices.self) private var core
    @Query(sort: \Activity.start, order: .reverse) private var activities: [Activity]
    @Query(sort: \HomeRoute.created) private var routes: [HomeRoute]
    @State private var scope = DemoData.shot("shotScope") ?? "week"
    @State private var open: Activity?
    @State private var showsPlus = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var width: CGFloat = 0
    /// Schmales iPhone: Die Länge steht unter dem Namen, damit er genug Platz hat.
    private var isNarrow: Bool { width > 0 && width < 350 }

    private var cal: Calendar {
        var c = Calendar(identifier: .iso8601)
        c.locale = LanguageChoice.locale
        return c
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: typeSize.isAccessibilitySize ? 24 : 14) {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(T("history.title"))
                    if let first = activities.last {
                        // Größte Schrift: nur die Zahl, sonst stünde vom Inhalt nichts mehr auf der ersten Seite.
                        Text(typeSize.isAccessibilitySize ? Self.units(activities.count)
                             : T("history.summary", activities.count, first.start.formatted(.appDate.month(.wide).year())))
                            .font(S.text(15)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true)
                    }
                }
                SegmentRow(items: [("week", T("history.week")), ("month", T("history.month")), ("year", T("history.year"))],
                           selection: $scope, menu: true)
                if activities.isEmpty {
                    Text(T("history.empty")).font(S.text(17)).foregroundStyle(S.ink).fixedSize(horizontal: false, vertical: true).padding(.vertical, 6)
                } else if scope == "week" {
                    weeks
                } else if core.comparesBest {
                    periods(scope == "month" ? .month : .year)
                } else {
                    PlusRow(text: T("history.plusTeaser")) { showsPlus = true }
                }
            }
            .padding(.horizontal, 16).padding(.top, 2).padding(.bottom, 24)
        }
        .hrPage()
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        .fullScreenCover(isPresented: $showsPlus) { PlusView() }
        #if DEBUG
        .task {
            // Belegbild einer gespeicherten Einheit: warten, bis die Beispiele da sind und die Seite steht.
            guard UserDefaults.standard.string(forKey: "shotOpen") != nil else { return }
            for _ in 0..<20 where !activities.contains(where: { $0.routeID == DemoData.lakeID }) {
                try? await Task.sleep(for: .seconds(0.2))
            }
            try? await Task.sleep(for: .seconds(0.4))
            let runs = activities.filter { $0.routeID == DemoData.lakeID }
            if UserDefaults.standard.bool(forKey: "shotClaim") { runs.first?.ownWhole = true }
            switch UserDefaults.standard.string(forKey: "shotOpen") {
            case "saved": open = runs.first
            case "best": open = runs.min { $0.moving < $1.moving }
            // Der Weg von A nach B.
            case "way": open = activities.first { $0.routeID == DemoData.commuteID }
            default: break
            }
        }
        #endif
        .sheet(item: $open) { a in SummaryView(mode: .saved(a), fresh: DemoData.showsNewRing) { open = nil } }
    }

    // MARK: Wochen

    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    private var weekStarts: [Date] {
        let starts = Set(activities.compactMap { cal.dateInterval(of: .weekOfYear, for: $0.start)?.start })
        return starts.sorted(by: >)
    }

    private var weeks: some View {
        let strongest = weekStarts.prefix(6).flatMap { Library.weekBand(activities, weekOf: $0).kmPerDay }.max()
        return VStack(alignment: .leading, spacing: 18) {
            if typeSize.isAccessibilitySize {
                weekList
            } else {
            // Gestapelte Bänder der letzten Wochen, die Wochentage stehen einmal darüber.
            VStack(spacing: 6) {
                HStack(spacing: 8) {
                    Color.clear.frame(width: 52, height: 1)
                    HStack(spacing: 0) {
                        ForEach(Array(WeekBandView.dayLetters.enumerated()), id: \.offset) { _, letter in
                            Text(letter).font(S.text(13)).foregroundStyle(S.sub).frame(maxWidth: .infinity)
                        }
                    }
                    Text(Units.distanceUnit).font(S.text(13)).foregroundStyle(S.sub).frame(width: 40, alignment: .trailing)
                }
                .accessibilityHidden(true)
                ForEach(weekStarts.prefix(6), id: \.self) { start in
                    HStack(spacing: 8) {
                        Text(T("history.kw", cal.component(.weekOfYear, from: start)))
                            .font(S.text(13, weight: .medium)).foregroundStyle(S.sub).lineLimit(1).fixedSize().frame(width: 52, alignment: .leading)
                        WeekBandView(band: Library.weekBand(activities, weekOf: start), height: 26, showsDays: false,
                                     color: Self.isCurrent(start, today: today, calendar: cal) ? S.ink : S.past, maxKm: strongest)
                        Text(Units.distance(Library.weekBand(activities, weekOf: start).total * Units.unitMeters))
                            .font(S.num(15, bold: false)).foregroundStyle(S.ink).monospacedDigit()
                            .frame(width: 40, alignment: .trailing)
                    }
                }
            }
            .padding(.vertical, 4)
            // Säulenbild mit festen Spalten; bei sehr großer Schrift steht stattdessen `weekList`.
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            }
            // Neue Gestaltung: „noch 14,4 km bis Sonntag“ steht hier statt auf „Heute“.
            if LookVariant.shown(lookRaw) == .bold {
                Text(TodayView.goalText(Library.weekBand(activities, weekOf: today), today: today)).font(S.text(15)).foregroundStyle(S.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }

            ForEach(weekStarts, id: \.self) { start in
                let items = activities.filter { cal.isDate($0.start, equalTo: start, toGranularity: .weekOfYear) }
                VStack(alignment: .leading, spacing: 0) {
                    SectionLabel(text: weekTitle(start), trailing: Self.units(items.count), isStrong: true)
                        .padding(.bottom, 6)
                    ForEach(items) { a in
                        Hairline()
                        row(a)
                    }
                }
            }
        }
    }

    static func isCurrent(_ week: Date, today: Date, calendar: Calendar) -> Bool {
        calendar.isDate(week, equalTo: today, toGranularity: .weekOfYear)
    }

    /// Sehr große Schrift: je Woche eine Zeile und ein Balken statt des Säulenbilds.
    private var weekList: some View {
        let weeks = weekStarts.prefix(6).map { (start: $0, km: Library.weekBand(activities, weekOf: $0).total) }
        let most = max(weeks.map(\.km).max() ?? 1, 0.1)
        return VStack(alignment: .leading, spacing: 24) {
            ForEach(weeks, id: \.start) { week in
                let name = T("history.kw", cal.component(.weekOfYear, from: week.start)), way = "\(Units.distance(week.km * Units.unitMeters)) \(Units.distanceUnit)"
                VStack(alignment: .leading, spacing: 4) {
                    // Passt beides nicht in eine Zeile, steht jede Angabe ganz in ihrer eigenen.
                    ViewThatFits(in: .horizontal) {
                        Text(verbatim: name + " · " + way).lineLimit(1)
                        VStack(alignment: .leading, spacing: 0) {
                            Text(verbatim: name).lineLimit(1)
                            Text(verbatim: way).lineLimit(1)
                        }
                    }
                    .font(S.text(14, weight: .medium)).foregroundStyle(S.ink).monospacedDigit()
                    GeometryReader { geo in
                        Capsule().fill(Self.isCurrent(week.start, today: today, calendar: cal) ? S.ink : S.past).frame(width: max(10, geo.size.width * week.km / most))
                    }
                    .frame(height: 10)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }

    private func weekTitle(_ start: Date) -> String {
        let end = cal.date(byAdding: .day, value: 6, to: start) ?? start
        let f = Date.FormatStyle.appDate.day().month(.abbreviated)
        return T("history.kwRange", cal.component(.weekOfYear, from: start), start.formatted(f), end.formatted(f))
    }

    /// „Lauf“, „Lauf · Apple Health“: Woher die Einheit kommt, steht nur da, wenn sie nicht auf diesem iPhone aufgezeichnet wurde. `way`: Länge auf dem schmalen iPhone.
    static func kind(_ a: Activity, way: String? = nil) -> String {
        [a.sport.title, way, a.source == .iphone ? nil : a.source.title].compactMap { $0 }.joined(separator: " · ")
    }

    private func row(_ a: Activity) -> some View {
        let large = typeSize.isAccessibilitySize, way = "\(Units.distance(a.distance)) \(Units.distanceUnit)", isBelow = isNarrow && !large
        // Bei sehr großer Schrift untereinander, bündig links.
        let line = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 12))
        return Button { open = a } label: {
            line {
                VStack(alignment: large ? .leading : .center, spacing: 0) {
                    Text(a.start.formatted(.appDate.weekday(.abbreviated)))
                        .font(S.text(13)).foregroundStyle(S.sub)
                    Text(a.start.formatted(.appDate.day()))
                        .font(S.num(22)).foregroundStyle(S.ink).hrLine(22, 26)
                }
                .frame(width: large ? nil : 34)
                VStack(alignment: .leading, spacing: 0) {
                    // Der Name bricht um, nie wird er gekürzt.
                    Text(verbatim: Hyphens.soft(routes.first { $0.id == a.routeID }?.name ?? T("history.free")))
                        .font(S.text(16, weight: .semibold)).foregroundStyle(S.ink)
                    Text(verbatim: Self.kind(a, way: isBelow ? way : nil)).font(S.text(13)).foregroundStyle(S.sub)
                }
                .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                // Der Name bekommt allen Platz, der frei ist; ein Abstandhalter daneben nähme ihm die Hälfte.
                .frame(maxWidth: large ? nil : .infinity, alignment: .leading)
                if !isBelow { Text(way).font(S.num(17)).foregroundStyle(S.ink).lineLimit(1).fixedSize() }
                Text(RouteMath.durationText(a.moving)).font(S.num(17, bold: false)).foregroundStyle(S.ink)
                    .lineLimit(1).fixedSize().frame(minWidth: large ? nil : 48, alignment: large ? .leading : .trailing)
            }
            .monospacedDigit()
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 63, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Monat / Jahr (Plus)

    private func periods(_ unit: Calendar.Component) -> some View {
        let groups = Dictionary(grouping: activities) { cal.dateInterval(of: unit, for: $0.start)?.start ?? $0.start }
        let keys = groups.keys.sorted(by: >)
        let all = RoutesView.entries(routes, activities)
        let maxKm = keys.map { k in groups[k]!.reduce(0) { $0 + $1.distance } }.max() ?? 1
        return LazyVStack(spacing: 0) {
            ForEach(keys, id: \.self) { k in
                let items = groups[k] ?? []
                let total = items.reduce(0) { $0 + $1.distance }
                if k != keys.first { Hairline() }
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(unit == .month ? k.formatted(.appDate.month(.wide).year())
                                            : k.formatted(.appDate.year()))
                            .font(S.text(17, weight: .medium)).foregroundStyle(S.ink)
                        Spacer()
                        Text("\(Units.distance(total)) \(Units.distanceUnit)").font(S.num(20, bold: false)).foregroundStyle(S.ink).monospacedDigit()
                    }
                    GeometryReader { geo in
                        Capsule().fill(S.ink).frame(width: max(8, geo.size.width * total / max(maxKm, 1)), height: 5)
                    }
                    .frame(height: 5)
                    Text(T(items.count == 1 ? "history.periodLine.one" : "history.periodLine", items.count, RouteMath.durationText(items.reduce(0) { $0 + $1.moving }),
                           items.filter { $0.routeID != nil }.count))
                        .font(S.text(14)).foregroundStyle(S.sub)
                    rings(Self.rounds(all, in: items)).padding(.top, 8)
                }
                .padding(.top, k == keys.first ? 4 : 16).padding(.bottom, 18)
            }
        }
    }

    private static func units(_ count: Int) -> String { count == 1 ? T("history.units.one") : T("history.units", count) }

    /// Die Hausrunden dieser Zeit mit genau ihren Läufen, die häufigste zuerst. Grün ist ein Ring nur, wenn die Bestzeit in diese Zeit fiel.
    static func rounds(_ all: [RoutesView.Entry], in items: [Activity]) -> [RoutesView.Entry] {
        let ids = Set(items.map(\.id))
        return all.compactMap { one in
            let runs = one.runs.filter { ids.contains($0.id) }
            guard !runs.isEmpty else { return nil }
            return RoutesView.Entry(route: one.route, runs: runs, best: one.best.flatMap { ids.contains($0.id) ? $0 : nil })
        }
        .sorted { $0.runs.count > $1.runs.count }
    }

    /// Je Runde ihre Form mit so vielen Ringen wie Läufen (höchstens sechs, daneben steht die Zahl). Drei nebeneinander, dann „+2“.
    @ViewBuilder private func rings(_ rounds: [RoutesView.Entry]) -> some View {
        let large = typeSize.isAccessibilitySize, shown = rounds.prefix(3), rest = rounds.count - shown.count
        if !shown.isEmpty {
            let row = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 20)) : AnyLayout(HStackLayout(alignment: .top, spacing: 12))
            row {
                ForEach(shown) { one in
                    VStack(alignment: .leading, spacing: 4) {
                        RingThumb(route: one.route, runs: one.runs, best: one.best, size: CGSize(width: 84, height: 72), style: .period)
                        VStack(alignment: .leading, spacing: 0) {
                            Text(verbatim: Hyphens.soft(one.route.name)).foregroundStyle(S.ink).lineLimit(large ? nil : 2)
                            Text(verbatim: "\(one.runs.count)×").foregroundStyle(S.sub).monospacedDigit()
                        }
                        .font(S.text(13)).fixedSize(horizontal: false, vertical: true)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(one.route.name), \(TodayView.times(one.route.sport, one.runs.count))")
                }
                // Wenige Runden bleiben so breit wie drei, damit sie Monat für Monat untereinander stehen.
                if !large { ForEach(shown.count..<3, id: \.self) { _ in Color.clear.frame(maxWidth: .infinity, maxHeight: 1) } }
                if rest > 0 { Text(verbatim: "+\(rest)").font(S.text(15)).foregroundStyle(S.sub).frame(minHeight: large ? 0 : 72) }
            }
        }
    }
}
