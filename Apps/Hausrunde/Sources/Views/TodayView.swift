import SwiftUI
import SwiftData
import PhotoCore

/// Heute (Platz 1 „Drei Startfelder“): drei Startnummern zum Losgehen, darunter das Wochenband und die Hausrunden-Tafel.
struct TodayView: View {
    let onStart: (Sport, HomeRoute?) -> Void
    @Query(sort: \Activity.start, order: .reverse) private var activities: [Activity]
    @Query(sort: \HomeRoute.created) private var routes: [HomeRoute]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                Text(T("today.title")).font(S.head(30)).foregroundStyle(S.ink)
                    .accessibilityAddTraits(.isHeader)
                VStack(spacing: 10) {
                    ForEach(Sport.allCases) { sport in
                        startField(sport)
                    }
                }
                week
                table
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .hrScreen()
    }

    // MARK: Startfelder

    private func startField(_ sport: Sport) -> some View {
        let route = likelyRoute(sport)
        return Button { onStart(sport, nil) } label: {
            HStack(spacing: 0) {
                Text(sport.title.uppercased())
                    .font(S.head(30)).foregroundStyle(S.ink)
                    .frame(width: 112, alignment: .leading)
                VStack(alignment: .leading, spacing: 2) {
                    Text(route.map { T("today.likely", $0.name) } ?? T("today.noRoute"))
                        .font(S.text(15, weight: .medium)).foregroundStyle(S.ink)
                        .lineLimit(2)
                    if let route {
                        Text("\(Units.distance(route.length)) \(Units.distanceUnit)").font(S.text(13)).foregroundStyle(S.sub)
                    }
                }
                Spacer(minLength: 8)
                if let route {
                    RouteGlyph(points: route.shape, lineWidth: 2)
                        .frame(width: 44, height: 34)
                }
                Image(systemName: "play.fill")
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(S.onAc)
                    .frame(width: 40, height: 40)
                    .background(S.ac)
                    .padding(.leading, 8)
            }
            .padding(.leading, 18).padding(.trailing, 10).padding(.vertical, 12)
            .background(S.card)
            .overlay(PinHoles())
            .overlay(Rectangle().strokeBorder(S.edge, lineWidth: S.rule))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("today.start.a11y", sport.title))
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
        let todayIndex = (Calendar(identifier: .iso8601).component(.weekday, from: .now) + 5) % 7
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                SectionLabel(text: T("today.week"))
                Spacer()
                Text("\(Units.distance(band.total * Units.unitMeters)) / \(Units.distance(band.goalKm * Units.unitMeters)) \(Units.distanceUnit)")
                    .font(S.num(20)).foregroundStyle(S.ink)
                    .monospacedDigit()
            }
            WeekBandView(band: band, today: todayIndex)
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
                .overlay(Rectangle().strokeBorder(S.edge, lineWidth: S.rule))
            }
        }
    }

    private func tableRow(_ route: HomeRoute) -> some View {
        let runs = Library.runs(of: route, in: activities)
        let best = runs.min { $0.moving < $1.moving }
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
