import SwiftUI
import SwiftData
import PhotoCore

/// Heute: die wahrscheinlichste Runde groß mit ihren Ringen, die anderen Sportarten als Kapseln, darunter Woche und zwei weitere Runden.
struct TodayView: View {
    let onStart: (Sport, HomeRoute?) -> Void
    @Environment(Recorder.self) private var recorder
    @Query(sort: \Activity.start, order: .reverse) private var activities: [Activity]
    @Query(sort: \HomeRoute.created) private var routes: [HomeRoute]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text(T("today.title")).font(S.head(30)).foregroundStyle(S.ink)
                    .accessibilityAddTraits(.isHeader)
                mainCard
                week
                others
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .hrScreen()
    }

    // MARK: Start

    /// Die häufigste Runde (zuerst in der bevorzugten Sportart), sonst ein freier Start.
    @Environment(\.dynamicTypeSize) private var typeSize

    private var mainRoute: (sport: Sport, route: HomeRoute?) {
        for sport in [AppRecipe.mainSport] + Sport.allCases {
            if let route = likelyRoute(sport) { return (sport, route) }
        }
        return (AppRecipe.mainSport, nil)
    }

    private var mainCard: some View {
        let (sport, route) = mainRoute
        let best = route.flatMap { Library.best(of: $0, in: activities) }
        return VStack(alignment: .leading, spacing: 12) {
            if let route {
                GrowingRoute(route: route, activities: activities).id(route.id)
                    .frame(maxWidth: .infinity).frame(height: typeSize.isAccessibilitySize ? 180 : 206)
            } else {
                OpenLoop().frame(maxWidth: .infinity).frame(height: typeSize.isAccessibilitySize ? 120 : 200)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(route?.name ?? sport.title).font(S.head(28)).foregroundStyle(S.ink).lineLimit(2)
                if let route {
                    let count = Library.runs(of: route, in: activities).count
                    let times = count == 1 ? T("today.times.one") : T("today.times", count)
                    let time = best.map { T("today.best", RouteMath.durationText($0.moving)) }
                    Group {
                        if typeSize.isAccessibilitySize {
                            if let time { Text(time) }
                            Text(times)
                        } else {
                            Text([time, times].compactMap { $0 }.joined(separator: " · "))
                        }
                    }
                    .font(S.text(16)).foregroundStyle(S.sub)
                } else {
                    Text(T(sport == .ride ? "today.first.ride" : "today.first.run")).font(S.text(16)).foregroundStyle(S.sub)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            Button { onStart(sport, route) } label: {
                Text(recorder.isActive ? T("today.running") : T("today.start.\(sport.rawValue)"))
            }
            .buttonStyle(StartButtonStyle(height: 56))
            if !recorder.isActive {
                let row = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
                row {
                    ForEach(Sport.allCases.filter { $0 != sport }) { other in
                        Button { onStart(other, nil) } label: {
                            Label(other.title, systemImage: other.symbol)
                                .font(S.text(16, weight: .medium)).foregroundStyle(S.ink)
                                .lineLimit(1)
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .background(Capsule().fill(S.tint))
                                .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("today.start.a11y", other.title))
                    }
                }
            }
        }
    }

    /// Die am häufigsten genutzte Runde dieser Sportart (für „Seerunde wahrscheinlich“).
    private func likelyRoute(_ sport: Sport) -> HomeRoute? {
        let counts = Dictionary(grouping: activities.filter { $0.sport == sport && $0.routeID != nil }, by: { $0.routeID! })
            .mapValues(\.count)
        guard let top = counts.max(by: { $0.value < $1.value })?.key else { return nil }
        return routes.first { $0.id == top }
    }

    // MARK: Woche

    private var week: some View {
        let band = Library.weekBand(activities)
        let cal = WeekBand.isoCalendar
        let sunday = cal.dateInterval(of: .weekOfYear, for: .now)?.end.addingTimeInterval(-3600) ?? .now
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                SectionLabel(text: T("today.week"))
                Spacer()
                Text("\(Units.distance(band.total * Units.unitMeters)) / \(Units.distance(band.goalKm * Units.unitMeters)) \(Units.distanceUnit)")
                    .font(S.num(20, bold: false)).foregroundStyle(S.ink)
                    .monospacedDigit()
            }
            GeometryReader { geo in
                Capsule().fill(S.track.opacity(0.6))
                    .overlay(alignment: .leading) {
                        if band.goalShare > 0 { Capsule().fill(S.flag).frame(width: max(8, geo.size.width * band.goalShare)) }
                    }
            }
            .frame(height: 8)
            .accessibilityElement()
            .accessibilityLabel(T("week.a11y", Units.distance(band.total * Units.unitMeters), Units.distanceUnit,
                                  Units.distance(band.goalKm * Units.unitMeters)))
            Text(band.missing < 0.05 ? T("today.goal.done")
                 : T("today.goal.left", Units.distance(band.missing * Units.unitMeters), Units.distanceUnit,
                     sunday.formatted(.dateTime.weekday(.wide).locale(LanguageChoice.locale))))
                .font(S.text(15)).foregroundStyle(S.sub)
        }
    }

    // MARK: Weitere Runden

    /// Höchstens zwei andere Runden, die häufigsten zuerst. Die Runde von oben steht nicht noch einmal da; alle stehen unter „Runden“.
    @ViewBuilder private var others: some View {
        let main = mainRoute.route?.id
        let shown = routes.filter { $0.id != main }
            .map { (route: $0, count: Library.runs(of: $0, in: activities).count) }
            .sorted { $0.count > $1.count }.prefix(2).map(\.route)
        VStack(spacing: 0) {
            ForEach(shown) { route in
                Rectangle().fill(S.hair).frame(height: 1)
                otherRow(route)
            }
        }
    }

    private func otherRow(_ route: HomeRoute) -> some View {
        let last = Library.runs(of: route, in: activities).first
        let best = Library.best(of: route, in: activities)
        let large = typeSize.isAccessibilitySize
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 12))
        return Button { onStart(route.sport, route) } label: {
            layout {
                Text(route.name).font(S.text(17, weight: .medium)).foregroundStyle(S.ink)
                    .lineLimit(large ? 2 : 1).multilineTextAlignment(.leading)
                if !large { Spacer(minLength: 0) }
                VStack(alignment: large ? .leading : .trailing, spacing: 0) {
                    Text(best.map { RouteMath.durationText($0.moving) } ?? "–").font(S.num(20)).foregroundStyle(S.ink)
                    if let last, let best {
                        Text(Library.lastText(last, best: best, length: Library.length(of: route, in: activities)))
                            .font(S.text(13)).foregroundStyle(S.sub)
                    }
                }
                .lineLimit(1).fixedSize()
            }
            .monospacedDigit()
            .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Library.spoken(route, in: activities))
    }
}
