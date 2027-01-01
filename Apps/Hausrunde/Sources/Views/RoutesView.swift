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

    /// Eine Zeile der Liste mit allem, was sie zeigt.
    struct Entry: Identifiable {
        let route: HomeRoute
        /// Neueste zuerst.
        let runs: [Activity]
        let best: Activity?
        var id: UUID { route.id }
    }

    /// Alle Zeilen, die häufigste Runde zuerst. Jede Einheit wird dafür nur einmal angesehen, gleich wie viele Runden es gibt.
    static func entries(_ routes: [HomeRoute], _ activities: [Activity], filter: String = "all") -> [Entry] {
        let groups = Dictionary(grouping: activities.filter { $0.routeID != nil }, by: \.routeID)
        return routes.filter { filter == "all" || $0.sportRaw == filter }.map { route in
            let runs = Library.runs(of: route, in: groups[route.id] ?? [])
            return Entry(route: route, runs: runs, best: Library.best(of: route, in: runs))
        }
        .sorted { $0.runs.count > $1.runs.count }
    }

    /// Alle Zeiten der Liste gleich groß: Ist eine über einer Stunde, werden alle etwas kleiner, damit für die Namen Platz bleibt.
    private func timeSize(_ shown: [Entry]) -> CGFloat {
        isNarrow || shown.contains { ($0.best?.moving ?? 0) >= 3600 } ? 26 : 30
    }

    var body: some View {
        // Einmal je Aufbau gerechnet und an die Zeilen gegeben.
        let shown = Self.entries(routes, activities, filter: filter), time = timeSize(shown)
        NavigationStack(path: $path) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    PageTitle(T("routes.title"))
                    if !size.isAccessibilitySize {
                        Text(T("routes.summary", routes.count, activities.filter { $0.routeID != nil }.count))
                            .font(S.text(15)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true)
                    }
                    SegmentRow(items: [("all", T("routes.all")), ("run", T("sport.run")), ("ride", T("sport.ride"))], selection: $filter, menu: true)
                        .padding(.top, 14)
                    if shown.isEmpty {
                        Text(T("routes.empty")).font(S.text(17)).foregroundStyle(S.ink).fixedSize(horizontal: false, vertical: true).padding(.vertical, 20)
                        Hairline()
                    } else if !size.isAccessibilitySize {
                        // Was die große Zeit bedeutet, steht einmal über der Spalte.
                        Text(T("routes.best")).font(S.text(13)).foregroundStyle(S.sub).frame(maxWidth: .infinity, alignment: .trailing)
                            .padding(.top, 14).padding(.bottom, -20).accessibilityHidden(true)
                    }
                    ForEach(shown) { entry in
                        row(entry, timeSize: time, isFirst: entry.id == shown.first?.id)
                        Hairline()
                    }
                    Text(T("routes.footer")).font(S.text(14)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true).padding(.top, 16)
                }
                .padding(.horizontal, 16).padding(.top, 2).padding(.bottom, 16)
            }
            .hrPage()
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
            .navigationDestination(for: UUID.self) { id in
                if let route = routes.first(where: { $0.id == id }) { RouteDetailView(route: route, onStart: onStart) }
            }
        }
        #if DEBUG
        .task {
            // Belegbild „Eine Runde“.
            guard UserDefaults.standard.string(forKey: "shotOpen") == "route" else { return }
            try? await Task.sleep(for: .seconds(0.4))
            path = [DemoData.lakeID]
        }
        #endif
    }

    @State private var path: [UUID] = []
    @State private var width: CGFloat = 0
    private var isNarrow: Bool { width > 0 && width < 350 }
    private var isSmall: Bool { width > 0 && width < 390 }

    private func row(_ entry: Entry, timeSize: CGFloat, isFirst: Bool) -> some View {
        let route = entry.route, runs = entry.runs, best = entry.best
        let last = runs.first
        let large = size.isAccessibilitySize
        let picture = large ? (width < 380 ? CGSize(width: 112, height: 88) : CGSize(width: 150, height: 120)) : (isNarrow ? CGSize(width: 60, height: 64) : (isSmall ? CGSize(width: 80, height: 76) : CGSize(width: 88, height: 80)))
        let space: CGFloat = isNarrow ? 8 : (isSmall ? 11 : 14)
        let lastText = last.map { Library.lastText($0, best: best, on: route) }
        let column = max(TextWidth.of(best.map { RouteMath.durationText($0.moving) } ?? "–", "Jost-Light", timeSize), TextWidth.of(lastText ?? "", "Jost-Regular", 13))
        // Ein langes Wort schrumpft lieber um ein paar Prozent, als dass es zwei Buchstaben in die nächste Zeile schickt.
        let nameSize = Hyphens.size(of: route.name, in: width - 32 - picture.width - 2 * space - column)
        let name = VStack(alignment: .leading, spacing: 0) {
            // Alle Namen gleich groß und ganz; nur ein sehr langer endet nach vier Zeilen, auf dem schmalen iPhone nach sechs.
            Text(verbatim: Hyphens.soft(route.name)).font(large ? S.head(28) : .custom("Jost-Medium", size: nameSize, relativeTo: .body)).foregroundStyle(S.ink)
                .lineLimit(isNarrow ? 6 : 4).multilineTextAlignment(.leading)
            Text("\(Units.distance(route.length)) \(Units.distanceUnit) · \(runs.count)×")
                .font(S.text(14)).foregroundStyle(S.sub)
        }
        let time = VStack(alignment: large ? .leading : .trailing, spacing: 0) {
            if large { Text(T("routes.best")).font(S.text(14)).foregroundStyle(S.sub).padding(.top, 8) }
            Text(best.map { RouteMath.durationText($0.moving) } ?? "–")
                .font(S.light(timeSize)).foregroundStyle(S.ink).monospacedDigit().hrLine(30, 38)
                .lineLimit(1).fixedSize()
            if let lastText {
                Text(lastText).font(S.text(13)).foregroundStyle(S.sub).monospacedDigit()
                    .lineLimit(large ? nil : 1).minimumScaleFactor(0.85)
            }
        }
        return NavigationLink(value: route.id) {
            Group {
                if large {
                    // Bei sehr großer Schrift alles untereinander, bündig am linken Rand.
                    VStack(alignment: .leading, spacing: 6) {
                        RingThumb(route: route, runs: runs, best: best, size: picture)
                        name
                        time
                    }
                    .padding(.top, isFirst ? 12 : 24).padding(.bottom, 24)
                } else {
                    HStack(spacing: space) {
                        RingThumb(route: route, runs: runs, best: best, size: picture)
                        name.frame(maxWidth: .infinity, alignment: .leading).layoutPriority(1)
                        time.fixedSize(horizontal: true, vertical: false)
                    }
                    .padding(.vertical, 8)
                    .frame(minHeight: isNarrow ? 104 : 116)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Library.spoken(route, in: runs))
    }
}

/// Trennt sehr lange Wörter nach den Regeln der gewählten Sprache, statt die Schrift zu verkleinern („Rheinufer-promenade“).
enum Hyphens {
    static func soft(_ text: String, from length: Int = 14) -> String {
        text.split(separator: " ", omittingEmptySubsequences: false).map { word in
            word.count >= length && !word.contains("-") ? soft(word: String(word)) : String(word)
        }
        .joined(separator: " ")
    }

    /// Schriftgröße für einen Namen: 17 pt, bis 15 pt, wenn sein längstes Wort dann in eine Zeile passt.
    static func size(of name: String, in width: CGFloat) -> CGFloat {
        let words = name.split { $0 == " " || $0 == "-" }.map { TextWidth.of(String($0), "Jost-Medium", 17) }
        guard let longest = words.max(), width > 0, longest > width - 1, longest * 15 / 17 <= width - 1 else { return 17 }
        return 17 * (width - 1) / longest
    }

    private static func soft(word: String) -> String {
        let locale = NSLocale(localeIdentifier: LanguageChoice.effective) as CFLocale
        guard CFStringIsHyphenationAvailableForLocale(locale) else { return word }
        let text = word as NSString
        var out = word, before = text.length
        while before > 3 {
            let at = CFStringGetHyphenationLocationBeforeIndex(text as CFString, before, CFRange(location: 0, length: text.length), 0, locale, nil)
            guard at != kCFNotFound, at > 2, at < before else { break }
            // Von hinten nach vorn: Die Stellen davor verschieben sich nicht.
            // Hinten bleiben mindestens vier Buchstaben stehen, nie nur „-de“.
            if text.length - at > 3 { out = (out as NSString).replacingCharacters(in: NSRange(location: at, length: 0), with: "\u{00AD}") }
            before = at
        }
        return out
    }
}

/// Eine Hausrunde: alle Einheiten, umbenennen, auflösen.
struct RouteDetailView: View {
    @Bindable var route: HomeRoute
    let onStart: (Sport, HomeRoute?) -> Void
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var size
    @Query(sort: \Activity.start, order: .reverse) private var activities: [Activity]
    @State private var open: Activity?
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @Environment(UndoCenter.self) private var undo
    @State private var renames = false
    @State private var newName = ""

    var body: some View {
        let runs = Library.runs(of: route, in: activities)
        let best = Library.best(of: route, in: activities)
        let large = size.isAccessibilitySize
        ScrollView {
            // Der Kopf ist immer gebaut, nur die Zeilen erst beim Rollen: Sonst wüsste die Seite nicht, ob ihr Titel noch zu sehen ist.
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    PageTitle(route.name).frame(maxWidth: .infinity, alignment: .leading)
                    Button {
                        newName = route.name
                        renames = true
                    } label: {
                        Image(systemName: "pencil").font(.system(size: 20, weight: .medium)).foregroundStyle(S.ink)
                            .frame(width: 44, height: 44).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .padding(.trailing, -11).padding(.vertical, -6)
                    .accessibilityLabel(T("route.name"))
                }
                .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { [top] bottom in
                    let gone = bottom < top + 6
                    if gone != isScrolled { isScrolled = gone }
                }
                RouteFacts(route: route, count: runs.count, best: best).font(S.text(16)).foregroundStyle(S.sub)
                RouteRings(route: route, runs: runs, best: best, chosen: $chosen).id(route.id)
                    .frame(height: 206)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(TodayView.spoken(route.sport, route, runs: runs, best: best))
                    .accessibilityValue(runs.first { $0.id == chosen }.map { Self.spoken($0, best: best, on: route) } ?? "")
                    .accessibilityAdjustableAction { chosen = Self.next(chosen, in: runs, older: $0 == .decrement) }
                    .padding(.top, 10).padding(.bottom, 14)
                // Neue Gestaltung: „Heute“ nennt die Meter nur, wenn der letzte Lauf weit zurück war; hier stehen sie immer.
                if LookVariant.shown(lookRaw) == .bold, let meters = RouteDuel.of(route, runs: runs, best: best).left {
                    Text(T("duel.left", RouteDuel.metersText(meters))).font(S.text(16)).foregroundStyle(S.ink)
                        .fixedSize(horizontal: false, vertical: true).padding(.bottom, 14)
                }
                Button { onStart(route.sport, route) } label: { Text(T("today.start.\(route.sport.rawValue)")) }
                    .buttonStyle(StartButtonStyle())
                    .padding(.bottom, 12)
                list(Self.years(runs), best: best, large: large)
                Button { dissolve() } label: {
                    Text(T("route.remove")).font(S.text(17, weight: .medium)).foregroundStyle(S.warn)
                        .frame(maxWidth: .infinity, minHeight: 50, alignment: .leading).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.top, 14)
                Text(T("route.remove.footer")).font(S.text(14)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, 16).padding(.bottom, 24)
        }
        .hrPage()
        #if DEBUG
        .task {
            // Belegbild „Ein Ring gewählt“: der wievielte Lauf, 0 = neuester.
            guard let at = DemoData.shot("shotRing").flatMap({ Int($0) }) else { return }
            try? await Task.sleep(for: .seconds(0.4))
            if runs.indices.contains(at) { chosen = runs[at].id }
        }
        #endif
        .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { top = $0 }
        .overlay(alignment: .top) { if isScrolled { Hairline() } }
        .navigationTitle("")
        .toolbar {
            // Beim Rollen bleibt zu sehen, welche Runde das ist.
            ToolbarItem(placement: .principal) {
                Text(verbatim: route.name).font(S.text(17, weight: .semibold)).foregroundStyle(S.ink).lineLimit(1)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .opacity(isScrolled ? 1 : 0).accessibilityHidden(!isScrolled)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .tint(S.ink)
        .sheet(item: $open) { a in SummaryView(mode: .saved(a)) { open = nil } }
        .alert(T("route.name"), isPresented: $renames) {
            TextField(T("route.name"), text: $newName)
            Button(T("sum.save")) {
                let name = newName.trimmingCharacters(in: .whitespacesAndNewlines)
                guard !name.isEmpty else { return }
                route.name = name
                context.keep()
            }
            // Ein leerer Name ließe sich nicht speichern.
            .disabled(newName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            Button(T("common.cancel"), role: .cancel) {}
        }
    }

    /// Ohne Nachfrage: „Rückgängig“ bringt Name, Bestzeit und alle Einheiten der Runde zurück.
    private func dissolve() {
        let copy = RouteBackup(route, activities: activities), context = context
        guard Library.remove(route, context: context) else { return }
        undo.propose(T("undo.route", copy.name)) { try copy.restore(in: context) }
        dismiss()
    }

    /// Der Lauf, dessen Ring gewählt ist.
    @State private var chosen: UUID?

    /// VoiceOver: von Ring zu Ring, nach unten zu den älteren; `runs`: neueste zuerst.
    static func next(_ chosen: UUID?, in runs: [Activity], older: Bool) -> UUID? {
        guard let at = runs.firstIndex(where: { $0.id == chosen }) else { return older ? runs.first?.id : nil }
        let to = older ? min(at + 1, runs.count - 1) : at - 1
        return to < 0 ? nil : runs[to].id
    }

    static func spoken(_ run: Activity, best: Activity?, on route: HomeRoute) -> String {
        [run.start.formatted(.appDate.day().month(.wide).year()), RouteMath.durationText(run.moving),
         delta(run, best: best, on: route) ?? Library.fit(run, on: route).word].compactMap { $0 }.joined(separator: ", ")
    }

    /// „+1:20“ neben der Zeit; nil bei der Bestzeit selbst und wenn es nicht die ganze Runde war.
    static func delta(_ run: Activity, best: Activity?, on route: HomeRoute) -> String? {
        guard let best, best.id != run.id, Library.fit(run, on: route) == .whole else { return nil }
        return Units.gap(RouteMath.shownGap(run.moving, best.moving))
    }

    /// Obere Kante des Inhalts unter der Leiste, und ob der große Titel schon darüber hinausgerollt ist.
    @State private var top: CGFloat = 0
    @State private var isScrolled = false

    /// Die Läufe nach Jahren, das neueste zuerst; `runs`: neueste zuerst.
    static func years(_ runs: [Activity], calendar: Calendar = WeekBand.isoCalendar) -> [(year: Int, runs: [Activity])] {
        var out: [(year: Int, runs: [Activity])] = []
        for run in runs {
            let year = calendar.dateComponents([.year], from: run.start).year ?? 0
            if out.last?.year == year { out[out.count - 1].runs.append(run) } else { out.append((year: year, runs: [run])) }
        }
        return out
    }

    private func list(_ years: [(year: Int, runs: [Activity])], best: Activity?, large: Bool) -> some View {
        LazyVStack(alignment: .leading, spacing: 0) {
            ForEach(years, id: \.year) { one in
                yearLine(one, isOnly: years.count == 1).padding(.top, one.year == years.first?.year ? 4 : 24).padding(.bottom, 4)
                ForEach(one.runs) { a in
                    Hairline()
                    row(a, best: best, large: large)
                }
                Hairline()
            }
        }
    }

    /// „2026 … 48 Läufe“; gibt es nur ein Jahr, steht die Zahl schon oben.
    private func yearLine(_ one: (year: Int, runs: [Activity]), isOnly: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(verbatim: String(one.year)).font(S.text(17, weight: .medium)).foregroundStyle(S.ink)
            Spacer(minLength: 0)
            if !isOnly { Text(TodayView.times(route.sport, one.runs.count)).font(S.text(15)).foregroundStyle(S.sub) }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private func row(_ a: Activity, best: Activity?, large: Bool) -> some View {
        let isBest = a.id == best?.id, isChosen = a.id == chosen
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 14))
        return Button { open = a } label: {
            layout {
                VStack(alignment: .leading, spacing: 0) {
                    Text(a.start.formatted(.appDate.day().month(.abbreviated)))
                        .font(S.text(17, weight: isChosen ? .semibold : .regular)).foregroundStyle(S.ink)
                        .accessibilityLabel(a.start.formatted(.appDate.day().month(.wide).year()))
                    // Warum eine schnelle Zeit nicht die Bestzeit ist, steht dabei.
                    if let why = a.ownWhole == true ? T("sum.own") : Library.fit(a, on: route).word { Text(why).font(S.text(13)).foregroundStyle(S.sub) }
                }
                if !large { Spacer(minLength: 0) }
                if let delta = Self.delta(a, best: best, on: route) {
                    HStack(spacing: 7) {
                        // Derselbe Punkt wie bei der Bestzeit, in Tinte: Das ist der gewählte Ring.
                        if isChosen { Circle().fill(S.ink).frame(width: 9, height: 9) }
                        Text(delta).font(S.text(15)).foregroundStyle(isChosen ? S.ink : S.sub).monospacedDigit()
                    }
                }
                if isBest {
                    HStack(spacing: 7) {
                        Circle().fill(S.flag).frame(width: 9, height: 9).background { Circle().fill(S.flagEdge).padding(-1) }
                        Text(T("routes.best")).font(S.text(14, weight: .medium)).foregroundStyle(S.ink)
                    }
                }
                Text(RouteMath.durationText(a.moving)).font(S.num(18)).foregroundStyle(S.ink).monospacedDigit()
            }
            .padding(.vertical, 4)
            .frame(maxWidth: .infinity, minHeight: 46, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
    }
}
