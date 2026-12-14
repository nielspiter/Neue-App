import SwiftUI
import SwiftData
import PhotoCore

/// Runden (Platz 1 „Runden-2“): je Hausrunde eine Startnummer mit Bestzeit groß, letzter Zeit, Mini-Strichen der letzten
/// Einheiten und Start direkt aus der Zeile.
struct RoutesView: View {
    let onStart: (Sport, HomeRoute?) -> Void
    @Query(sort: \Activity.start, order: .reverse) private var activities: [Activity]
    @Query(sort: \HomeRoute.created) private var routes: [HomeRoute]
    @State private var filter = "all"

    private var shown: [HomeRoute] {
        routes.filter { filter == "all" || $0.sportRaw == filter }
            .sorted { Library.runs(of: $0, in: activities).count > Library.runs(of: $1, in: activities).count }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("routes.title").uppercased()).font(S.head(30)).foregroundStyle(S.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text(T("routes.summary", routes.count, activities.filter { $0.routeID != nil }.count))
                            .font(S.text(14)).foregroundStyle(S.sub)
                    }
                    SegmentRow(items: [("all", T("routes.all")), ("run", T("sport.run")), ("ride", T("sport.ride"))], selection: $filter)
                    if shown.isEmpty {
                        Bib(holes: false) {
                            Text(T("routes.empty")).font(S.text(15)).foregroundStyle(S.sub)
                        }
                    }
                    ForEach(shown) { route in
                        card(route)
                    }
                    Text(T("routes.footer")).font(S.text(13)).foregroundStyle(S.sub)
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
            .hrScreen()
            .navigationDestination(for: UUID.self) { id in
                if let route = routes.first(where: { $0.id == id }) { RouteDetailView(route: route) }
            }
        }
    }

    private func card(_ route: HomeRoute) -> some View {
        let runs = Library.runs(of: route, in: activities)
        let best = runs.min { $0.moving < $1.moving }
        let last = runs.first
        return Bib(header: "\(route.name) · \(Units.distance(route.length)) \(Units.distanceUnit)") {
            VStack(alignment: .leading, spacing: 10) {
                Text(T("routes.count", route.sport.title, runs.count)).font(S.text(13)).foregroundStyle(S.sub)
                HStack(alignment: .center, spacing: 14) {
                    RouteGlyph(points: route.shape, lineWidth: 2.5).frame(width: 64, height: 52)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(best.map { RouteMath.durationText($0.moving) } ?? "–")
                            .font(S.num(46)).foregroundStyle(S.ink).monospacedDigit()
                        Text(T("routes.best")).font(S.text(12)).foregroundStyle(S.sub)
                    }
                    Spacer()
                    if let last, let best {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(T("routes.last", RouteMath.durationText(last.moving))).font(S.text(13)).foregroundStyle(S.sub)
                            Text(Units.gap(last.moving - best.moving)).font(S.num(20))
                                .foregroundStyle(last.moving > best.moving ? S.warn : S.ok).monospacedDigit()
                        }
                    }
                }
                Strokes(times: runs.prefix(12).reversed().map(\.moving))
                    .frame(height: 26)
                HStack {
                    Button { onStart(route.sport, route) } label: {
                        Label(T(route.sport == .ride ? "routes.start.ride" : "routes.start.run"), systemImage: "play.fill")
                            .font(S.text(15, weight: .semibold)).foregroundStyle(S.ac)
                    }
                    .buttonStyle(.plain)
                    Spacer()
                    NavigationLink(value: route.id) {
                        Text(T("routes.history")).font(S.text(15, weight: .medium)).foregroundStyle(S.ink)
                    }
                }
            }
        }
    }
}

/// Mini-Striche: je Einheit ein senkrechter Strich, Höhe = Tempo (höher = schneller), schnellster Strich in Reflexgelb.
struct Strokes: View {
    let times: [TimeInterval]

    var body: some View {
        GeometryReader { geo in
            let lo = times.min() ?? 0, hi = times.max() ?? 1
            HStack(alignment: .bottom, spacing: 4) {
                ForEach(Array(times.enumerated()), id: \.offset) { _, t in
                    let f = hi > lo ? 1 - (t - lo) / (hi - lo) : 1
                    Rectangle()
                        .fill(t == lo ? S.flag : S.ink)
                        .overlay(Rectangle().strokeBorder(t == lo ? S.edge : .clear, lineWidth: 1))
                        .frame(width: 6, height: max(4, geo.size.height * (0.3 + 0.7 * f)))
                }
            }
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
        .accessibilityHidden(true)
    }
}

/// Eine Hausrunde: alle Einheiten, umbenennen, auflösen.
struct RouteDetailView: View {
    @Bindable var route: HomeRoute
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Activity.start, order: .reverse) private var activities: [Activity]
    @State private var open: Activity?
    @State private var confirmRemove = false

    var body: some View {
        let runs = Library.runs(of: route, in: activities)
        let best = runs.min { $0.moving < $1.moving }
        List {
            Section {
                TextField(T("route.name"), text: $route.name)
                    .font(S.text(17, weight: .semibold))
            } header: { Text(T("route.name")) }
            Section {
                ForEach(runs) { a in
                    Button { open = a } label: {
                        HStack {
                            Text(a.start.formatted(.dateTime.day().month(.abbreviated).year().locale(LanguageChoice.locale)))
                                .font(S.text(15)).foregroundStyle(S.ink)
                            Spacer()
                            if a.id == best?.id {
                                Text(T("routes.best")).font(S.text(11, weight: .semibold)).foregroundStyle(S.ink)
                                    .padding(.horizontal, 6).padding(.vertical, 2).background(S.flag)
                            }
                            Text(RouteMath.durationText(a.moving)).font(S.num(18)).foregroundStyle(S.ink).monospacedDigit()
                        }
                    }
                }
            } header: { Text(T("route.runs", runs.count)) }
            Section {
                Button(T("route.remove"), role: .destructive) { confirmRemove = true }
            } footer: { Text(T("route.remove.footer")) }
        }
        .scrollContentBackground(.hidden)
        .hrScreen()
        .navigationTitle(route.name)
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $open) { a in SummaryView(mode: .saved(a)) { open = nil } }
        .confirmationDialog(T("route.remove"), isPresented: $confirmRemove, titleVisibility: .visible) {
            Button(T("route.remove"), role: .destructive) {
                for a in runs { a.routeID = nil }
                context.delete(route)
                try? context.save()
                dismiss()
            }
        }
    }
}
