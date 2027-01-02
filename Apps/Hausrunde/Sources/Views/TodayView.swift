import SwiftUI
import SwiftData
import PhotoCore

/// Heute: die wahrscheinlichste Runde groß mit ihren Ringen, die anderen Sportarten als Kapseln, darunter Woche und zwei weitere Runden.
struct TodayView: View {
    let onStart: (Sport, HomeRoute?) -> Void
    /// Der Tag, für den „Woche“ gilt (wechselt um Mitternacht, siehe `AppDay`).
    let today: Date
    /// „Weitere Runden“ auf dem kleinen iPhone: wechselt zu „Runden“ (neue Gestaltung).
    var onRoutes: () -> Void = {}
    @Environment(\.modelContext) private var context
    @Environment(Recorder.self) private var recorder
    @Query(sort: \Activity.start, order: .reverse) private var activities: [Activity]
    @Query(sort: \HomeRoute.created) private var routes: [HomeRoute]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Neue Gestaltung: Der Name der Runde ist die Überschrift.
                if !showsDuel { PageTitle(T("today.title")) }
                if let route = questioned {
                    question(route)
                } else {
                    main
                    offer
                }
                // Vor der ersten Einheit gibt es keine Woche zu zeigen.
                if !activities.isEmpty { week.padding(.top, weekTop) }
                if questioned != nil { otherSports.padding(.top, 18) }
                // Überall derselbe Abstand (mit der Luft der Zeilen rund 24 pt): Auf dem kleinen iPhone ist der Anfang ohne Rollen zu sehen.
                // Solange eine Frage offen ist, steht nur sie da: Die anderen Runden kommen nach der Antwort zurück und stehen unter „Runden“.
                if !asks {
                    if isNew, isLow, !large { othersRow.padding(.top, 18) } else { others.padding(.top, large ? 28 : (isNew ? 18 : 12)) }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 2).padding(.bottom, 12)
        }
        // Sehr große Schrift: Der wichtige Knopf steht fest über der Menüleiste, statt unter ihr zu verschwinden, die anderen Sportarten gleich
        // darunter. So bleibt, was zur Runde gehört, darüber beisammen.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if large {
                VStack(spacing: 10) {
                    startButton
                    otherSports
                }
                .padding(.horizontal, 16).padding(.top, 8).padding(.bottom, 12).hrFadeAbove()
            }
        }
        .hrPage()
        .onGeometryChange(for: CGSize.self) { $0.size } action: { page = $0 }
        .onAppear { RingSeen.begin(routes.map { (id: $0.id, count: Library.runs(of: $0, in: activities).count) }) }
    }

    @State private var page = CGSize.zero
    /// Kleines iPhone: Die Zeichnung wird niedriger, damit darunter „Weitere Runden“ beginnt.
    private var isLow: Bool { page.height > 0 && page.height < 660 }
    private var isNarrow: Bool { page.width > 0 && page.width < 350 }
    private var asks: Bool { offeredRoute != nil }
    private var large: Bool { typeSize.isAccessibilitySize }

    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Neue Gestaltung (nur in Testversionen): der letzte Lauf gegen die Bestzeit.
    private var isNew: Bool { LookVariant.shown(lookRaw) == .bold }
    /// Erster Tag und offene Frage behalten bei sehr großer Schrift den bisherigen Aufbau.
    private var isBold: Bool { isNew && !large }
    private var showsDuel: Bool { isNew && questioned == nil && mainRoute.route != nil }

    /// So hoch, dass Start, Woche und die weiteren Runden darunter noch ganz zu sehen sind.
    private var duelHeight: CGFloat {
        if large { return isLow ? 170 : 226 }
        if asks { return isLow ? 166 : 200 }
        if isLow { return min(252, max(200, page.height - 331)) }
        guard page.height > 0 else { return 290 }
        return min(290, max(214, page.height - 448))
    }

    private var weekTop: CGFloat {
        if large { return isLow ? 28 : 44 }
        if isNew { return isLow ? 22 : 24 }
        return isLow ? 20 : 22
    }

    private var drawing: CGFloat {
        if large { return isLow ? 150 : 226 }
        if asks { return isLow ? 132 : 186 }
        return isLow ? (isNarrow ? 164 : 172) : 214
    }

    // MARK: Start

    @Environment(\.dynamicTypeSize) private var typeSize

    /// Die häufigste Runde (zuerst in der bevorzugten Sportart), sonst ein freier Start.
    private var mainRoute: (sport: Sport, route: HomeRoute?) {
        for sport in [AppRecipe.mainSport] + Sport.allCases {
            if let route = likelyRoute(sport) { return (sport, route) }
        }
        // Neue Gestaltung: Die erste Strecke zählt nur in ihrer Sportart ein zweites Mal.
        if isBold, let first = FirstDaySteps.track(in: activities) { return (first.sport, nil) }
        return (AppRecipe.mainSport, nil)
    }

    private var main: some View {
        let (sport, route) = mainRoute
        let runs = route.map { Library.runs(of: $0, in: activities) } ?? []
        let best = route.flatMap { Library.best(of: $0, in: activities) }
        return VStack(alignment: .leading, spacing: 0) {
            if isNew, let route {
                duelMain(sport, route, runs: runs, best: best)
            } else if isBold {
                FirstDaySteps(track: FirstDaySteps.track(in: activities), isLow: isLow)
            } else {
                usualMain(sport, route, runs: runs, best: best)
            }
            if !large {
                startButton.padding(.top, isLow && (asks || isNarrow || showsDuel) ? 12 : 16)
                otherSports.padding(.top, 10)
            }
        }
    }

    @ViewBuilder
    private func usualMain(_ sport: Sport, _ route: HomeRoute?, runs: [Activity], best: Activity?) -> some View {
        Group {
            if let route {
                RouteRings(route: route, runs: runs, best: best).id(route.id)
                    .frame(height: drawing)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Self.spoken(sport, route, runs: runs, best: best))
            } else {
                OpenLoop().frame(maxWidth: .infinity).frame(height: large ? 150 : ((isLow ? 190 : 214) + (activities.isEmpty ? 40 : 0)))
            }
        }
        .padding(.top, isLow ? 6 : (large ? 20 : 14)).padding(.bottom, isLow ? (asks ? 6 : 10) : (large ? 24 : 10))
        if route != nil, let best, !asks { ringLegend(isBestLast: runs.first?.id == best.id) }
        name(route)
        usualFacts(sport, route, runs: runs, best: best)
    }

    // MARK: Neue Gestaltung

    /// Name und Länge, der Vergleich in der eigenen Runde, darunter die Vorbehalte zur Bestzeit.
    @ViewBuilder
    private func duelMain(_ sport: Sport, _ route: HomeRoute, runs: [Activity], best: Activity?) -> some View {
        let whole = RouteDuel.of(route, runs: runs, best: best)
        // Über einer offenen Frage ist für die Balken kein Platz.
        let duel = asks ? whole.withoutMeters : whole
        // Auf dem kleinen iPhone beginnt die Seite gleich unter der Uhrzeit: Dort braucht der Name mehr Luft.
        duelHead(sport, route, count: runs.count).padding(.top, isLow ? 10 : 4)
        RouteDuelView(route: route, runs: runs, best: best, duel: duel, sport: sport, height: duelHeight, isLow: isLow).id(route.id)
            .padding(.top, isLow ? 10 : 14)
        BestNotes(route: route, best: best).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true)
    }

    /// Name und Länge in einer Zeile, wenn beides passt; ein langer Name bekommt die ganze Breite.
    private func duelHead(_ sport: Sport, _ route: HomeRoute, count: Int) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                duelName(route).lineLimit(1).fixedSize()
                Spacer(minLength: 0)
                facts(sport, route, count: count, best: nil).fixedSize()
            }
            VStack(alignment: .leading, spacing: 0) {
                duelName(route).lineLimit(large ? nil : 3).fixedSize(horizontal: false, vertical: true)
                facts(sport, route, count: count, best: nil)
            }
        }
    }

    private func duelName(_ route: HomeRoute) -> some View {
        Text(verbatim: Hyphens.soft(route.name)).font(S.head(30)).foregroundStyle(S.ink).hrLine(30, 36)
            .accessibilityAddTraits(.isHeader)
    }

    /// Was die Ringe heißen, auch für Sehende; VoiceOver liest es schon mit der Zeichnung.
    private func ringLegend(isBestLast: Bool) -> some View {
        Text(T(isBestLast ? "today.rings.green" : "today.rings.outer")).font(S.text(14)).foregroundStyle(S.sub)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.bottom, 4)
            .accessibilityHidden(true)
    }

    private func name(_ route: HomeRoute?) -> some View {
        Text(route?.name ?? T("today.first.title")).font(S.head(28)).foregroundStyle(S.ink).hrLine(28, 34).lineLimit(3)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func usualFacts(_ sport: Sport, _ route: HomeRoute?, runs: [Activity], best: Activity?) -> some View {
        // Schmales iPhone: eine Stufe kleiner, damit „7,4 km · 6 Läufe“ in einer Zeile bleibt.
        Group {
            facts(sport, route, count: runs.count, best: best)
            if large { lastLine(route, runs: runs, best: best) }
        }
        .dynamicTypeSize(...(isNarrow ? DynamicTypeSize.accessibility3 : .accessibility5))
    }

    @ViewBuilder private var otherSports: some View {
        if !recorder.isActive {
            HStack(spacing: 10) {
                ForEach(Sport.allCases.filter { $0 != mainRoute.sport }) { other in
                    Button { onStart(other, nil) } label: { otherSport(other) }
                        .buttonStyle(.plain)
                        .accessibilityLabel(isBold ? T("today.start.\(other.rawValue)") : T("today.start.a11y", other.title))
                }
            }
        }
    }

    /// Eine andere Sportart, halbe Breite. Sehr große Schrift: nur das Wort in höchstens 28 pt, damit beide in eine Reihe passen.
    @ViewBuilder private func otherSport(_ other: Sport) -> some View {
        Group {
            if large {
                Text(other.title).font(S.fixed(26, medium: true))
            } else if isNew {
                // „Fahrt starten“ statt „Rad“: Es ist ein Start, kein Umschalter. Lange Wörter stehen ohne Zeichen.
                let title = T("today.start.\(other.rawValue)")
                ViewThatFits(in: .horizontal) {
                    Label(title, systemImage: other.symbol).fixedSize()
                    Text(title)
                }
                .font(S.text(16, weight: .medium))
            } else {
                Label(other.title, systemImage: other.symbol).font(S.text(16, weight: .medium))
            }
        }
        .foregroundStyle(S.ink).lineLimit(1).minimumScaleFactor(0.7)
        .padding(.horizontal, 8)
        .frame(maxWidth: .infinity, minHeight: large ? 50 : 44)
        .background(Capsule().fill(S.tint))
        .contentShape(Capsule())
    }

    /// Eine graue Zeile: „7,4 km · 6 Läufe“. Ohne Runde steht hier, wie man eine bekommt.
    @ViewBuilder private func facts(_ sport: Sport, _ route: HomeRoute?, count: Int, best: Activity?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if let route {
                RouteFacts(route: route, count: count, best: best)
            } else {
                Text(T(sport == .ride ? "today.first.ride" : "today.first.run")).font(S.text(18)).foregroundStyle(S.ink)
            }
        }
        .font(S.text(16)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true)
    }

    static func times(_ sport: Sport, _ count: Int) -> String {
        count == 1 ? T("count.\(sport.rawValue).one") : T("count.\(sport.rawValue)", count)
    }

    /// Sehr große Schrift: Neben den Ringen hat das Wort zum letzten Lauf keinen Platz, es steht unter Länge und Zahl der Läufe, der
    /// Abstand in derselben Farbe wie sonst neben den Ringen.
    @ViewBuilder private func lastLine(_ route: HomeRoute?, runs: [Activity], best: Activity?) -> some View {
        if let route, let last = runs.first {
            Text(Self.lastLine(last, best: best, on: route)).font(S.text(16)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true)
        }
    }

    static func lastLine(_ last: Activity, best: Activity?, on route: HomeRoute) -> AttributedString {
        var text = AttributedString(Library.lastText(last, best: best, on: route))
        if let word = RingWord.words(best: best, last: last, on: route).last, word.isSlower, let range = text.range(of: word.value) {
            text[range].foregroundColor = S.behind
        }
        return text
    }

    private var startButton: some View {
        let (sport, route) = mainRoute
        return Button { onStart(sport, route) } label: {
            Text(recorder.isActive ? T("today.running") : T("today.start.\(sport.rawValue)"))
        }
        .buttonStyle(StartButtonStyle(height: 56))
    }

    /// Für VoiceOver, was nur die Zeichnung zeigt: Bestzeit, letzter Lauf und was die Ringe heißen.
    static func spoken(_ sport: Sport, _ route: HomeRoute, runs: [Activity], best: Activity?) -> String {
        let last = runs.first.flatMap { $0.id == best?.id ? nil : Library.lastText($0, best: best, on: route) }
        let text = ringText(sport, runs: runs.count, hasBest: best != nil, outside: last != nil, claimed: best.map { Library.isClaimed($0, on: route) } ?? false)
        return [best.map { T("today.best", RouteMath.durationText($0.moving)) }, last, runs.isEmpty ? nil : text].compactMap { $0 }.joined(separator: ". ")
    }

    /// Für VoiceOver nach dem Speichern, was der äußerste Ring zeigt: „langsamer: km 1, 5, 6“.
    static func spokenRing(_ ring: LastRing) -> String? {
        guard ring.isCompared else { return nil }
        func parts(_ verdict: RouteVerdict, _ word: String) -> String? {
            let found = ring.sections.indices.filter { ring.sections[$0] == verdict }
            return found.isEmpty ? nil : "\(word): \(Units.distanceUnit) " + found.map { "\($0 + 1)" }.joined(separator: ", ")
        }
        let words = [parts(.slower, T("sum.slower")), parts(.faster, T("sum.faster")), parts(.unknown, T("sum.none"))].compactMap { $0 }
        return words.isEmpty ? nil : words.joined(separator: ". ")
    }

    /// Erklärt die Ringe: „6 Läufe, 6 Ringe. Grün ist deine Bestzeit.“ Ältere als die letzten acht liegen als feine Linien innen.
    /// `outside`: Der äußerste Ring ist nicht die Bestzeit, dann steht dabei, was er ist.
    /// `claimed`: Die Bestzeit ist nur nach eigener Angabe die ganze Runde, das steht dabei.
    static func ringText(_ sport: Sport, runs: Int, hasBest: Bool, outside: Bool = false, claimed: Bool = false) -> String {
        let shown = min(runs, RingStyle.today.single), times = Self.times(sport, runs)
        let rings = runs > shown ? T("today.rings.last", times, shown) : (runs == 1 ? T("today.rings.one", times) : T("today.rings", times, shown))
        guard hasBest else { return rings }
        return rings + " " + T(outside ? "today.rings.outer" : "today.rings.green") + (claimed ? " " + T("today.rings.own") : "")
    }

    /// Die am häufigsten genutzte Runde dieser Sportart (für „Seerunde wahrscheinlich“).
    private func likelyRoute(_ sport: Sport) -> HomeRoute? {
        let counts = Dictionary(grouping: activities.filter { $0.sport == sport && $0.routeID != nil }, by: { $0.routeID! })
            .mapValues(\.count)
        guard let top = counts.max(by: { $0.value < $1.value })?.key else { return nil }
        return routes.first { $0.id == top }
    }

    // MARK: Neue Runde?

    /// Ruhige Frage im Ablauf der Seite, kein Fenster darüber. Sie bleibt stehen, bis jemand antwortet, und kommt je Strecke einmal.
    private var offeredRoute: HomeRoute? { routes.first { $0.offer != nil && Library.offered($0, in: activities).count > 1 } }

    @ViewBuilder private var offer: some View {
        if let route = offeredRoute {
            let runs = Library.offered(route, in: activities)
            if let length = route.offer, runs.count > 1 {
                VStack(alignment: .leading, spacing: 0) {
                    Hairline().padding(.bottom, isLow ? 12 : 18)
                    Text(T("offer.title")).font(S.text(17, weight: .medium)).foregroundStyle(S.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(Self.offerText(route, times: runs.count, length: length, named: route.id != mainRoute.route?.id)).font(S.text(15)).foregroundStyle(S.sub)
                    // Beide Knöpfe immer gleich hoch: Passt eine Antwort nicht in die halbe Breite, stehen sie untereinander.
                    let row = large || !Self.answersFit(page.width - 32, size: answerSize) ? AnyLayout(VStackLayout(spacing: large ? 10 : 8)) : AnyLayout(HStackLayout(spacing: 10))
                    row {
                        answer("offer.yes", route, true).buttonStyle(OutlineButtonStyle())
                        answer("offer.no", route, false).buttonStyle(OutlineButtonStyle())
                    }
                    .padding(.top, 12)
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, isLow ? 14 : 22)
            }
        }
    }

    /// Neue Gestaltung: Gilt die Frage der Runde, die sonst groß oben steht, ist sie selbst das Bild der Seite.
    private var questioned: HomeRoute? {
        guard isBold, let route = offeredRoute, route.offer != nil, route.id == mainRoute.route?.id else { return nil }
        return route
    }

    @State private var pictureSpeaks = true

    /// Bild, Frage, die beiden Antworten als ein Paar, dann der Start. Die anderen Sportarten stehen erst unter der Woche.
    private func question(_ route: HomeRoute) -> some View {
        let odd = Library.offered(route, in: activities)
        let best = Library.best(of: route, in: activities)
        let sentence = Self.offerText(route, times: odd.count, length: route.offer ?? route.length, named: false)
        let lines = Self.offerLines(route, times: odd.count, length: route.offer ?? route.length)
        let sideBySide = Self.answersFit(page.width - 32, size: answerSize)
        let row = sideBySide ? AnyLayout(HStackLayout(spacing: 10)) : AnyLayout(VStackLayout(spacing: 8))
        return VStack(alignment: .leading, spacing: 0) {
            OfferDrawing(route: route, runs: odd, lines: lines, tilt: isLow ? 0.58 : 0.66, showsWords: $pictureSpeaks)
                .frame(height: isLow ? 140 : 184)
                .padding(.top, isLow ? 2 : 8).padding(.bottom, isLow ? 6 : 12)
            Text(T("offer.title")).font(S.head(isLow ? 23 : 27)).foregroundStyle(S.ink).hrLine(27, 34)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            // Zur Antwort gehört nur, um welche Runde es geht und was mit ihrer Bestzeit wird; Länge und Zahl der Läufe stehen danach wieder da.
            Group {
                Text(verbatim: Self.questionLine(route, best: best))
                BestNotes(route: route, best: best)
                Text(verbatim: lines != nil && pictureSpeaks ? T("offer.keeps") : sentence)
                    .accessibilityLabel(sentence)
            }
            .font(S.text(16)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true)
            row {
                answer("offer.yes", route, true).buttonStyle(AnswerButtonStyle())
                answer("offer.no", route, false).buttonStyle(AnswerButtonStyle())
            }
            .padding(.top, isLow ? 10 : 14)
            startButton.padding(.top, isLow ? 14 : 20)
        }
    }

    /// „Seerunde · Bestzeit 39:43“
    static func questionLine(_ route: HomeRoute, best: Activity?) -> String {
        guard let best else { return route.name }
        return route.name + " · " + T("today.best", RouteMath.durationText(best.moving))
    }

    /// „3-mal 6,9 km“ und „statt 7,4 km“ für das Bild; nil bei gleich langen Strecken.
    static func offerLines(_ route: HomeRoute, times: Int, length: Double) -> (head: String, tail: String)? {
        let new = "\(Units.distance(length)) \(Units.distanceUnit)", old = "\(Units.distance(route.length)) \(Units.distanceUnit)"
        return new == old ? nil : OfferPicture.lines(T("offer.length", times, new, old), after: new)
    }

    /// `named`: Die Frage gilt nicht der Runde, die groß oben steht, dann nennt der Satz ihren Namen.
    static func offerText(_ route: HomeRoute, times: Int, length: Double, named: Bool) -> String {
        let new = "\(Units.distance(length)) \(Units.distanceUnit)", old = "\(Units.distance(route.length)) \(Units.distanceUnit)"
        let what = new == old ? T("offer.other", times) : T("offer.length", times, new, old)
        return (named ? route.name + ": " : "") + what + " " + T("offer.keeps")
    }

    @ScaledMetric(relativeTo: .subheadline) private var answerSize = 16.0

    /// Passen beide Antworten in Kapseln mit je 10 pt Rand einzeilig nebeneinander?
    static func answersFit(_ width: CGFloat, size: CGFloat) -> Bool {
        let widest = ["offer.yes", "offer.no"].map { TextWidth.of(T($0), "Jost-Medium", size) }.max() ?? 0
        return widest + 21 <= (width - 10) / 2
    }

    private func answer(_ key: String, _ route: HomeRoute, _ isNew: Bool) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) { Library.answerOffer(route, isNewRoute: isNew, context: context) }
            Haptics.tick()
        } label: {
            Text(T(key))
        }
    }

    // MARK: Woche

    /// Letzter Tag der Woche, bis zu dem das Ziel gilt.
    static func weekEnd(_ day: Date) -> Date {
        WeekBand.isoCalendar.dateInterval(of: .weekOfYear, for: day)?.end.addingTimeInterval(-3600) ?? day
    }

    /// „noch 14,4 km bis Sonntag“ oder „Wochenziel geschafft“.
    static func goalText(_ band: WeekBand, today: Date) -> String {
        if band.missing < 0.05 { return T("today.goal.done") }
        let sunday = weekEnd(today).formatted(.appDate.weekday(.wide))
        return T("today.goal.left", Units.distance(band.missing * Units.unitMeters), Units.distanceUnit, sunday)
    }

    private var week: some View {
        let band = Library.weekBand(activities, weekOf: today)
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))
        // Neue Gestaltung: „Wochenziel geschafft“ ist selbst die Überschrift statt einer Zeile mehr.
        let isDone = isBold && band.missing < 0.05
        return VStack(alignment: .leading, spacing: 0) {
            layout {
                Text(isDone ? Self.goalText(band, today: today) : T("today.week")).font(S.text(17, weight: .medium)).foregroundStyle(S.ink)
                    .lineLimit(isDone ? 1 : nil).minimumScaleFactor(isDone ? 0.7 : 1)
                    .accessibilityAddTraits(.isHeader)
                if !large { Spacer(minLength: 0) }
                Text("\(Units.distance(band.total * Units.unitMeters)) / \(Units.distance(band.goalKm * Units.unitMeters)) \(Units.distanceUnit)")
                    .font(S.num(20, bold: false)).foregroundStyle(S.ink)
                    .monospacedDigit().hrLine(20, 24)
                    .layoutPriority(isDone ? 1 : 0)
            }
            GeometryReader { geo in
                Capsule().fill(S.track)
                    .overlay(alignment: .leading) {
                        if band.goalShare > 0 { Capsule().fill(S.ink).frame(width: max(8, geo.size.width * band.goalShare)) }
                    }
            }
            .frame(height: 8)
            .padding(.top, 4).padding(.bottom, 6)
            .accessibilityElement()
            .accessibilityLabel(T("week.a11y", Units.distance(band.total * Units.unitMeters), Units.distanceUnit,
                                  Units.distance(band.goalKm * Units.unitMeters)))
            // Neue Gestaltung: Was noch fehlt, steht unter „Verlauf“; hier nur, wenn es geschafft ist (sehr große Schrift: als eigene Zeile).
            if !isNew || (large && band.missing < 0.05) {
                Text(Self.goalText(band, today: today)).font(S.text(15)).foregroundStyle(S.sub)
            }
        }
    }

    // MARK: Weitere Runden

    /// Höchstens zwei andere Runden, die häufigsten zuerst. Die Runde von oben steht nicht noch einmal da; alle stehen unter „Runden“.
    @ViewBuilder private var others: some View {
        let main = mainRoute.route?.id
        let shown = routes.filter { $0.id != main }
            .map { (route: $0, count: Library.runs(of: $0, in: activities).count) }
            .sorted { $0.count > $1.count }.prefix(2).map(\.route)
        if !shown.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(T("today.others")).font(S.text(17, weight: .medium)).foregroundStyle(S.ink).accessibilityAddTraits(.isHeader)
                    // Was die Zeit in der Zeile bedeutet, steht einmal darüber, bei sehr großer Schrift in jeder Zeile.
                    if !large {
                        Spacer(minLength: 0)
                        Text(T("routes.best")).font(S.text(13)).foregroundStyle(S.sub).accessibilityHidden(true)
                    }
                }
                .padding(.bottom, large ? 10 : 2)
                ForEach(shown) { route in
                    Hairline()
                    otherRow(route)
                }
            }
        }
    }

    /// Kleines iPhone, neue Gestaltung: eine Zeile, die zu „Runden“ führt.
    @ViewBuilder private var othersRow: some View {
        let count = routes.filter { $0.id != mainRoute.route?.id }.count
        if count > 0 {
            Button(action: onRoutes) {
                VStack(spacing: 0) {
                    Hairline()
                    HStack(spacing: 10) {
                        Text(T("today.others")).font(S.text(17, weight: .medium)).foregroundStyle(S.ink)
                        Spacer(minLength: 0)
                        Text(verbatim: "\(count)").font(S.text(17)).foregroundStyle(S.sub)
                        Chevron()
                    }
                    .frame(minHeight: 44)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("\(T("today.others")), \(count)")
        }
    }

    private func otherRow(_ route: HomeRoute) -> some View {
        let runs = Library.runs(of: route, in: activities), last = runs.first
        let best = Library.best(of: route, in: activities)
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: isNarrow ? 8 : 12))
        let isShort = isNew && !large
        let picture = large ? CGSize(width: 100, height: 76) : (isShort ? CGSize(width: 50, height: 42) : CGSize(width: 54, height: 50))
        return Button { onStart(route.sport, route) } label: {
            layout {
                RingThumb(route: route, runs: runs, best: best, size: picture, style: .mini)
                Text(verbatim: Hyphens.soft(route.name)).font(S.text(17, weight: .medium)).foregroundStyle(S.ink)
                    .lineLimit(2).multilineTextAlignment(.leading)
                if !large { Spacer(minLength: 0) }
                VStack(alignment: large ? .leading : .trailing, spacing: 0) {
                    if large { Text(T("routes.best")).font(S.text(13)).foregroundStyle(S.sub) }
                    Text(best.map { RouteMath.durationText($0.moving) } ?? "–").font(S.num(20)).foregroundStyle(S.ink).hrLine(20, 25)
                    // Neue Gestaltung: Der letzte Lauf jeder Runde steht unter „Runden“.
                    if let last, !isShort {
                        Text(Library.lastText(last, best: best, on: route))
                            .font(S.text(13)).foregroundStyle(S.sub)
                    }
                }
                .lineLimit(1).fixedSize()
            }
            .monospacedDigit()
            .padding(.vertical, large ? 16 : 0)
            .frame(maxWidth: .infinity, minHeight: isShort ? 46 : 60, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Library.spoken(route, in: activities))
    }
}

/// „7,4 km · 6 Läufe“; gilt die Bestzeit nur nach eigener Angabe, steht das darunter.
struct RouteFacts: View {
    let route: HomeRoute
    let count: Int
    let best: Activity?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            let length = "\(Units.distance(route.length)) \(Units.distanceUnit)"
            if count == 0 {
                Text(length)
            } else {
                // Passt beides nicht in eine Zeile, steht jede Angabe ganz in ihrer eigenen.
                ViewThatFits(in: .horizontal) {
                    Text(verbatim: length + " · " + TodayView.times(route.sport, count)).lineLimit(1)
                    VStack(alignment: .leading, spacing: 0) {
                        Text(verbatim: length)
                        Text(verbatim: TodayView.times(route.sport, count))
                    }
                }
            }
            BestNotes(route: route, best: best)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Vorbehalte zur Bestzeit: nach eigener Angabe oder laut GPS etwas zu kurz.
struct BestNotes: View {
    let route: HomeRoute
    let best: Activity?

    @ViewBuilder var body: some View {
        if let best, Library.isClaimed(best, on: route) { Text(T("today.rings.own")).font(S.text(14)) }
        // Ihr fehlt laut GPS ein kleines Stück: Das steht überall dabei, wo mit ihr verglichen wird.
        if let best, let meters = Library.missing(best, on: route) { Text(T("best.short", meters)).font(S.text(14)) }
    }
}
