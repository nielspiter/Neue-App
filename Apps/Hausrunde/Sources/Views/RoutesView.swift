import SwiftUI
import SwiftData
import PhotoCore

/// Runden: je Hausrunde eine Zeile mit großer Form, Name und Bestzeit. Antippen öffnet die Runde mit Start und Verlauf.
struct RoutesView: View {
    let onStart: (Sport, HomeRoute?) -> Void
    @Query(sort: \Activity.start, order: .reverse) private var activities: [Activity]
    @Query(sort: \HomeRoute.created) private var routes: [HomeRoute]
    @State private var filter = "all"
    @Environment(\.dynamicTypeSize) private var size

    private var shown: [HomeRoute] {
        routes.filter { filter == "all" || $0.sportRaw == filter }
            .sorted { Library.runs(of: $0, in: activities).count > Library.runs(of: $1, in: activities).count }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("routes.title")).font(S.head(30)).foregroundStyle(S.ink)
                            .accessibilityAddTraits(.isHeader)
                        if !size.isAccessibilitySize {
                            Text(T("routes.summary", routes.count, activities.filter { $0.routeID != nil }.count))
                                .font(S.text(14)).foregroundStyle(S.sub)
                        }
                    }
                    SegmentRow(items: [("all", T("routes.all")), ("run", T("sport.run")), ("ride", T("sport.ride"))], selection: $filter, menu: true)
                    if shown.isEmpty {
                        Bib(holes: false) {
                            Text(T("routes.empty")).font(S.text(15)).foregroundStyle(S.sub)
                        }
                    }
                    VStack(spacing: 0) {
                        ForEach(shown) { route in
                            row(route)
                            Rectangle().fill(S.hair).frame(height: 1)
                        }
                    }
                    Text(T("routes.footer")).font(S.text(13)).foregroundStyle(S.sub)
                }
                .padding(.horizontal, 16).padding(.vertical, 12)
            }
            .hrScreen()
            .navigationDestination(for: UUID.self) { id in
                if let route = routes.first(where: { $0.id == id }) { RouteDetailView(route: route, onStart: onStart) }
            }
        }
    }

    private func row(_ route: HomeRoute) -> some View {
        let runs = Library.runs(of: route, in: activities)
        let best = Library.best(of: route, in: activities)
        let last = runs.first
        let large = size.isAccessibilitySize
        let shape = RouteGlyph(points: route.shape, lineWidth: 3, showsStart: false)
        let name = VStack(alignment: .leading, spacing: 2) {
            Text(route.name).font(S.text(20, weight: .semibold)).foregroundStyle(S.ink)
                .lineLimit(2).multilineTextAlignment(.leading)
            Text("\(Units.distance(route.length)) \(Units.distanceUnit) · \(runs.count)×")
                .font(S.text(13)).foregroundStyle(S.sub)
        }
        let time = VStack(alignment: large ? .leading : .trailing, spacing: 0) {
            Text(best.map { RouteMath.durationText($0.moving) } ?? "–")
                .font(S.light(32)).foregroundStyle(S.ink).monospacedDigit()
                .lineLimit(1).fixedSize()
            if let last {
                Text(Library.lastText(last, best: best, on: route)).font(S.text(13)).foregroundStyle(S.sub).monospacedDigit()
            }
        }
        return NavigationLink(value: route.id) {
            Group {
                if large {
                    // Bei sehr großer Schrift alles untereinander, bündig am linken Rand.
                    VStack(alignment: .leading, spacing: 6) {
                        shape.frame(width: 64, height: 64)
                        name
                        time
                    }
                    .padding(.vertical, 14)
                } else {
                    HStack(spacing: 16) {
                        shape.frame(width: 72, height: 72)
                        name
                        Spacer(minLength: 0)
                        time
                    }
                    .frame(minHeight: 104)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Library.spoken(route, in: activities))
    }
}

/// Eine Hausrunde: alle Einheiten, umbenennen, auflösen.
struct RouteDetailView: View {
    @Bindable var route: HomeRoute
    let onStart: (Sport, HomeRoute?) -> Void
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(CoreServices.self) private var core
    @State private var memo = RingMemo()
    @Query(sort: \Activity.start, order: .reverse) private var activities: [Activity]
    @State private var open: Activity?
    @State private var confirmRemove = false

    /// Wie auf „Heute“: Farben am letzten Ring gehören zu Plus.
    private var compares: Bool { core.purchases.hasAccess || DemoData.requested }

    private func ringText(_ runs: [Activity], best: Activity?) -> String {
        let ring = memo.ring(route, last: runs.first, best: best, compares: compares)
        return TodayView.ringText(route.sport, runs: runs.count, hasBest: best != nil, colored: ring.verdicts.contains { $0 != .even },
                                  claimed: best.map { Library.isClaimed($0, on: route) } ?? false)
    }

    var body: some View {
        let runs = Library.runs(of: route, in: activities)
        let best = Library.best(of: route, in: activities)
        List {
            Section {
                VStack(spacing: 14) {
                    GrowingRoute(route: route, activities: activities, compares: compares).frame(maxWidth: .infinity).frame(height: 200)
                    if !runs.isEmpty {
                        Text(ringText(runs, best: best)).font(S.text(15)).foregroundStyle(S.sub)
                            .fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, alignment: .leading)
                    }
                    Button { onStart(route.sport, route) } label: { Text(T("today.start.\(route.sport.rawValue)")) }
                        .buttonStyle(StartButtonStyle(height: 56))
                }
                .padding(.vertical, 8)
            }
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets())
            Section {
                TextField(T("route.name"), text: $route.name)
                    .font(S.text(17, weight: .semibold))
            } header: { Text(T("route.name")) }
            Section {
                ForEach(runs) { a in
                    Button { open = a } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 0) {
                                Text(a.start.formatted(.dateTime.day().month(.abbreviated).year().locale(LanguageChoice.locale)))
                                    .font(S.text(15)).foregroundStyle(S.ink)
                                // Warum eine schnelle Zeit nicht die Bestzeit ist, steht dabei.
                                if let why = a.ownWhole == true ? T("sum.own") : Library.fit(a, on: route).word { Text(why).font(S.text(13)).foregroundStyle(S.sub) }
                            }
                            Spacer()
                            if a.id == best?.id {
                                Text(T("routes.best")).font(S.text(13, weight: .semibold)).foregroundStyle(S.ink)
                                    .padding(.horizontal, 8).padding(.vertical, 2).background(Capsule().fill(S.flag))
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
                Library.remove(route, context: context)
                dismiss()
            }
        }
    }
}
