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
    @State private var scope = "week"
    @State private var open: Activity?
    @State private var showsPlus = false
    @Environment(\.dynamicTypeSize) private var typeSize

    private var cal: Calendar {
        var c = Calendar(identifier: .iso8601)
        c.locale = LanguageChoice.locale
        return c
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(T("history.title")).font(S.head(30)).foregroundStyle(S.ink)
                        .accessibilityAddTraits(.isHeader)
                    if let first = activities.last {
                        Text(T("history.summary", activities.count,
                               first.start.formatted(.dateTime.month(.wide).year().locale(LanguageChoice.locale))))
                            .font(S.text(14)).foregroundStyle(S.sub)
                    }
                }
                SegmentRow(items: [("week", T("history.week")), ("month", T("history.month")), ("year", T("history.year"))],
                           selection: $scope)
                if activities.isEmpty {
                    Bib(holes: false) { Text(T("history.empty")).font(S.text(15)).foregroundStyle(S.sub) }
                } else if scope == "week" {
                    weeks
                } else if core.purchases.hasAccess || DemoData.requested {
                    periods(scope == "month" ? .month : .year)
                } else {
                    Button { showsPlus = true } label: {
                        Bib(header: T("plus.title"), holes: false) {
                            Text(T("history.plusTeaser")).font(S.text(15)).foregroundStyle(S.ink).multilineTextAlignment(.leading)
                        }
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 24)
        }
        .hrScreen()
        .fullScreenCover(isPresented: $showsPlus) { PlusView() }
        #if DEBUG
        .task {
            // Belegbild einer gespeicherten Einheit: warten, bis die Beispiele da sind und die Seite steht.
            guard UserDefaults.standard.string(forKey: "shotOpen") != nil else { return }
            for _ in 0..<20 where !activities.contains(where: { $0.routeID == DemoData.lakeID }) {
                try? await Task.sleep(for: .seconds(0.2))
            }
            try? await Task.sleep(for: .seconds(1))
            let runs = activities.filter { $0.routeID == DemoData.lakeID }
            switch UserDefaults.standard.string(forKey: "shotOpen") {
            case "saved": open = runs.first
            case "best": open = runs.min { $0.moving < $1.moving }
            default: break
            }
        }
        #endif
        .sheet(item: $open) { a in SummaryView(mode: .saved(a), fresh: DemoData.showsNewRing) { open = nil } }
    }

    // MARK: Wochen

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

            ForEach(weekStarts, id: \.self) { start in
                let items = activities.filter { cal.isDate($0.start, equalTo: start, toGranularity: .weekOfYear) }
                VStack(alignment: .leading, spacing: 0) {
                    SectionLabel(text: weekTitle(start), trailing: items.count == 1 ? T("history.units.one") : T("history.units", items.count))
                        .padding(.bottom, 6)
                    ForEach(items) { a in
                        row(a)
                        Rectangle().fill(S.hair).frame(height: 1)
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
        return VStack(alignment: .leading, spacing: 14) {
            ForEach(weeks, id: \.start) { week in
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(T("history.kw", cal.component(.weekOfYear, from: week.start))) · \(Units.distance(week.km * Units.unitMeters)) \(Units.distanceUnit)")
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
        let f = Date.FormatStyle.dateTime.day().month(.abbreviated).locale(LanguageChoice.locale)
        return T("history.kwRange", cal.component(.weekOfYear, from: start), start.formatted(f), end.formatted(f))
    }

    private func row(_ a: Activity) -> some View {
        let large = typeSize.isAccessibilitySize
        // Bei sehr großer Schrift untereinander, bündig links.
        let line = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 12))
        return Button { open = a } label: {
            line {
                VStack(alignment: large ? .leading : .center, spacing: 0) {
                    Text(a.start.formatted(.dateTime.weekday(.abbreviated).locale(LanguageChoice.locale)))
                        .font(S.text(13)).foregroundStyle(S.sub)
                    Text(a.start.formatted(.dateTime.day().locale(LanguageChoice.locale)))
                        .font(S.num(22)).foregroundStyle(S.ink)
                }
                .frame(width: large ? nil : 40)
                VStack(alignment: .leading, spacing: 1) {
                    Text(routes.first { $0.id == a.routeID }?.name ?? T("history.free"))
                        .font(S.text(16, weight: .semibold)).foregroundStyle(S.ink).lineLimit(large ? 2 : 1)
                    Text("\(a.sport.title) · \(a.source.title)").font(S.text(13)).foregroundStyle(S.sub)
                }
                if !large { Spacer() }
                HStack(alignment: .firstTextBaseline, spacing: 2) {
                    Text(Units.distance(a.distance)).font(S.num(20)).foregroundStyle(S.ink)
                    Text(Units.distanceUnit).font(S.text(13)).foregroundStyle(S.sub)
                }
                Text(RouteMath.durationText(a.moving)).font(S.num(17, bold: false)).foregroundStyle(S.sub)
                    .frame(minWidth: 52, alignment: .trailing)
            }
            .monospacedDigit()
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 9)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Monat / Jahr (Plus)

    private func periods(_ unit: Calendar.Component) -> some View {
        let groups = Dictionary(grouping: activities) { cal.dateInterval(of: unit, for: $0.start)?.start ?? $0.start }
        let keys = groups.keys.sorted(by: >)
        let maxKm = keys.map { k in groups[k]!.reduce(0) { $0 + $1.distance } }.max() ?? 1
        return VStack(spacing: 0) {
            ForEach(keys, id: \.self) { k in
                let items = groups[k] ?? []
                let total = items.reduce(0) { $0 + $1.distance }
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(unit == .month ? k.formatted(.dateTime.month(.wide).year().locale(LanguageChoice.locale))
                                            : k.formatted(.dateTime.year().locale(LanguageChoice.locale)))
                            .font(S.text(16, weight: .semibold)).foregroundStyle(S.ink)
                        Spacer()
                        Text("\(Units.distance(total)) \(Units.distanceUnit)").font(S.num(20)).foregroundStyle(S.ink).monospacedDigit()
                    }
                    GeometryReader { geo in
                        Capsule().fill(S.ac.opacity(0.7)).frame(width: geo.size.width * total / max(maxKm, 1), height: 6)
                    }
                    .frame(height: 8)
                    Text(T(items.count == 1 ? "history.periodLine.one" : "history.periodLine", items.count, RouteMath.durationText(items.reduce(0) { $0 + $1.moving }),
                           items.filter { $0.routeID != nil }.count))
                        .font(S.text(13)).foregroundStyle(S.sub)
                }
                .padding(12)
                Rectangle().fill(S.hair).frame(height: 1)
            }
        }
        .background(S.card)
        .hrCardEdge()
    }
}
