import SwiftUI
import SwiftData
import PhotoCore

/// Auswertung „Die Runde ist die Auswertung“: Gesamtzeit groß, Abstand zur Bestzeit, die Runde je Kilometer gefärbt,
/// Zahlen je Kilometer eingeklappt, Höhenprofil, Speichern-Block. Auch für gespeicherte Einheiten (ohne Speichern-Knopf).
struct SummaryView: View {
    enum Mode {
        case new(Recording)
        case saved(Activity)
    }

    let mode: Mode
    let onDone: () -> Void
    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CoreServices.self) private var core
    @Query(sort: \Activity.start, order: .reverse) private var activities: [Activity]
    @Query(sort: \HomeRoute.created) private var routes: [HomeRoute]
    @State private var savedNote: String?
    @State private var confirmDelete = false
    @State private var shareURL: URL?
    @State private var selected: Int?
    @State private var showsAll = false
    @State private var showsPlus = false
    /// Breite der Zeitspalten, wächst mit der Schrift (höchstens so weit wie die Tafel).
    @ScaledMetric(relativeTo: .title2) private var scaledColumn: CGFloat = 56
    private var column: CGFloat { min(scaledColumn, 84) }

    private var sport: Sport {
        switch mode {
        case .new(let r): return r.sport
        case .saved(let a): return a.sport
        }
    }
    private var start: Date {
        switch mode {
        case .new(let r): return r.start
        case .saved(let a): return a.start
        }
    }
    private var points: [GeoPoint] {
        switch mode {
        case .new(let r): return r.points
        case .saved(let a): return a.points
        }
    }
    private var moving: TimeInterval {
        switch mode {
        case .new(let r): return r.moving
        case .saved(let a): return a.moving
        }
    }
    private var distance: Double {
        switch mode {
        case .new(let r): return r.distance
        case .saved(let a): return a.distance
        }
    }

    /// Bestzeit zum Vergleich: vorgewählte/erkannte Runde, bei gespeicherten Einheiten die schnellste andere Einheit der Runde.
    private var target: RouteTarget? {
        switch mode {
        case .new(let r):
            if let t = r.target { return t }
            // Ohne Ziel: passt die Spur zu einer Runde?
            for route in routes where route.sport == r.sport && RouteMatcher.isSameRoute(r.points, route.shape) {
                return Library.target(for: route, activities: activities)
            }
            return nil
        case .saved(let a):
            guard let rid = a.routeID, let route = routes.first(where: { $0.id == rid }) else { return nil }
            return Library.target(for: route, activities: activities, without: a.id)
        }
    }

    var body: some View {
        let target = self.target
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header(target)
                    result(target)
                    if target != nil, !compares { plusTeaser }
                    allSplits(target)
                    elevation
                    if case .new = mode { saveBlock } else { savedActions }
                }
                .padding(16)
            }
            .hrScreen()
            .task { makeShareImage() }
            .fullScreenCover(isPresented: $showsPlus) { PlusView() }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if case .saved = mode { Button(T("common.done")) { onDone() } }
                }
            }
        }
    }

    private func header(_ target: RouteTarget?) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            FlowLayout(spacing: 0) {
                Text(target?.name ?? sport.title)
                Text(verbatim: (typeSize.isAccessibilitySize ? "" : " · ")
                     + start.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(LanguageChoice.locale)))
            }
            .font(S.text(15, weight: .semibold)).foregroundStyle(S.sub)
            // Zeit und Abstand gehören in eine Zeile; bei sehr großer Schrift steht der Abstand darunter, nie halb umgebrochen.
            let line = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
                                                    : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
            line {
                Text(RouteMath.durationText(moving)).font(S.num(64)).foregroundStyle(S.ink).monospacedDigit()
                    .minimumScaleFactor(0.6).lineLimit(1)
                if let target, compares {
                    if let d = Library.gap(moving: moving, distance: distance, to: target) {
                        Text(Units.gap(d)).font(S.num(30)).foregroundStyle(d > 0 ? S.behind : S.ahead).monospacedDigit()
                            .lineLimit(1).minimumScaleFactor(0.6)
                    } else if !Library.isWhole(distance, of: target.length) {
                        // Abgekürzt: Die Gesamtzeit lässt sich nicht mit der Bestzeit vergleichen, die Kilometer schon.
                        Text(T("sum.short")).font(S.text(17, weight: .medium)).foregroundStyle(S.sub)
                    }
                }
            }
            FlowLayout(spacing: 14) {
                Text("\(Units.distance(distance)) \(Units.distanceUnit)")
                Text(sport.showsSpeed ? "\(Units.speed(seconds: moving, meters: distance)) \(Units.speedUnit)"
                                      : "\(Units.pace(seconds: moving, meters: distance)) \(Units.paceUnit)")
                Text(T("sum.ascent", Int(RouteBook.ascent(points).rounded())))
                // Womit verglichen wird, steht dabei: Sonst bliebe „+35 s“ ohne Bezug.
                if let target, compares { Text(T("today.best", RouteMath.durationText(target.bestTime))).foregroundStyle(S.sub) }
            }
            .font(S.text(15, weight: .medium)).foregroundStyle(S.ink)
        }
    }

    /// Vergleich mit der Bestzeit ist frei (Plus oder Beispieldaten).
    private var compares: Bool { core.purchases.hasAccess || DemoData.requested }

    /// Die Runde selbst zeigt, wo Zeit gewonnen oder verloren ging. Finger auf der Linie = dieser Kilometer.
    @ViewBuilder private func result(_ target: RouteTarget?) -> some View {
        if points.count > 2 {
            let pts = points
            let index = RouteBook.splitIndex(pts, every: Units.unitMeters)
            let rows = RouteBook.compareSplits(today: pts, best: compares ? target?.best ?? [] : [], every: Units.unitMeters)
            let gaps = rows.map { row in row.best.map { row.today - $0 } }
            let shown = selected ?? RouteResult.weakest(gaps)
            VStack(alignment: .leading, spacing: 8) {
                GeometryReader { geo in
                    RouteResult(points: pts, index: index, gaps: gaps, selected: selected, lens: shown.flatMap { lens($0, rows: rows) })
                        .contentShape(Rectangle())
                        // Erst waagrecht ziehen oder tippen: Senkrecht scrollt die Seite weiter.
                        .onTapGesture { select(RouteResult.hit($0, points: pts, index: index, size: geo.size), of: rows.count) }
                        .gesture(DragGesture(minimumDistance: 12).onChanged { drag in
                            guard abs(drag.translation.width) > abs(drag.translation.height) || selected != nil else { return }
                            select(RouteResult.hit(drag.location, points: pts, index: index, size: geo.size), of: rows.count)
                        })
                }
                .frame(height: typeSize.isAccessibilitySize ? 340 : 280)
                if gaps.contains(where: { $0 != nil }) { RouteLegend() }
            }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T("sum.shape.a11y"))
            .accessibilityValue(shown.map { $0 < rows.count ? splitText($0, row: rows[$0]) : "" } ?? "")
            .accessibilityAdjustableAction { direction in
                let now = shown ?? 0
                select(direction == .increment ? now + 1 : now - 1, of: rows.count)
            }
        }
    }

    private func select(_ split: Int?, of count: Int) {
        guard let split, (0..<count).contains(split), split != selected else { return }
        selected = split
        Haptics.tick()
    }

    private func splitText(_ i: Int, row: (today: TimeInterval, best: TimeInterval?)) -> String {
        "\(Units.distanceUnit) \(i + 1) · \(RouteMath.durationText(row.today))" + (row.best.map { " · " + Units.gap(row.today - $0) } ?? "")
    }

    private func lens(_ i: Int, rows: [(today: TimeInterval, best: TimeInterval?)]) -> RouteLens? {
        guard rows.indices.contains(i) else { return nil }
        let gap = rows[i].best.map { rows[i].today - $0 }
        return RouteLens(split: i, title: "\(Units.distanceUnit) \(i + 1)", value: gap.map { Units.gap($0) } ?? RouteMath.durationText(rows[i].today),
                         verdict: RouteVerdict.of(gap))
    }

    /// Die Zahlen zu jedem Kilometer, erst auf Wunsch.
    @ViewBuilder private func allSplits(_ target: RouteTarget?) -> some View {
        DisclosureGroup(isExpanded: $showsAll) {
            Group {
                if let target, compares { splitTable(target) } else { plainSplits }
            }
            .padding(.top, 10)
        } label: {
            Text(T(Prefs.miles ? "sum.all.mi" : "sum.all.km")).font(S.text(17, weight: .medium)).foregroundStyle(S.ink)
                .frame(minHeight: 44)
        }
        .tint(S.ink)
    }

    /// Tafel: Abschnitt · heute · Abstand · Bestzeit.
    private func splitTable(_ target: RouteTarget) -> some View {
        let rows = RouteBook.compareSplits(today: points, best: target.best, every: Units.unitMeters)
        let rest = RouteBook.restMeters(points, every: Units.unitMeters)
        return VStack(spacing: 0) {
            HStack {
                Text(Units.distanceUnit).frame(width: column * 0.65, alignment: .leading)
                Text(T("sum.today")).frame(width: column, alignment: .trailing)
                Text(T("sum.gap")).frame(maxWidth: .infinity)
                Text(T("sum.best")).frame(width: column, alignment: .trailing)
            }
            .font(S.text(12, weight: .semibold)).foregroundStyle(S.sub)
            .padding(.horizontal, 12).padding(.vertical, 8)
            ForEach(0..<rows.count, id: \.self) { i in
                Rectangle().fill(S.hair).frame(height: 1)
                HStack {
                    Text(i == rows.count - 1 && rest > 20 && rows.count > Int(distance / Units.unitMeters)
                         ? (rest / Units.unitMeters).formatted(.number.precision(.fractionLength(1)).locale(LanguageChoice.locale))
                         : "\(i + 1)")
                        .font(S.num(17, bold: false)).frame(width: column * 0.65, alignment: .leading)
                    Text(RouteMath.durationText(rows[i].today)).font(S.num(17)).frame(width: column, alignment: .trailing)
                    Text(rows[i].best.map { Units.gap(rows[i].today - $0) } ?? "–").font(S.num(17)).frame(maxWidth: .infinity)
                    Text(rows[i].best.map { RouteMath.durationText($0) } ?? "–").font(S.num(17, bold: false))
                        .foregroundStyle(S.sub).frame(width: column, alignment: .trailing)
                }
                .foregroundStyle(S.ink).monospacedDigit()
                .padding(.horizontal, 12).padding(.vertical, 7)
                .accessibilityElement(children: .combine)
            }
        }
        .lineLimit(1).minimumScaleFactor(0.7)
        // Vier Spalten nebeneinander: mehr als die erste Bedienhilfen-Stufe passt nicht auf die Breite.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .background(S.card)
        .hrCardEdge()
    }

    /// Abschnitte ohne Vergleich (gratis, oder ohne Runde).
    private var plainSplits: some View {
        let s = RouteMath.splits(points, every: Units.unitMeters)
        return VStack(alignment: .leading, spacing: 6) {
            if s.isEmpty {
                Text(T("sum.noSplits")).font(S.text(14)).foregroundStyle(S.sub)
            } else {
                FlowRow(items: s.enumerated().map { "\($0.offset + 1) · \(RouteMath.durationText($0.element))" })
            }
        }
    }

    private var plusTeaser: some View {
        Button { showsPlus = true } label: {
            Bib(header: T("plus.title"), holes: false) {
                Text(T("sum.plusTeaser")).font(S.text(15)).foregroundStyle(S.ink).multilineTextAlignment(.leading)
            }
        }
        .buttonStyle(.plain)
    }

    @MainActor private func makeShareImage() {
        guard shareURL == nil, points.count > 2 else { return }
        let t = target
        let pts = points
        let rows = RouteBook.compareSplits(today: pts, best: compares ? t?.best ?? [] : [], every: Units.unitMeters)
        let card = ShareCard(title: t?.name ?? sport.title, date: start, points: pts, moving: moving, distance: distance,
                             sport: sport, gap: compares ? t.flatMap { Library.gap(moving: moving, distance: distance, to: $0) } : nil,
                             index: RouteBook.splitIndex(pts, every: Units.unitMeters),
                             gaps: rows.map { row in row.best.map { row.today - $0 } })
        shareURL = card.fileURL()
    }

    @ViewBuilder private var shareImageButton: some View {
        if let shareURL {
            VStack(alignment: .leading, spacing: 4) {
                ShareLink(item: shareURL) { Label(T("share.image"), systemImage: "photo") }
                    .buttonStyle(OutlineButtonStyle())
                Text(T("share.zone")).font(S.text(13)).foregroundStyle(S.sub)
            }
        }
    }

    private var elevation: some View {
        let profile = RouteBook.elevationProfile(points)
        return Group {
            if profile.count > 2 {
                VStack(alignment: .leading, spacing: 6) {
                    SectionLabel(text: T("sum.elevation"))
                    ElevationView(profile: profile).frame(height: 70)
                }
            }
        }
    }

    private var saveBlock: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let target {
                Text(T("sum.counts", target.name)).font(S.text(14)).foregroundStyle(S.sub)
            }
            Button {
                if case .new(let r) = mode {
                    let saved = Library.save(r, context: context)
                    Task {
                        if await HealthLink.write(saved) != nil { try? context.save() }
                    }
                    Haptics.success()
                    core.notePositiveMoment()
                }
                onDone()
            } label: { Text(T("sum.save")) }
            .buttonStyle(StartButtonStyle())
            shareImageButton
            Button(role: .destructive) { onDone() } label: { Text(T("rec.discard")) }
                .buttonStyle(OutlineButtonStyle())
        }
    }

    @ViewBuilder private var savedActions: some View {
        if case .saved(let a) = mode {
            VStack(spacing: 10) {
                shareImageButton
                if let url = Export.gpx(a) {
                    ShareLink(item: url) { Label(T("sum.gpx"), systemImage: "square.and.arrow.up") }
                        .buttonStyle(OutlineButtonStyle())
                }
                Button(role: .destructive) { confirmDelete = true } label: { Label(T("sum.delete"), systemImage: "trash") }
                    .buttonStyle(OutlineButtonStyle())
            }
            .confirmationDialog(T("sum.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) {
                Button(T("sum.delete"), role: .destructive) {
                    HealthLink.ignore([a.healthID].compactMap { $0 })
                    context.delete(a)
                    try? context.save()
                    onDone()
                }
            }
        }
    }
}

/// Einfache Zeilen mit Umbruch (Abschnittszeiten).
struct FlowRow: View {
    let items: [String]
    var body: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 92), spacing: 6, alignment: .leading)], alignment: .leading, spacing: 6) {
            ForEach(Array(items.enumerated()), id: \.offset) { _, item in
                Text(item).font(S.num(16, bold: false)).foregroundStyle(S.ink).monospacedDigit()
                    .padding(.horizontal, 8).padding(.vertical, 4)
                    .background(Capsule().fill(S.card)).overlay(Capsule().strokeBorder(S.edge, lineWidth: 1))
            }
        }
    }
}
