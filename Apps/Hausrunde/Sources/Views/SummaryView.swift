import SwiftUI
import SwiftData
import PhotoCore

/// Auswertung „Die Runde ist die Auswertung“: Gesamtzeit groß, Abstand zur Bestzeit, die Runde je Kilometer gefärbt,
/// Zahlen je Kilometer und Höhenprofil eingeklappt, „Speichern“ fest unten. Gespeicherte Einheiten haben denselben Fuß mit „Fertig“.
/// War der Lauf nicht die ganze Runde, steht ein Satz mit dem Grund da, und die Zeichnung zeigt, welches Stück fehlt.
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
    /// 0…1: So weit ist der neue Ring herum (`-shotGrow` nur für ein Bildschirmfoto mittendrin), und so weit ist die Zeichnung der Kilometer verschwunden.
    @State private var grow = DemoData.shot("shotGrow").flatMap { Double($0) } ?? 1
    @State private var away = 1.0
    @Environment(\.accessibilityReduceMotion) private var still

    init(mode: Mode, fresh: Bool = false, onDone: @escaping () -> Void) {
        given = mode
        self.fresh = fresh
        self.onDone = onDone
        _ringed = State(initialValue: fresh)
    }

    private var mode: Mode { stored.map { .saved($0) } ?? given }

    @Environment(\.modelContext) private var context
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(CoreServices.self) private var core
    @Query(sort: \Activity.start, order: .reverse) private var activities: [Activity]
    @Query(sort: \HomeRoute.created) private var routes: [HomeRoute]
    @State private var confirmDelete = false
    @Environment(UndoCenter.self) private var undo
    /// Eine Angabe oder das Löschen ließ sich nicht sichern.
    @State private var isUnsaved = false
    @State private var shareURL: URL?
    @State private var gpxURL: URL?
    /// Bild oder GPX ließ sich nicht schreiben. Der Punkt zum Teilen bleibt dann stehen und sagt es.
    @State private var shareFailed = false
    @State private var gpxFailed = false
    @Environment(\.scenePhase) private var scenePhase
    @State private var selected: Int?
    /// `-shotSplits` nur für Bildschirmfotos.
    @State private var showsAll = UserDefaults.standard.bool(forKey: "shotSplits")
    @State private var showsPlus = false
    /// Puls aus Apple Health, nur gelesen und nur hier gezeigt.
    @State private var pulse = PulseLink.State.nothing

    private var pulsePlace: PulseLink.Place? {
        if case .saved(let a) = mode { return PulseLink.place(of: a) }
        return nil
    }

    private func readPulse() async {
        if DemoData.requested {
            // Bildschirmfoto `-shotPulse YES`: erfundene Werte.
            if DemoData.shot("shotPulse") != nil, let sample = Pulse(average: 148, highest: 171) { pulse = .pulse(sample) }
            return
        }
        pulse = await PulseLink.read(pulsePlace)
    }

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
        case .saved(let a): return memo.points(of: a)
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
        /// So viele Meter fehlen der Bestzeit, gegen die dieser Lauf zurückliegt.
        var bestShort: Int?
        /// Der erste Kilometer hat keinen Vergleich: Das GPS kam spät, und der Startort ist nicht sicher.
        var isStartUnsure = false
        var gap: TimeInterval?
        var index: [Int] = []
        var rows: [(today: TimeInterval, best: TimeInterval?)] = []
        /// Die Runde dieser gespeicherten Einheit und ihr Ring.
        var ring: NewRing?
        /// Länge und Form der Runde, nur wenn der Lauf nicht die ganze war.
        var usual = 0.0
        var whole: [GeoPoint] = []
        var gaps: [TimeInterval?] { rows.map { row in row.best.map { RouteMath.shownGap(row.today, $0) } } }
        /// Der eine Abschnitt, den der Satz nennt: in der Zeichnung als einziger dick.
        var most: Int? { RouteResult.highlight(gaps, total: gap) }
    }

    private final class Memo {
        var key = ""
        var look = Look()
        private var trackKey = ""
        private var track: [GeoPoint] = []

        /// Die Spur einer gespeicherten Einheit, nur einmal gelesen: Sie hat tausende Orte, und beim Ziehen über die Runde wird laufend neu gezeichnet.
        func points(of activity: Activity) -> [GeoPoint] {
            let key = "\(activity.id) \(activity.moving) \(activity.healthRule ?? 0)"
            if trackKey != key {
                track = activity.points
                trackKey = key
            }
            return track
        }
    }
    @State private var memo = Memo()

    private var look: Look {
        var key = "\(routes.count) \(activities.count) \(compares) \(Prefs.miles)"
        if case .saved(let a) = mode { key += " \(a.fitRaw ?? "") \(String(describing: a.ownWhole)) \(a.moving)" }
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
                look.usual = hit.route.length
                look.whole = hit.route.shape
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
                look.usual = route.length
                look.whole = route.shape
                if look.fit == .whole, Library.measured(a, on: route) == .whole { look.shortfall = RouteShortfall.of(points: pts, shape: route.shape) }
                // Ist dieser Lauf die Bestzeit, zählt der Stand vor ihm: verglichen wird mit dem schnellsten früheren ganzen Lauf. Sonst mit der Bestzeit.
                let holds = Library.best(of: route, in: activities + (activities.contains { $0.id == a.id } ? [] : [a]))?.id == a.id
                let others = holds ? activities.filter { $0.start < a.start } : activities
                look.target = Library.target(for: route, activities: others, without: a.id)
                let other = Library.best(of: route, in: others, without: a.id)
                claimed = Library.measured(a, on: route) != .whole || other.map { Library.measured($0, on: route) != .whole } ?? false
                look.ring = NewRing.make(a, on: route, activities: activities, compares: compares)
            }
        }
        if look.target?.bestIsClaimed == true { claimed = true }
        if UserDefaults.standard.bool(forKey: "shotFailed") { look.shortfall = .pauses(40) }
        let best = compares ? look.target?.best ?? [] : []
        let way = best.isEmpty ? RouteMatcher.Direction.same : RouteMatcher.direction(pts, best)
        look.reversed = way == .reversed
        if look.fit != nil, look.fit != .whole, let shape = look.whole.isEmpty ? look.target?.shape : look.whole {
            look.whole = shape
            if look.usual == 0 { look.usual = look.target?.length ?? 0 }
        } else {
            look.whole = []
        }
        // Andere Reihenfolge, etwa eine Acht mit vertauschten Schleifen: Kein Kilometer liegt, wo er bei der Bestzeit lag.
        let mixed = way == nil && look.fit == .whole
        look.index = RouteBook.splitIndex(pts, every: Units.unitMeters)
        // Die Zeilen ergeben immer die Zeit, die groß oben steht. Nur zwei ganze Läufe in derselben Richtung enden am selben Ort: Dann gilt das auch
        // für die Spalte der Bestzeit.
        let even = look.fit == .whole && !claimed && way == .same
        look.rows = RouteBook.compareSplits(today: pts, best: look.reversed || mixed ? [] : best, every: Units.unitMeters, total: moving,
                                            bestTotal: even ? look.target?.bestTime : nil)
        if let target = look.target, compares {
            if look.fit == .whole { look.gap = RouteMath.shownGap(moving, target.bestTime) }
            if look.fit == .whole, (look.gap ?? 0) > 0, target.bestIsClaimed != true {
                look.bestShort = RouteShortfall.of(points: target.best, shape: target.shape).map { RouteShortfall.rounded($0.meters) }
            }
            look.isStartUnsure = look.rows.first?.best == nil && look.rows.contains { $0.best != nil } && !RouteBook.headStart(today: pts, best: best).isSure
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
    /// Platz der Runde: füllt die Höhe, der über „Speichern“ frei ist. Auf dem kleinen iPhone bleibt sie so niedrig, dass Farberklärung und
    /// „Alle Kilometer“ darunter zu sehen sind.
    @State private var mapHeight: CGFloat = 340

    private func fitMap() {
        guard !showsAll, viewport > 0, content > 0, !typeSize.isAccessibilitySize else { return }
        let wanted = min(700, max(ringed || failed ? 150 : 180, (mapHeight + viewport - content).rounded()))
        if abs(wanted - mapHeight) > 1 { mapHeight = wanted }
    }

    var body: some View {
        if removed { Color.clear.hrScreen() } else { page }
    }

    private var page: some View {
        let look = self.look
        return pageBody(look)
    }

    private func pageBody(_ look: Look) -> some View {
        ScrollViewReader { reader in
            scroll(look)
                .onChange(of: failed) { _, now in
                    // Warum es nicht geklappt hat, steht ganz oben.
                    if now { withAnimation(still ? nil : .easeInOut(duration: 0.2)) { reader.scrollTo(Self.top, anchor: .top) } }
                }
        }
    }

    private static let top = "top"

    private func scroll(_ look: Look) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header(look).id(Self.top)
                if typeSize.isAccessibilitySize {
                    // Zuerst das Ergebnis in Worten, dann die Runde und die Zahlen, zuletzt, was die Farben heißen.
                    // Der Satz in 28 pt: So ist darunter auch auf dem kleinen iPhone noch die Runde mit ihrem neuen Ring zu sehen.
                    words(look).dynamicTypeSize(...DynamicTypeSize.accessibility1).padding(.top, 8)
                    result(look).padding(.top, 4)
                    numbers(look).padding(.top, 24)
                    legend(look).padding(.top, 24)
                } else {
                    numbers(look).padding(.top, 4)
                    words(look)
                    result(look)
                    legend(look).padding(.top, 4)
                }
                if look.target != nil, !compares { PlusRow(text: T("sum.plusTeaser")) { showsPlus = true }.padding(.top, 12) }
                if pulse == .ask {
                    Button(T("sum.pulse.ask")) {
                        Task {
                            await HealthPulse().ask()
                            await readPulse()
                        }
                    }
                    .buttonStyle(OutlineButtonStyle(hugs: true)).padding(.top, 12)
                }
                allSplits(look).padding(.top, 6)
            }
            .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 4)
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
            if case .new(let r) = mode { saveButton(r) } else { doneButton }
        }
        .hrScreen()
        .task(id: pulsePlace) { await readPulse() }
        .task(id: isNew) { makeGPX() }
        .task(id: ShareCard.Facts(title: look.name ?? sport.title, moving: moving, gap: look.gap, gaps: look.gaps)) {
            makePicture()
        }
        // Zurück aus den Einstellungen, vielleicht mit freiem Speicher: noch einmal versuchen.
        .onChange(of: scenePhase) { _, phase in if phase == .active { retryFiles() } }
        .fullScreenCover(isPresented: $showsPlus) { PlusView() }
        .confirmationDialog(T("sum.delete.confirm"), isPresented: $confirmDelete, titleVisibility: .visible) { discardButton }
        .saveAlert($isUnsaved)
    }

    private func header(_ look: Look) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 8) {
                title(look.name ?? sport.title).frame(maxWidth: .infinity, alignment: .leading)
                icons
            }
            if failed, isNew { failure.padding(.top, 4).padding(.bottom, typeSize.isAccessibilitySize ? 16 : 6) }
            // Zeit und Abstand gehören in eine Zeile; bei sehr großer Schrift steht der Abstand darunter, nie halb umgebrochen.
            let line = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
                                                    : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
            line {
                Text(RouteMath.durationText(moving)).font(S.num(isNarrow ? 56 : 64)).foregroundStyle(S.ink).monospacedDigit()
                    .minimumScaleFactor(0.6).lineLimit(1).hrLine(64, 76)
                if look.target != nil, compares, let d = look.gap {
                    // Größte Schrift: feste 40 pt, damit darunter noch die Runde ins Bild passt.
                    Text(Units.gap(d)).font(typeSize.isAccessibilitySize ? S.fixed(40, medium: true) : S.num(30))
                        .foregroundStyle(d > 0 ? S.behind : (d < 0 ? S.ahead : S.ink)).monospacedDigit()
                        .lineLimit(1).minimumScaleFactor(0.6)
                }
            }
        }
        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { wide = $0 }
    }

    /// Anzeige „Größerer Text“ (320 pt).
    @State private var wide: CGFloat = 0
    @ScaledMetric(relativeTo: .subheadline) private var bestSize: CGFloat = 13
    private var isNarrow: Bool { wide > 0 && wide < 320 }

    /// Was zur Zahl zu sagen ist: neue Bestzeit, warum ein Lauf nicht zählt, und der eine Satz zur Lupe.
    @ViewBuilder private func words(_ look: Look) -> some View {
        if case .saved(let a) = mode, look.ring != nil, a.ownWhole == true {
            // Eine eigene Angabe steht als solche da und lässt sich zurücknehmen.
            if look.ring?.isBest == true { newBest.padding(.top, 12) }
            plain(T("sum.own")).padding(.top, look.ring?.isBest == true ? 0 : 8)
            if look.ring?.isBest != true {
                if look.reversed { remark(T("sum.reversed")) } else if let sentence = sentence(look) { strong(sentence) }
            }
            Button(T("sum.own.undo")) { claim(a, false) }.buttonStyle(OutlineButtonStyle(hugs: true)).padding(.top, 12)
        } else if let why = look.fit?.why(distance: distance, usual: look.usual) {
            strong(why).padding(.top, 14)
            if case .saved(let a) = mode, look.ring != nil {
                Button(T("sum.own.set")) { claim(a, true) }.buttonStyle(OutlineButtonStyle(hugs: true)).padding(.top, 12)
            }
        } else if look.ring?.isBest == true {
            newBest.padding(.top, 12)
            if look.reversed { remark(T("sum.reversed")) } else if let sentence = sentence(look) { plain(sentence) }
        } else if look.reversed {
            remark(T("sum.reversed")).padding(.top, 8)
        } else if let sentence = sentence(look) {
            strong(sentence).padding(.top, 8)
        }
        if let short = look.shortfall {
            remark(short.text).padding(.top, 4)
            if case .saved(let a) = mode, look.ring != nil, a.ownWhole == nil {
                Button(T("sum.skip")) { skip(a) }.buttonStyle(OutlineButtonStyle(hugs: true)).padding(.top, 8)
            }
        }
        if let meters = look.bestShort { remark(T("best.short", meters)).padding(.top, 4) }
        if look.isStartUnsure { remark(T("sum.unsure", T(Prefs.miles ? "split.mi" : "split.km", 1))).padding(.top, 4) }
        else if showsDots(look) { remark(T("sum.dotted")).padding(.top, 4) }
        if let pause = unknownPause { remark(T("sum.unknownpause", Units.pause(pause))).padding(.top, 4) }
    }

    /// Nur wenn die Zeichnung gerade graue Punkte hat: Der Ring einer neuen Bestzeit ist einfarbig.
    private func showsDots(_ look: Look) -> Bool {
        if showsRing, let ring = look.ring { return ring.last.hasUnknown }
        return look.whole.isEmpty && RouteVerdict.each(look.gaps).contains(.unknown)
    }

    private var newBest: some View {
        Text(T("sum.newbest")).font(S.head(22)).foregroundStyle(S.ink).fixedSize(horizontal: false, vertical: true).accessibilityAddTraits(.isHeader)
    }

    private func strong(_ text: String) -> some View {
        Text(text).font(S.text(17, weight: .medium)).foregroundStyle(S.ink).fixedSize(horizontal: false, vertical: true)
    }

    private func plain(_ text: String) -> some View {
        Text(text).font(S.text(17)).foregroundStyle(S.ink).fixedSize(horizontal: false, vertical: true)
    }

    private func remark(_ text: String) -> some View {
        Text(text).font(S.text(15)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true)
    }

    /// Pause, die in der Zeit steckt, weil Apple Health nicht sagt, wo sie war.
    private var unknownPause: TimeInterval? {
        if case .saved(let a) = mode { return a.unknownPause }
        return nil
    }

    private func claim(_ activity: Activity, _ whole: Bool) {
        if Library.setOwnWhole(activity, whole, context: context) { Haptics.tick() } else { isUnsaved = true }
    }

    /// „Nicht als Bestzeit werten“; „Doch als ganze Runde werten“ nimmt es zurück.
    private func skip(_ activity: Activity) {
        if Library.setNotBest(activity, context: context) { Haptics.tick() } else { isUnsaved = true }
    }

    private var showsRing: Bool { ringed && isWhole }
    /// Nur ganze Läufe legen sich als Ring in Farben um die Runde.
    private var isWhole: Bool { look.fit == .whole }

    /// Zwei Farben: schneller und langsamer. Den grünen Ring nennt sein Wort am Bild, bei neuer Bestzeit der Titel.
    @ViewBuilder private func legend(_ look: Look) -> some View {
        if showsRing, let ring = look.ring {
            if ring.last.isCompared { RouteLegend() }
        } else if hasColors(look) {
            // Nicht die ganze Runde: Farben gibt es erst beim Berühren. Der Platz bleibt frei, damit die Linie dabei nicht unter dem Finger springt.
            let hidden = !look.whole.isEmpty && selected == nil
            RouteLegend().opacity(hidden ? 0 : 1).accessibilityHidden(hidden)
        }
    }

    private func hasColors(_ look: Look) -> Bool { points.count > 2 && look.gaps.contains { $0 != nil } }

    /// Strecke, Tempo, Anstieg und Bestzeit; bei sehr großer Schrift untereinander.
    private func numbers(_ look: Look) -> some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(WrapLayout())
        return layout {
            Text("\(Units.distance(distance)) \(Units.distanceUnit)")
            Text(sport.showsSpeed ? "\(Units.speed(seconds: moving, meters: distance)) \(Units.speedUnit)"
                                  : "\(Units.pace(seconds: moving, meters: distance)) \(Units.paceUnit)")
            Text(T("sum.ascent", Int(RouteBook.ascent(points).rounded())))
            if case .pulse(let found) = pulse { Text(found.text) }
            // Womit verglichen wird, steht dabei: Sonst bliebe „+35 s“ ohne Bezug.
            // Wer schneller war, liest die Zeit davor: Sie ist jetzt nicht mehr die Bestzeit.
            if let target = look.target, compares, let gap = look.gap {
                Text(T(gap < 0 ? "sum.before" : "today.best", RouteMath.durationText(target.bestTime))).foregroundStyle(S.sub)
            }
        }
        .font(S.text(15, weight: .medium)).foregroundStyle(S.ink)
    }

    /// Der eine Satz, der die Lupe erklärt.
    private func sentence(_ look: Look) -> String? {
        Self.sentence(gaps: look.gaps, total: look.gap, whole: RouteMath.splits(points, every: Units.unitMeters).count, rest: Self.restLabel(points))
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
        let day = start.formatted(.appDate.weekday(.abbreviated).day().month(.abbreviated))
        // Größte Schrift: feste 20 pt neben den Symbolen, die Zeit darunter ist die Hauptsache.
        let font = typeSize.isAccessibilitySize ? S.fixed(20, medium: true) : S.text(15, weight: .semibold)
        // Passt es nicht in eine Zeile, steht das Datum darunter, ohne Punkt.
        return ViewThatFits(in: .horizontal) {
            Text(verbatim: name + " · " + day).lineLimit(1)
            VStack(alignment: .leading, spacing: 0) {
                Text(verbatim: name).lineLimit(2)
                Text(verbatim: day).lineLimit(1)
            }
        }
        .font(font).foregroundStyle(S.sub)
        .accessibilityElement(children: .combine)
    }

    /// Teilen, Löschen und bei gespeicherten Einheiten Schließen: kleine Symbole, damit unten nur ein Knopf steht.
    private var icons: some View {
        HStack(spacing: 0) {
            if shareURL != nil || shareFailed, gpxURL != nil || gpxFailed {
                Menu {
                    shareItem(shareURL) { Label(T("share.image"), systemImage: "photo") }
                    shareItem(gpxURL) { Label(T("sum.gpx"), systemImage: "point.topleft.down.to.point.bottomright.curvepath") }
                } label: { icon("square.and.arrow.up") }
                .accessibilityLabel(T("share.image"))
                .accessibilityHint(T("share.zone"))
            } else if shareURL != nil || shareFailed {
                shareItem(shareURL) { icon("square.and.arrow.up") }
                    .accessibilityLabel(T("share.image"))
                    .accessibilityHint(T("share.zone"))
            }
            Button { if case .saved(let a) = mode { delete(a) } else { confirmDelete = true } } label: { icon("trash") }
                .accessibilityLabel(T(isNew ? "rec.discard" : "sum.delete"))
            if !isNew {
                Button { onDone() } label: { icon("xmark") }.accessibilityLabel(T("common.done"))
            }
        }
        .buttonStyle(.plain)
        .padding(.trailing, -12)
    }

    /// Teilt die Datei; fehlt sie, weil sie sich nicht schreiben ließ, versucht Lapio es noch einmal und sagt, wenn es wieder nicht geht.
    @ViewBuilder private func shareItem<Words: View>(_ url: @autoclosure @escaping () -> URL?, @ViewBuilder label: () -> Words) -> some View {
        if let file = url() {
            ShareLink(item: file, label: label)
        } else {
            Button {
                Export.retry({
                    retryFiles()
                    return url()
                }, failed: { isUnsaved = true })
            } label: { label() }
        }
    }

    private func makePicture() {
        guard points.count > 2 else {
            shareURL = nil
            shareFailed = false
            return
        }
        shareURL = card(look).fileURL()
        shareFailed = shareURL == nil
    }

    private func makeGPX() {
        guard case .saved(let activity) = mode else { return }
        gpxURL = Export.gpx(activity)
        gpxFailed = gpxURL == nil
    }

    private func retryFiles() {
        if shareFailed { makePicture() }
        if gpxFailed { makeGPX() }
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
    private var compares: Bool { core.comparesBest }

    /// Die Runde selbst zeigt, wo Zeit gewonnen oder verloren ging. Finger auf der Linie = dieser Kilometer.
    @ViewBuilder private func result(_ look: Look) -> some View {
        if showsRing, let ring = look.ring { newRing(ring, look) } else { kilometers(look) }
    }

    /// Die Zeichnung steht mittig in dem Platz, der zwischen Zahlen und Fuß frei bleibt.
    private func stage<Drawing: View>(most: CGFloat, @ViewBuilder _ drawing: (CGFloat) -> Drawing) -> some View {
        let room = typeSize.isAccessibilitySize ? max(164, min(224, viewport - 330)) : mapHeight
        return drawing(min(most, room - (typeSize.isAccessibilitySize ? 0 : 16))).frame(maxWidth: .infinity).frame(height: room)
    }

    /// Der Lauf als neuer Ring um die Runde. Während er wächst, schrumpft die Zeichnung der Kilometer in die Mitte und verschwindet.
    private func newRing(_ ring: NewRing, _ look: Look) -> some View {
        let name = Self.ringName(ring), mark = look.most.map { Self.splitName($0, points: points) }
        return VStack(alignment: .leading, spacing: 0) {
            stage(most: 300) { height in
                ZStack {
                    if stored != nil, away < 1 {
                        RouteResult(points: points, index: look.index, gaps: look.gaps, most: look.most, showsNumbers: false)
                            .scaleEffect(1 - 0.22 * away).opacity(1 - away)
                    }
                    GeometryReader { geo in
                        RingLoader(plan: ring.plan, size: geo.size, shape: { ring.shape }) {
                            RingDrawing(picture: $0, grow: grow, mark: mark, bestName: ring.isBest ? nil : T("routes.best"), bestSize: min(bestSize, 20))
                        }
                    }
                    .opacity(away)
                }
                .frame(height: height)
            }
            .contentShape(Rectangle())
            .onTapGesture { ringed = false }
            Text(name).font(ring.isBest ? S.text(17, weight: .medium) : S.head(22)).foregroundStyle(S.ink).fixedSize(horizontal: false, vertical: true)
                // Größte Schrift: nicht größer als der Satz darüber.
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([name, TodayView.spokenRing(ring.last)].compactMap { $0 }.joined(separator: ". "))
        .accessibilityHint(T(Prefs.miles ? "sum.all.mi" : "sum.all.km"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { ringed = false }
    }

    /// „Ring 6 auf der Seerunde“. Im Deutschen nur bei einem Wort auf „…runde“, sonst stimmte die Beugung nicht („Ring 5 · Arbeitsweg“).
    static func ringName(_ ring: NewRing) -> String {
        let fits = !ring.name.contains(" ") && ring.name.lowercased().hasSuffix("runde")
        return T(fits ? "sum.ring.round" : "sum.ring", ring.number, ring.name)
    }

    @ViewBuilder private func kilometers(_ look: Look) -> some View {
        if points.count > 2 {
            let pts = points, index = look.index, rows = look.rows, gaps = look.gaps
            let shown = selected ?? look.most
            // Größte Schrift: Die Lupe verdeckte die kleine Runde. Dort nennt der Satz die Stelle, die Lupe kommt erst beim Antippen.
            // War es nicht die ganze Runde, kommen Farben und Lupe auch erst beim Berühren.
            let quiet = typeSize.isAccessibilitySize || !look.whole.isEmpty || !RouteResult.hasRoomForLens(mapHeight - 16)
            let marked = quiet ? selected : shown
            stage(most: 330) { height in
                GeometryReader { geo in
                    RouteResult(points: pts, index: index, gaps: gaps, whole: look.whole, selected: selected, most: look.most,
                                lens: marked.flatMap { lens($0, rows: rows) })
                        .contentShape(Rectangle())
                        // Erst waagrecht ziehen oder tippen: Senkrecht scrollt die Seite weiter.
                        .onTapGesture { select(RouteResult.hit($0, points: pts, whole: look.whole, index: index, size: geo.size), of: rows.count) }
                        .gesture(DragGesture(minimumDistance: 12).onChanged { drag in
                            guard abs(drag.translation.width) > abs(drag.translation.height) || selected != nil else { return }
                            select(RouteResult.hit(drag.location, points: pts, whole: look.whole, index: index, size: geo.size), of: rows.count)
                        })
                }
                .frame(height: height)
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
            VStack(alignment: .leading, spacing: 16) {
                if look.target != nil, compares { splitTable(look.rows) } else { plainSplits(look.rows) }
                elevation
                if shareURL != nil { Text(verbatim: T("share.image") + ": " + T("share.zone")).font(S.text(14)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true) }
            }
            .padding(.top, 4).padding(.bottom, 12)
        } label: {
            Text(T(Prefs.miles ? "sum.all.mi" : "sum.all.km")).font(S.text(17, weight: .medium)).foregroundStyle(S.ink)
                .frame(minHeight: 44)
        }
        .tint(S.ink)
    }

    /// Tafel: Abschnitt · Du · Abstand · Bestzeit, ohne Karte, bündig mit den Rändern.
    private func splitTable(_ rows: [(today: TimeInterval, best: TimeInterval?)]) -> some View {
        let whole = RouteMath.splits(points, every: Units.unitMeters).count
        return VStack(spacing: 0) {
            HStack(spacing: 4) {
                Text(Units.distanceUnit).frame(width: 44, alignment: .leading)
                ForEach(["rec.legend.you", "sum.gap", "sum.best"], id: \.self) { Text(T($0)).frame(maxWidth: .infinity, alignment: .trailing) }
            }
            .font(S.text(13, weight: .medium)).foregroundStyle(S.sub)
            .frame(minHeight: 26)
            ForEach(0..<rows.count, id: \.self) { i in
                Hairline()
                HStack(spacing: 4) {
                    Text(i < whole ? "\(i + 1)" : Self.restLabel(points)).font(S.num(17, bold: false)).frame(width: 44, alignment: .leading)
                    Text(RouteMath.durationText(rows[i].today)).font(S.num(17)).frame(maxWidth: .infinity, alignment: .trailing)
                    gapCell(rows[i].best.map { RouteMath.shownGap(rows[i].today, $0) }).frame(maxWidth: .infinity, alignment: .trailing)
                    Text(rows[i].best.map { RouteMath.durationText($0) } ?? "–").font(S.num(17, bold: false))
                        .foregroundStyle(S.sub).frame(maxWidth: .infinity, alignment: .trailing)
                }
                .foregroundStyle(S.ink).monospacedDigit()
                .frame(minHeight: 39)
                .accessibilityElement(children: .combine)
            }
            Hairline()
        }
        .lineLimit(1).minimumScaleFactor(0.7)
        // Vier Spalten nebeneinander: mehr als die erste Bedienhilfen-Stufe passt nicht auf die Breite.
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// Abstand in denselben Farben wie die Runde; vor „schneller“ steht ein hohler Punkt, wie die hohle Linie.
    private func gapCell(_ gap: TimeInterval?) -> some View {
        let verdict = RouteVerdict.of(gap)
        return HStack(spacing: 7) {
            if verdict == .faster { Circle().strokeBorder(S.ahead, lineWidth: 2.2).frame(width: 10, height: 10) }
            Text(gap.map { Units.gap($0) } ?? "–").font(S.num(17)).foregroundStyle(verdict.color)
        }
    }

    /// Abschnitte ohne Vergleich (gratis, oder ohne Runde).
    private func plainSplits(_ rows: [(today: TimeInterval, best: TimeInterval?)]) -> some View {
        let s = rows.prefix(RouteMath.splits(points, every: Units.unitMeters).count).map(\.today)
        return VStack(alignment: .leading, spacing: 6) {
            if s.isEmpty {
                Text(T("sum.noSplits")).font(S.text(14)).foregroundStyle(S.sub)
            } else {
                FlowRow(items: s.enumerated().map { "\($0.offset + 1) · \(RouteMath.durationText($0.element))" })
            }
        }
    }

    private func card(_ look: Look) -> ShareCard {
        ShareCard(title: look.name ?? sport.title, date: start, points: points, moving: moving, distance: distance,
                  sport: sport, gap: look.gap, index: look.index, gaps: look.gaps, most: look.most)
    }

    private var elevation: some View {
        let profile = RouteBook.elevationProfile(points)
        return Group {
            if profile.count > 2 {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(alignment: .firstTextBaseline) {
                        Text(T("sum.elevation")).font(S.text(15, weight: .medium)).foregroundStyle(S.ink).accessibilityAddTraits(.isHeader)
                        Spacer(minLength: 8)
                        Text(T("sum.ascent", Int(RouteBook.ascent(points).rounded()))).font(S.text(15)).foregroundStyle(S.sub)
                    }
                    ElevationView(profile: profile).frame(height: 64)
                }
            }
        }
    }

    private func saveButton(_ recording: Recording) -> some View {
        Button { save(recording) } label: { Text(T(failed ? "sum.save.again" : "sum.save")) }
            .buttonStyle(StartButtonStyle(height: 56))
            .padding(.horizontal, 16).padding(.top, 10).padding(.bottom, 8)
            .hrFadeAbove()
    }

    /// „Noch nicht gespeichert.“ rot, darunter, was zu tun ist.
    private var failure: some View {
        let text = T("sum.save.failed"), end = text.range(of: ". "), large = typeSize.isAccessibilitySize
        return VStack(alignment: .leading, spacing: 2) {
            Text(verbatim: end.map { String(text[..<$0.lowerBound]) + "." } ?? text).font(large ? S.fixed(24, medium: true) : S.head(17)).foregroundStyle(S.warn)
            if let end { Text(verbatim: String(text[end.upperBound...])).font(large ? S.fixed(20) : S.text(15)).foregroundStyle(S.ink) }
        }
        .fixedSize(horizontal: false, vertical: true).frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var doneButton: some View {
        Button { onDone() } label: { Text(T("common.done")) }
            .buttonStyle(StartButtonStyle(height: 56))
            .padding(.horizontal, 16).padding(.top, 10).padding(.bottom, 8)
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
        // Nicht die ganze Runde: Die Zeichnung bleibt und zeigt, was fehlt.
        let turns = Library.fit(activity, on: route) == .whole
        grow = still || !turns ? 1 : 0
        away = still || !turns ? 1 : 0
        selected = nil
        showsAll = false
        stored = activity
        ringed = turns
        AccessibilityNotification.Announcement([ring.isBest ? T("sum.newbest") : nil, Self.ringName(ring)].compactMap { $0 }.joined(separator: ". ")).post()
        guard !still, turns else { return }
        Task {
            // Einen Moment, damit die Ringe einmal ohne den neuen gezeichnet sind.
            try? await Task.sleep(for: .seconds(0.05))
            withAnimation(.easeOut(duration: 0.4)) { away = 1 }
            withAnimation(.easeInOut(duration: RingDrawing.lap)) { grow = 1 }
            try? await Task.sleep(for: .seconds(RingDrawing.lap))
            Haptics.tap()
        }
    }

    /// Ohne Nachfrage: „Rückgängig“ steht danach über der Menüleiste und bringt die Einheit an ihren alten Platz zurück.
    private func delete(_ activity: Activity) {
        let copy = ActivityBackup(activity), context = context
        removed = true
        guard Library.delete(activity, context: context) else {
            removed = false
            isUnsaved = true
            return
        }
        undo.propose(T("undo.run", copy.title)) { try copy.restore(in: context) }
        onDone()
    }

    /// Eine noch nicht gespeicherte Einheit wäre endgültig weg, deshalb hier die Nachfrage.
    private var discardButton: some View {
        Button(T("rec.discard"), role: .destructive) {
            guard case .new(let recording) = mode else { return }
            removed = true
            Library.withdraw(recording, context: context)
            RunDraft.clear()
            onDone()
        }
    }
}

/// Der Ring, den eine gespeicherte Einheit um ihre Runde gelegt hat. Es gilt der Stand von damals: Spätere Läufe zählen nicht mit.
struct NewRing {
    var name: String
    var shape: [GeoPoint]
    /// Der wievielte Lauf dieser Runde es war.
    var number: Int
    /// Ein Eintrag je Ring von innen (ältester) nach außen (diese Einheit); true = Bestzeit.
    var rings: [Bool]
    var last: LastRing
    /// Die Bestzeit, und es gab davor schon eine.
    var isBest: Bool
    /// Runde und Stand ihrer Strecke, für `RingStore`.
    var id = ""

    @MainActor var plan: RingPlan {
        RingPlan(id: id, count: rings.count, best: rings.firstIndex(of: true), style: .saved, verdicts: last.verdicts, most: last.most, reversed: last.reversed)
    }

    /// Die Einheit liegt immer außen. Ist die Bestzeit erst später gelaufen, liegt ihr Ring trotzdem mit im Bild: Die Farben vergleichen mit ihr.
    @MainActor static func make(_ activity: Activity, on route: HomeRoute, activities: [Activity], compares: Bool) -> NewRing? {
        let others = Library.runs(of: route, in: activities).filter { $0.id != activity.id }
        let earlier = Array(others.filter { $0.start < activity.start }.reversed())
        let best = Library.best(of: route, in: others + [activity])
        var shown = earlier
        if let best, best.id != activity.id, !earlier.contains(where: { $0.id == best.id }) { shown.append(best) }
        var last = LastRing.make(route: route, last: activity, best: best, compares: compares)
        // Zeit und Abstand stehen groß über der Zeichnung.
        last.note = nil
        let isBest = best?.id == activity.id && Library.best(of: route, in: earlier) != nil
        return NewRing(name: route.name, shape: route.shape, number: earlier.count + 1,
                       rings: (shown + [activity]).map { $0.id == best?.id }, last: last, isBest: isBest, id: RingPlan.id(of: route))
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
                    .background(Capsule().fill(S.tint))
            }
        }
    }
}
