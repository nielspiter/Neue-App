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
                        Text(T("routes.summary", routes.count, activities.filter { $0.routeID != nil }.count))
                            .font(S.text(14)).foregroundStyle(S.sub)
                    }
                    SegmentRow(items: [("all", T("routes.all")), ("run", T("sport.run")), ("ride", T("sport.ride"))], selection: $filter)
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
        let length = Library.length(of: route, in: activities)
        let large = size.isAccessibilitySize
        let shape = RouteGlyph(points: route.shape, lineWidth: 3, showsStart: false)
        let name = VStack(alignment: .leading, spacing: 2) {
            Text(route.name).font(S.text(20, weight: .semibold)).foregroundStyle(S.ink)
                .lineLimit(2).multilineTextAlignment(.leading)
            Text("\(Units.distance(length)) \(Units.distanceUnit) · \(runs.count)×")
                .font(S.text(13)).foregroundStyle(S.sub)
        }
        let time = VStack(alignment: large ? .leading : .trailing, spacing: 0) {
            Text(best.map { RouteMath.durationText($0.moving) } ?? "–")
                .font(S.light(32)).foregroundStyle(S.ink).monospacedDigit()
                .lineLimit(1).fixedSize()
            if let last, let best {
                Text(lastLine(last, best: best, length: length)).font(S.text(13)).foregroundStyle(S.sub).monospacedDigit()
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
        .accessibilityLabel(T("today.row.a11y", route.name, best.map { RouteMath.durationText($0.moving) } ?? "–",
                              last.map { RouteMath.durationText($0.moving) } ?? "–"))
    }

    /// „zuletzt +35 s“; wer abgekürzt hat, bekommt keinen Abstand zur ganzen Runde.
    private func lastLine(_ last: Activity, best: Activity, length: Double) -> String {
        if last.id == best.id { return T("routes.last.best") }
        guard Library.isWhole(last.distance, of: length) else { return T("routes.last.short") }
        return T("routes.last", Units.gap(last.moving - best.moving))
    }
}

/// Eine Hausrunde: alle Einheiten, umbenennen, auflösen.
struct RouteDetailView: View {
    @Bindable var route: HomeRoute
    let onStart: (Sport, HomeRoute?) -> Void
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Activity.start, order: .reverse) private var activities: [Activity]
    @State private var open: Activity?
    @State private var confirmRemove = false

    var body: some View {
        let runs = Library.runs(of: route, in: activities)
        let best = Library.best(of: route, in: activities)
        List {
            Section {
                VStack(spacing: 18) {
                    RouteGlyph(points: route.shape, lineWidth: 4).frame(maxWidth: .infinity).frame(height: 180)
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
                            Text(a.start.formatted(.dateTime.day().month(.abbreviated).year().locale(LanguageChoice.locale)))
                                .font(S.text(15)).foregroundStyle(S.ink)
                            Spacer()
                            if a.id == best?.id {
                                Text(T("routes.best")).font(S.text(11, weight: .semibold)).foregroundStyle(S.ink)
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
                for a in runs { a.routeID = nil }
                context.delete(route)
                try? context.save()
                dismiss()
            }
        }
    }
}
