import SwiftUI
import SwiftData
import PhotoCore

/// Heute: eine große Karte für die wahrscheinlichste Runde, die anderen Sportarten als Kapseln, darunter Woche und Hausrunden.
struct TodayView: View {
    let onStart: (Sport, HomeRoute?) -> Void
    @Environment(Recorder.self) private var recorder
    @Query(sort: \Activity.start, order: .reverse) private var activities: [Activity]
    @Query(sort: \HomeRoute.created) private var routes: [HomeRoute]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text(T("today.title")).font(S.head(30)).foregroundStyle(S.ink)
                    .accessibilityAddTraits(.isHeader)
                mainCard
                week
                table
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .hrScreen()
    }

    // MARK: Start

    /// Die häufigste Runde (zuerst in der bevorzugten Sportart), sonst ein freier Start.
    @Environment(\.dynamicTypeSize) private var typeSize

    private var mainCard: some View {
        let sport = ([AppRecipe.mainSport] + Sport.allCases).first { likelyRoute($0) != nil } ?? AppRecipe.mainSport
        let route = likelyRoute(sport)
        let best = route.flatMap { Library.best(of: $0, in: activities) }
        return VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 12) {
                if let route {
                    RouteGlyph(points: route.shape, lineWidth: 4).frame(maxWidth: .infinity).frame(height: 130)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Text(route?.name ?? sport.title).font(S.head(28)).foregroundStyle(S.ink).lineLimit(2)
                    if let route {
                        Text("\(best.map { T("today.best", RouteMath.durationText($0.moving)) + " · " } ?? "")\(Units.distance(route.length)) \(Units.distanceUnit)")
                            .font(S.text(16)).foregroundStyle(S.sub)
                    } else {
                        Text(T("today.noRoute")).font(S.text(16)).foregroundStyle(S.sub)
                    }
                }
                Button { onStart(sport, route) } label: {
                    Text(recorder.isActive ? T("today.running") : T("today.start.\(sport.rawValue)"))
                }
                .buttonStyle(StartButtonStyle(height: 56))
            }
            .padding(18)
            .background(S.card)
            .hrCardEdge()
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

    // MARK: Hausrunden-Tafel

    private var table: some View {
        VStack(alignment: .leading, spacing: 8) {
            SectionLabel(text: T("routes.title"), trailing: T("today.table.cols"))
            if routes.isEmpty {
                Bib(holes: false) {
                    Text(T("routes.empty")).font(S.text(15)).foregroundStyle(S.sub)
                }
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(routes.enumerated()), id: \.element.id) { idx, route in
                        if idx > 0 { Rectangle().fill(S.hair).frame(height: 1) }
                        tableRow(route)
                    }
                }
                .background(S.card)
                .hrCardEdge()
            }
        }
    }

    private func tableRow(_ route: HomeRoute) -> some View {
        let runs = Library.runs(of: route, in: activities)
        let best = Library.best(of: route, in: activities)
        return Button { onStart(route.sport, route) } label: {
            HStack(spacing: 10) {
                RouteGlyph(points: route.shape, lineWidth: 2, showsStart: false)
                    .frame(width: 30, height: 26)
                VStack(alignment: .leading, spacing: 1) {
                    Text(route.name).font(S.text(15, weight: .semibold)).foregroundStyle(S.ink).lineLimit(1)
                    Text("\(Units.distance(route.length)) \(Units.distanceUnit) · \(route.sport.title)")
                        .font(S.text(12)).foregroundStyle(S.sub)
                }
                Spacer()
                Text(best.map { RouteMath.durationText($0.moving) } ?? "–")
                    .font(S.num(19)).foregroundStyle(S.ink).monospacedDigit()
                Text(runs.first.map { RouteMath.durationText($0.moving) } ?? "–")
                    .font(S.num(19, bold: false)).foregroundStyle(S.sub).monospacedDigit()
                    .frame(minWidth: 52, alignment: .trailing)
            }
            .padding(.horizontal, 12).padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("today.row.a11y", route.name,
                              best.map { RouteMath.durationText($0.moving) } ?? "–",
                              runs.first.map { RouteMath.durationText($0.moving) } ?? "–"))
    }
}
