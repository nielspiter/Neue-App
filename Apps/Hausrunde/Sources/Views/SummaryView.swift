import SwiftUI
import SwiftData
import PhotoCore

/// Auswertung „Die Runde ist die Auswertung“: Gesamtzeit groß, Abstand zur Bestzeit, die Runde je Kilometer gefärbt,
/// Zahlen je Kilometer und Höhenprofil eingeklappt, „Speichern“ fest unten. Auch für gespeicherte Einheiten (ohne Speichern-Knopf).
struct SummaryView: View {
    enum Mode {
        case new(Recording)
        case saved(Activity)
    }

    private let given: Mode
    /// Gerade gespeichert: Die Runde zeigt ihren neuen Ring, unten steht „Fertig“.
    private let fresh: Bool
    private let onDone: () -> Void
    /// Die Einheit, sobald „Speichern“ getippt wurde.
    @State private var stored: Activity?
    /// Gerade gelöscht: Bis das Blatt weg ist, darf nichts mehr auf die Einheit zugreifen.
    @State private var removed = false
    /// Das Speichern hat nicht geklappt; der Knopf heißt dann „Noch einmal speichern“. `-shotFailed` nur für Bildschirmfotos.
    @State private var failed = UserDefaults.standard.bool(forKey: "shotFailed")
    /// Statt der Kilometer sind die Ringe der Runde zu sehen, der neue ganz außen.
    @State private var ringed: Bool
    /// 0…1: So weit ist der neue Ring herum, und so weit ist die Zeichnung der Kilometer verschwunden.
    @State private var grow = 1.0
    @State private var away = 1.0
    @Environment(\.accessibilityReduceMotion) private var still

    init(mode: Mode, fresh: Bool = false, onDone: @escaping () -> Void) {
        given = mode
        self.fresh = fresh
        self.onDone = onDone
        _ringed = State(initialValue: fresh)
    }

    private var mode: Mode { stored.map { .saved($0) } ?? given }
    private var celebrates: Bool { fresh || stored != nil }

    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CoreServices.self) private var core
    @Query(sort: \Activity.start, order: .reverse) private var activities: [Activity]
    @Query(sort: \HomeRoute.created) private var routes: [HomeRoute]
    @State private var confirmDelete = false
    @State private var shareURL: URL?
    @State private var gpxURL: URL?
    @State private var selected: Int?
    /// `-shotSplits` nur für Bildschirmfotos.
    @State private var showsAll = UserDefaults.standard.bool(forKey: "shotSplits")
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

    /// Womit verglichen wird. Einmal gerechnet, nicht bei jedem Zeichnen (die Lupe folgt dem Finger).
    private struct Look {
        var name: String?
        var target: RouteTarget?
        /// nil: gehört zu keiner Runde.
        var fit: RouteFit?
        var reversed = false
        /// Zählt als ganze Runde, aber laut GPS fehlt ein kleines Stück.
        var shortfall: RouteShortfall?
        var gap: TimeInterval?
        var index: [Int] = []
        var rows: [(today: TimeInterval, best: TimeInterval?)] = []
        /// Die Runde dieser gespeicherten Einheit und ihr Ring.
        var ring: NewRing?
        var gaps: [TimeInterval?] { rows.map { row in row.best.map { RouteMath.shownGap(row.today, $0) } } }
    }

    private final class Memo {
        var key = ""
        var look = Look()
    }
    @State private var memo = Memo()

    private var look: Look {
        var key = "\(routes.count) \(activities.count) \(compares) \(Prefs.miles)"
        if case .saved(let a) = mode { key += " \(a.fitRaw ?? "") \(a.ownWhole == true) \(a.moving)" }
        if memo.key != key {
            memo.look = makeLook()
            memo.key = key
        }
        return memo.look
    }

    private func makeLook() -> Look {
        var look = Look()
        let pts = points
        // Ganz nur nach eigener Angabe (dieser Lauf oder die Bestzeit): Kilometer können woanders liegen.
        var claimed = false
        switch mode {
        case .new(let r):
            if let hit = Library.match(points: pts, distance: r.distance, sport: r.sport, preferred: r.target?.id, routes: routes) {
                look.name = hit.route.name
                look.fit = hit.fit
                if hit.fit == .whole { look.shortfall = RouteShortfall.of(points: pts, shape: hit.route.shape) }
                look.target = r.target?.id == hit.route.id ? r.target
                    : Library.target(for: hit.route, activities: activities.filter { $0.start != r.start })
            } else if let target = r.target {
                // Auf der Runde losgelaufen, aber nicht zu Ende: Die gemeinsamen Kilometer lassen sich vergleichen, die Zeit nicht.
                look.name = target.name
                look.target = target
                let fit = RouteFit.of(points: pts, distance: r.distance, shape: target.shape, length: target.length)
                look.fit = fit == .whole ? .other : fit
            }
        case .saved(let a):
            if let route = routes.first(where: { $0.id == a.routeID }) {
                look.name = route.name
                look.fit = Library.fit(a, on: route)
                if Library.measured(a, on: route) == .whole { look.shortfall = RouteShortfall.of(points: pts, shape: route.shape) }
                // Die schnellste andere ganze Runde. nil: Es gibt (noch) keine andere.
                look.target = Library.target(for: route, activities: activities, without: a.id)
                let other = Library.best(of: route, in: activities, without: a.id)
                claimed = Library.measured(a, on: route) != .whole || other.map { Library.measured($0, on: route) != .whole } ?? false
                look.ring = NewRing.make(a, on: route, activities: activities, compares: compares)
            }
        }
        if UserDefaults.standard.bool(forKey: "shotFailed") { look.shortfall = .pauses(40) }
        let best = compares ? look.target?.best ?? [] : []
        let way = best.isEmpty ? RouteMatcher.Direction.same : RouteMatcher.direction(pts, best)
        look.reversed = way == .reversed
        // Andere Reihenfolge, etwa eine Acht mit vertauschten Schleifen: Kein Kilometer liegt, wo er bei der Bestzeit lag.
        let mixed = way == nil && look.fit == .whole
        look.index = RouteBook.splitIndex(pts, every: Units.unitMeters)
        look.rows = RouteBook.compareSplits(today: pts, best: look.reversed || mixed ? [] : best, every: Units.unitMeters)
        if let target = look.target, compares {
            if look.fit == .whole { look.gap = RouteMath.shownGap(moving, target.bestTime) }
            if look.fit != .whole || claimed, !look.reversed, !best.isEmpty {
                // Hinter der Abkürzung oder dem Umweg liegt „Kilometer 5“ woanders.
                let shared = RouteBook.sharedSplits(today: pts, best: best, every: Units.unitMeters)
                for i in look.rows.indices where i >= shared { look.rows[i].best = nil }
            }
        }
        return look
    }

    @State private var viewport: CGFloat = 0
    @State private var content: CGFloat = 0
    /// Höhe der Runde: füllt den Platz, der über „Speichern“ frei ist. Auf dem kleinen iPhone bleibt sie so niedrig, dass Farberklärung und
    /// „Alle Kilometer“ darunter zu sehen sind.
    @State private var mapHeight: CGFloat = 340

    private func fitMap() {
        guard !showsAll, viewport > 0, content > 0, !typeSize.isAccessibilitySize else { return }
        let wanted = min(480, max(ringed ? 150 : 180, (mapHeight + viewport - content).rounded()))
        if abs(wanted - mapHeight) > 1 { mapHeight = wanted }
    }

    var body: some View {
        if removed { Color.clear.hrScreen() } else { page }
    }

    private var page: some View {
        let look = self.look, target = look.target
        return pageBody(look, target)
    }

    private func pageBody(_ look: Look, _ target: RouteTarget?) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                header(look)
                if typeSize.isAccessibilitySize {
                    // Zuerst das Ergebnis in Worten, dann die Runde und die Zahlen, zuletzt, was die Farben heißen.
                    saying(look).dynamicTypeSize(...DynamicTypeSize.accessibility3)
                    result(look)
                    claim(look)
                    numbers(look)
                    if showsLegend(look) { RouteLegend() }
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        numbers(look)
                        saying(look)
                        claim(look)
                    }
                    result(look)
                }
                if target != nil, !compares { plusTeaser }
                allSplits(look)
            }
            .padding(.horizontal, 16).padding(.top, 16).padding(.bottom, 12)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height in
                content = height
                fitMap()
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height in
            viewport = height
            fitMap()
        }
        .defaultScrollAnchor(UserDefaults.standard.bool(forKey: "shotSplits") ? .bottom : .top)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if case .new(let r) = mode { saveButton(r) } else if celebrates { doneButton }
        }
        .hrScreen()
        .task(id: isNew) { makeFiles(look) }
        .fullScreenCover(isPresented: $showsPlus) { PlusView() }
        .confirmationDialog(T("sum.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) { deleteButton }
    }

    private func header(_ look: Look) -> some View {
        // Bei sehr großer Schrift stehen die Symbole in einer eigenen Zeile über dem Namen.
        let top = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .trailing, spacing: 4)) : AnyLayout(HStackLayout(spacing: 8))
        return VStack(alignment: .leading, spacing: 4) {
            top {
                if typeSize.isAccessibilitySize { icons }
                title(look.name ?? sport.title).frame(maxWidth: .infinity, alignment: .leading)
                if !typeSize.isAccessibilitySize { icons }
            }
            // Zeit und Abstand gehören in eine Zeile; bei sehr großer Schrift steht der Abstand darunter, nie halb umgebrochen.
            let line = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
                                                    : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
            line {
                Text(RouteMath.durationText(moving)).font(S.num(64)).foregroundStyle(S.ink).monospacedDigit()
                    .minimumScaleFactor(0.6).lineLimit(1)
                if look.target != nil, compares, let d = look.gap {
                    // Größte Schrift: feste 40 pt, damit darunter noch die Runde ins Bild passt.
                    Text(Units.gap(d)).font(typeSize.isAccessibilitySize ? S.fixed(40, medium: true) : S.num(30))
                        .foregroundStyle(d > 0 ? S.behind : (d < 0 ? S.ahead : S.ink)).monospacedDigit()
                        .lineLimit(1).minimumScaleFactor(0.6)
                } else if let word = look.fit?.word {
                    // Nicht die ganze Runde: Die Gesamtzeit lässt sich nicht mit der Bestzeit vergleichen. Das steht auch ohne Plus da.
                    Text(word).font(S.text(17, weight: .medium)).foregroundStyle(S.sub)
                }
            }
        }
    }

    /// Warum dieser Lauf nicht als Bestzeit zählt, und der Weg, es zu ändern. Eine eigene Angabe steht als solche da und lässt sich zurücknehmen.
    @ViewBuilder private func claim(_ look: Look) -> some View {
        if case .saved(let a) = mode, look.ring != nil {
            if a.ownWhole == true {
                claimRow(T("sum.own"), T("sum.own.undo")) { claim(a, false) }
            } else if let why = look.fit?.why {
                claimRow(why, T("sum.own.set")) { claim(a, true) }
            }
        } else if let why = look.fit?.why {
            remark(why)
        }
        if let short = look.shortfall { remark(short.text) }
        if let pause = unknownPause { remark(T("sum.unknownpause", Units.pause(pause))) }
    }

    private func remark(_ text: String) -> some View {
        Text(text).font(S.text(15)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true)
    }

    /// Pause, die in der Zeit steckt, weil Apple Health nicht sagt, wo sie war.
    private var unknownPause: TimeInterval? {
        if case .saved(let a) = mode { return a.unknownPause }
        return nil
    }

    private func claimRow(_ text: String, _ action: String, run: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(text).font(S.text(15)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true)
            Button(action: run) {
                Text(action).font(S.text(15, weight: .medium)).underline().foregroundStyle(S.ink).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }

    private func claim(_ activity: Activity, _ whole: Bool) {
        Library.setOwnWhole(activity, whole, context: context)
        Haptics.tick()
    }

    private func showsLegend(_ look: Look) -> Bool {
        ringed && look.ring != nil ? look.ring?.last.isCompared == true && look.ring?.isBest == false : hasColors(look)
    }

    private func hasColors(_ look: Look) -> Bool { points.count > 2 && look.gaps.contains { $0 != nil } }

    /// Strecke, Tempo, Anstieg und Bestzeit; bei sehr großer Schrift untereinander.
    private func numbers(_ look: Look) -> some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(FlowLayout(spacing: 14))
        return layout {
            Text("\(Units.distance(distance)) \(Units.distanceUnit)")
            Text(sport.showsSpeed ? "\(Units.speed(seconds: moving, meters: distance)) \(Units.speedUnit)"
                                  : "\(Units.pace(seconds: moving, meters: distance)) \(Units.paceUnit)")
            Text(T("sum.ascent", Int(RouteBook.ascent(points).rounded())))
            // Womit verglichen wird, steht dabei: Sonst bliebe „+35 s“ ohne Bezug.
            if let target = look.target, compares { Text(T("today.best", RouteMath.durationText(target.bestTime))).foregroundStyle(S.sub) }
        }
        .font(S.text(15, weight: .medium)).foregroundStyle(S.ink)
    }

    /// Der eine Satz, der die Lupe erklärt.
    @ViewBuilder private func saying(_ look: Look) -> some View {
        if look.reversed {
            Text(T("sum.reversed")).font(S.text(15)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true)
        } else if let sentence = Self.sentence(gaps: look.gaps, total: look.gap, whole: RouteMath.splits(points, every: Units.unitMeters).count,
                                               rest: Self.restLabel(points)) {
            Text(sentence).font(S.text(17, weight: .medium)).foregroundStyle(S.ink).fixedSize(horizontal: false, vertical: true)
        }
    }

    /// „Zwei Drittel davon verlierst du auf Kilometer 6.“ Nur aus Messwerten, über denselben Abschnitt wie die Lupe.
    static func sentence(gaps: [TimeInterval?], total: TimeInterval?, whole: Int, rest: String) -> String? {
        guard let i = RouteResult.highlight(gaps, total: total), let gap = gaps[i], RouteVerdict.of(gap) != .even else { return nil }
        let place = i < whole ? T(Prefs.miles ? "split.mi" : "split.km", i + 1) : T("split.rest", rest, Units.distanceUnit)
        if gap < 0 { return T("sum.say.won", place) }
        if let total, total > 3, i < whole {
            // Ein Bruch nur, wenn er auch stimmt (höchstens 4 Hundertstel daneben).
            let share = gap / total
            for (part, key) in [(1.0 / 3, "third"), (0.5, "half"), (2.0 / 3, "twothirds"), (0.75, "threequarters")] where abs(share - part) <= 0.04 {
                return T("sum.say.\(key)", place)
            }
        }
        return T("sum.say.lost", place)
    }

    private func title(_ name: String) -> some View {
        let day = start.formatted(.dateTime.weekday(.abbreviated).day().month(.abbreviated).locale(LanguageChoice.locale))
        return Text(verbatim: name + " · " + day).fixedSize(horizontal: false, vertical: true)
        .font(typeSize.isAccessibilitySize ? S.fixed(28, medium: true) : S.text(15, weight: .semibold)).foregroundStyle(S.sub)
    }

    /// Teilen, Löschen und bei gespeicherten Einheiten Schließen: kleine Symbole, damit unten nur ein Knopf steht.
    private var icons: some View {
        HStack(spacing: 0) {
            if let shareURL, let gpxURL {
                Menu {
                    ShareLink(item: shareURL) { Label(T("share.image"), systemImage: "photo") }
                    ShareLink(item: gpxURL) { Label(T("sum.gpx"), systemImage: "point.topleft.down.to.point.bottomright.curvepath") }
                } label: { icon("square.and.arrow.up") }
                .accessibilityLabel(T("share.image"))
                .accessibilityHint(T("share.zone"))
            } else if let shareURL {
                ShareLink(item: shareURL) { icon("square.and.arrow.up") }
                    .accessibilityLabel(T("share.image"))
                    .accessibilityHint(T("share.zone"))
            }
            Button { confirmDelete = true } label: { icon("trash") }
                .accessibilityLabel(T(isNew ? "rec.discard" : "sum.delete"))
            if !isNew {
                Button { onDone() } label: { icon("xmark") }.accessibilityLabel(T("common.done"))
            }
        }
        .buttonStyle(.plain)
        .padding(.trailing, -12)
    }

    private func icon(_ name: String) -> some View {
        Image(systemName: name).font(.system(size: 18, weight: .medium)).foregroundStyle(S.ink)
            .frame(width: 44, height: 44).contentShape(Rectangle())
    }

    private var isNew: Bool {
        if case .new = mode { return true }
        return false
    }

    /// Vergleich mit der Bestzeit ist frei (Plus oder Beispieldaten).
    private var compares: Bool { core.purchases.hasAccess || DemoData.requested }

    /// Die Runde selbst zeigt, wo Zeit gewonnen oder verloren ging. Finger auf der Linie = dieser Kilometer.
    @ViewBuilder private func result(_ look: Look) -> some View {
        if ringed, let ring = look.ring { newRing(ring, look) } else { kilometers(look) }
    }

    /// Der Lauf als neuer Ring um die Runde. Während er wächst, schrumpft die Zeichnung der Kilometer in die Mitte und verschwindet.
    private func newRing(_ ring: NewRing, _ look: Look) -> some View {
        let name = Self.ringName(ring)
        return VStack(alignment: .leading, spacing: 8) {
            ZStack {
                if stored != nil {
                    RouteResult(points: points, index: look.index, gaps: look.gaps, showsNumbers: false)
                        .scaleEffect(1 - 0.22 * away).opacity(1 - away)
                }
                GrowthRings(points: ring.shape, rings: ring.rings, last: ring.last, grow: grow, bold: true).opacity(away)
            }
            .frame(height: typeSize.isAccessibilitySize ? 180 : mapHeight)
            .padding(.horizontal, -16)
            .contentShape(Rectangle())
            .onTapGesture { ringed = false }
            VStack(alignment: .leading, spacing: 0) {
                Text(ring.isBest ? T("sum.newbest") : name).font(S.head(22)).foregroundStyle(S.ink).fixedSize(horizontal: false, vertical: true)
                if ring.isBest { Text(name).font(S.text(15)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true) }
            }
            if !typeSize.isAccessibilitySize, showsLegend(look) { RouteLegend() }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([ring.isBest ? T("sum.newbest") : nil, name, TodayView.spokenRing(ring.last)].compactMap { $0 }.joined(separator: ". "))
        .accessibilityHint(T(Prefs.miles ? "sum.all.mi" : "sum.all.km"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { ringed = false }
    }

    /// „Ring 6 auf der Seerunde“. Im Deutschen nur bei Namen mit „Runde“, sonst stimmte der Artikel nicht („Ring 5 · Arbeitsweg“).
    static func ringName(_ ring: NewRing) -> String {
        T(ring.name.lowercased().contains("runde") ? "sum.ring.round" : "sum.ring", ring.number, ring.name)
    }

    @ViewBuilder private func kilometers(_ look: Look) -> some View {
        if points.count > 2 {
            let pts = points, index = look.index, rows = look.rows, gaps = look.gaps
            let shown = selected ?? RouteResult.highlight(gaps, total: look.gap)
            // Größte Schrift: Die Lupe verdeckte die kleine Runde. Dort nennt der Satz die Stelle, die Lupe kommt erst beim Antippen.
            let marked = typeSize.isAccessibilitySize ? selected : shown
            VStack(alignment: .leading, spacing: 8) {
                GeometryReader { geo in
                    RouteResult(points: pts, index: index, gaps: gaps, selected: selected, lens: marked.flatMap { lens($0, rows: rows) })
                        .contentShape(Rectangle())
                        // Erst waagrecht ziehen oder tippen: Senkrecht scrollt die Seite weiter.
                        .onTapGesture { select(RouteResult.hit($0, points: pts, index: index, size: geo.size), of: rows.count) }
                        .gesture(DragGesture(minimumDistance: 12).onChanged { drag in
                            guard abs(drag.translation.width) > abs(drag.translation.height) || selected != nil else { return }
                            select(RouteResult.hit(drag.location, points: pts, index: index, size: geo.size), of: rows.count)
                        })
                }
                .frame(height: typeSize.isAccessibilitySize ? 180 : mapHeight)
                // Bis an die Bildschirmränder: So ist die Runde ein Zehntel größer.
                .padding(.horizontal, -16)
                if !typeSize.isAccessibilitySize, hasColors(look) { RouteLegend() }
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

    /// Name eines Abschnitts wie in der Tafel: „km 6“, der angefangene letzte „0,4 km“.
    static func splitName(_ i: Int, points: [GeoPoint]) -> String {
        let whole = RouteMath.splits(points, every: Units.unitMeters).count
        guard i >= whole else { return "\(Units.distanceUnit) \(i + 1)" }
        return "\(restLabel(points)) \(Units.distanceUnit)"
    }

    private static func restLabel(_ points: [GeoPoint]) -> String {
        // Wenige Meter mit zwei Stellen, sonst stünde dort „0,0“.
        let rest = RouteBook.restMeters(points, every: Units.unitMeters)
        return rest < 100 ? Units.distanceLive(rest) : Units.distance(rest)
    }

    private func splitText(_ i: Int, row: (today: TimeInterval, best: TimeInterval?)) -> String {
        "\(Self.splitName(i, points: points)) · \(RouteMath.durationText(row.today))"
            + (row.best.map { " · " + Units.gap(RouteMath.shownGap(row.today, $0)) } ?? "")
    }

    private func lens(_ i: Int, rows: [(today: TimeInterval, best: TimeInterval?)]) -> RouteLens? {
        guard rows.indices.contains(i) else { return nil }
        let gap = rows[i].best.map { RouteMath.shownGap(rows[i].today, $0) }
        return RouteLens(split: i, title: Self.splitName(i, points: points), value: gap.map { Units.gap($0) } ?? RouteMath.durationText(rows[i].today),
                         verdict: RouteVerdict.of(gap))
    }

    /// Die Zahlen zu jedem Kilometer, erst auf Wunsch.
    @ViewBuilder private func allSplits(_ look: Look) -> some View {
        DisclosureGroup(isExpanded: $showsAll) {
            VStack(alignment: .leading, spacing: 18) {
                if look.target != nil, compares { splitTable(look.rows) } else { plainSplits }
                elevation
                if shareURL != nil { Text(verbatim: T("share.image") + ": " + T("share.zone")).font(S.text(14)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true) }
            }
            .padding(.top, 10)
        } label: {
            Text(T(Prefs.miles ? "sum.all.mi" : "sum.all.km")).font(S.text(17, weight: .medium)).foregroundStyle(S.ink)
                .frame(minHeight: 44)
        }
        .tint(S.ink)
    }

    /// Tafel: Abschnitt · heute · Abstand · Bestzeit.
    private func splitTable(_ rows: [(today: TimeInterval, best: TimeInterval?)]) -> some View {
        let whole = RouteMath.splits(points, every: Units.unitMeters).count
        return VStack(spacing: 0) {
            HStack {
                Text(Units.distanceUnit).frame(width: column * 0.65, alignment: .leading)
                Text(T("sum.today")).frame(width: column, alignment: .trailing)
                Text(T("sum.gap")).frame(maxWidth: .infinity)
                Text(T("sum.best")).frame(width: column, alignment: .trailing)
            }
            .font(S.text(13, weight: .semibold)).foregroundStyle(S.sub)
            .padding(.horizontal, 12).padding(.vertical, 8)
            ForEach(0..<rows.count, id: \.self) { i in
                Rectangle().fill(S.hair).frame(height: 1)
                HStack {
                    Text(i < whole ? "\(i + 1)" : Self.restLabel(points))
                        .font(S.num(17, bold: false)).frame(width: column * 0.65, alignment: .leading)
                    Text(RouteMath.durationText(rows[i].today)).font(S.num(17)).frame(width: column, alignment: .trailing)
                    gapCell(rows[i].best.map { RouteMath.shownGap(rows[i].today, $0) }).frame(maxWidth: .infinity)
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

    /// Abstand in denselben Farben wie die Runde: Rot als Schrift, Grün als Punkt davor (grüne Schrift wäre auf Weiß nicht lesbar).
    private func gapCell(_ gap: TimeInterval?) -> some View {
        let verdict = RouteVerdict.of(gap)
        return HStack(spacing: 6) {
            if verdict == .faster {
                Circle().fill(S.flag).overlay(Circle().strokeBorder(S.flagEdge, lineWidth: 1)).frame(width: 8, height: 8)
            }
            Text(gap.map { Units.gap($0) } ?? "–").font(S.num(17)).foregroundStyle(verdict == .slower ? S.behind : S.ink)
        }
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

    @MainActor private func makeFiles(_ look: Look) {
        if case .saved(let a) = mode { gpxURL = Export.gpx(a) }
        guard shareURL == nil, points.count > 2 else { return }
        let card = ShareCard(title: look.name ?? sport.title, date: start, points: points, moving: moving, distance: distance,
                             sport: sport, gap: look.gap, index: look.index, gaps: look.gaps)
        shareURL = card.fileURL()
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

    private func saveButton(_ recording: Recording) -> some View {
        VStack(spacing: 10) {
            if failed {
                Text(T("sum.save.failed")).font(S.text(15, weight: .medium)).foregroundStyle(S.ink)
                    .fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, alignment: .leading)
                    // Steht fest unten: Bei sehr großer Schrift bliebe sonst nichts von der Auswertung.
                    .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            }
            Button { save(recording) } label: { Text(T(failed ? "sum.save.again" : "sum.save")) }
                .buttonStyle(StartButtonStyle(height: 56))
        }
        .padding(.horizontal, 16).padding(.top, 16).padding(.bottom, 8)
        .hrFadeAbove()
    }

    private var doneButton: some View {
        Button { onDone() } label: { Text(T("common.done")) }
            .buttonStyle(StartButtonStyle(height: 56))
            .padding(.horizontal, 16).padding(.top, 16).padding(.bottom, 8)
            .hrFadeAbove()
    }

    private func save(_ recording: Recording) {
        let activity: Activity
        do {
            activity = try Library.save(recording, context: context)
        } catch {
            // Nichts löschen, nichts feiern: Die Sicherung bleibt (und wird noch einmal versucht), der Knopf versucht es erneut.
            RunDraft.save(recording)
            failed = true
            Haptics.warning()
            AccessibilityNotification.Announcement(T("sum.save.failed")).post()
            return
        }
        failed = false
        // Ab hier gibt es die Einheit nachweislich: Die Sicherung böte sie sonst nach einem Abbruch noch einmal an.
        RunDraft.clear()
        if let entry = HealthLink.Entry(activity) {
            let context = context
            Task { await HealthLink.write(entry, context: context) }
        }
        Haptics.success()
        core.notePositiveMoment()
        // Ohne Runde gibt es keinen Ring.
        guard let route = routes.first(where: { $0.id == activity.routeID }) ?? Library.route(of: activity, context: context),
              let ring = NewRing.make(activity, on: route, activities: activities, compares: compares) else {
            onDone()
            return
        }
        grow = still ? 1 : 0
        away = still ? 1 : 0
        selected = nil
        showsAll = false
        stored = activity
        ringed = true
        AccessibilityNotification.Announcement([ring.isBest ? T("sum.newbest") : nil, Self.ringName(ring)].compactMap { $0 }.joined(separator: ". ")).post()
        guard !still else { return }
        Task {
            // Einen Moment, damit die Ringe einmal ohne den neuen gezeichnet sind.
            try? await Task.sleep(for: .seconds(0.05))
            withAnimation(.easeOut(duration: 0.4)) { away = 1 }
            withAnimation(.easeInOut(duration: 0.8)) { grow = 1 }
            try? await Task.sleep(for: .seconds(0.8))
            Haptics.tap()
        }
    }

    private var deleteButton: some View {
        Button(T(isNew ? "rec.discard" : "sum.delete"), role: .destructive) {
            let now = mode
            removed = true
            switch now {
            case .saved(let a):
                Library.delete(a, context: context)
            case .new(let recording):
                Library.withdraw(recording, context: context)
                RunDraft.clear()
            }
            onDone()
        }
    }
}

/// Der Ring, den eine gespeicherte Einheit um ihre Runde legt.
struct NewRing {
    var name: String
    var shape: [GeoPoint]
    /// Wie viele Einheiten diese Runde jetzt hat.
    var number: Int
    var rings: [Bool]
    var last: LastRing
    /// Schneller als alle anderen ganzen Läufe dieser Runde.
    var isBest: Bool

    /// Die Einheit liegt immer außen, auch wenn sie nicht die neueste ist (eine nachträglich gespeicherte).
    @MainActor static func make(_ activity: Activity, on route: HomeRoute, activities: [Activity], compares: Bool) -> NewRing? {
        let others = Library.runs(of: route, in: activities).filter { $0.id != activity.id }
        let all = others + [activity], best = Library.best(of: route, in: all)
        var last = LastRing.make(route: route, last: activity, best: best, compares: compares)
        // Zeit und Abstand stehen groß über der Zeichnung.
        last.note = nil
        let isBest = best?.id == activity.id && Library.best(of: route, in: others) != nil
        return NewRing(name: route.name, shape: route.shape, number: all.count,
                       rings: GrowthRings.rings(runs: others.reversed().map(\.id) + [activity.id], best: best?.id), last: last, isBest: isBest)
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
