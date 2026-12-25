import SwiftUI
import SwiftData
import PhotoCore

/// Heute: die wahrscheinlichste Runde groß mit ihren Ringen, die anderen Sportarten als Kapseln, darunter Woche und zwei weitere Runden.
struct TodayView: View {
    let onStart: (Sport, HomeRoute?) -> Void
    /// Der Tag, für den „Woche“ gilt (wechselt um Mitternacht, siehe `AppDay`).
    let today: Date
    @Environment(\.modelContext) private var context
    @Environment(Recorder.self) private var recorder
    @Environment(CoreServices.self) private var core
    @Query(sort: \Activity.start, order: .reverse) private var activities: [Activity]
    @Query(sort: \HomeRoute.created) private var routes: [HomeRoute]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: short && asks ? 12 : 18) {
                Text(T("today.title")).font(S.head(30)).foregroundStyle(S.ink)
                    .accessibilityAddTraits(.isHeader)
                mainCard
                offer
                week
                others
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        // Sehr große Schrift: Der eine wichtige Knopf steht fest über der Menüleiste, statt unter ihr zu verschwinden.
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if typeSize.isAccessibilitySize {
                startButton.padding(.horizontal, 16).padding(.top, 8).padding(.bottom, 12).hrFadeAbove()
            }
        }
        .hrScreen()
        .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { short = $0 > 0 && $0 < 660 }
    }

    /// Kleines iPhone: Die Zeichnung wird niedriger, damit darunter nichts halb hinter der Menüleiste steht.
    @State private var short = false
    private var asks: Bool { offeredRoute != nil }

    private var drawing: CGFloat {
        if typeSize.isAccessibilitySize { return 150 }
        return short ? (asks ? 120 : 190) : 202
    }

    // MARK: Start

    /// Die häufigste Runde (zuerst in der bevorzugten Sportart), sonst ein freier Start.
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var memo = RingMemo()

    private var mainRoute: (sport: Sport, route: HomeRoute?) {
        for sport in [AppRecipe.mainSport] + Sport.allCases {
            if let route = likelyRoute(sport) { return (sport, route) }
        }
        return (AppRecipe.mainSport, nil)
    }

    private var mainCard: some View {
        let (sport, route) = mainRoute
        return VStack(alignment: .leading, spacing: 12) {
            if let route {
                GrowingRoute(route: route, activities: activities, compares: compares).id(route.id)
                    .frame(maxWidth: .infinity).frame(height: drawing)
            } else {
                OpenLoop().frame(maxWidth: .infinity).frame(height: typeSize.isAccessibilitySize ? 120 : 200)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(route?.name ?? sport.title).font(S.head(28)).foregroundStyle(S.ink).lineLimit(2)
                if typeSize.isAccessibilitySize { lastLine(route) } else { ringSentence(sport, route) }
            }
            if !typeSize.isAccessibilitySize { startButton }
            if !recorder.isActive {
                HStack(spacing: 10) {
                    ForEach(Sport.allCases.filter { $0 != sport }) { other in
                        Button { onStart(other, nil) } label: { otherSport(other) }
                            .buttonStyle(.plain)
                            .accessibilityLabel(T("today.start.a11y", other.title))
                    }
                }
            }
            // Etwas Abstand: Auf dem kleinen iPhone ragten sonst nur die Spitzen der Buchstaben über den festen Knopf.
            if typeSize.isAccessibilitySize { ringSentence(sport, route).padding(.top, short ? 24 : 0) }
        }
    }

    /// Eine andere Sportart, halbe Breite. Sehr große Schrift: nur das Wort in höchstens 28 pt, damit beide in eine Reihe passen und kein
    /// Nebenweg die Aussage zur Runde verdrängt.
    @ViewBuilder private func otherSport(_ other: Sport) -> some View {
        let large = typeSize.isAccessibilitySize
        Group {
            if large {
                Text(other.title).font(S.fixed(26, medium: true))
            } else {
                Label(other.title, systemImage: other.symbol).font(S.text(16, weight: .medium))
            }
        }
        .foregroundStyle(S.ink).lineLimit(1)
        .frame(maxWidth: .infinity, minHeight: large ? 56 : 44)
        .background(Capsule().fill(S.tint))
        .contentShape(Capsule())
    }

    /// Sehr große Schrift: In der kleinen Zeichnung hat das Wort zum letzten Lauf keinen Platz, es steht gleich unter dem Namen.
    @ViewBuilder private func lastLine(_ route: HomeRoute?) -> some View {
        if let route {
            let runs = Library.runs(of: route, in: activities), best = Library.best(of: route, in: activities)
            if let note = memo.ring(route, last: runs.first, best: best, compares: compares).note {
                Text(note).font(S.text(15)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Farben je Abschnitt gehören zum Abschnittsvergleich (Plus oder Beispieldaten).
    private var compares: Bool { core.purchases.hasAccess || DemoData.requested }

    private var startButton: some View {
        let (sport, route) = mainRoute
        return Button { onStart(sport, route) } label: {
            Text(recorder.isActive ? T("today.running") : T("today.start.\(sport.rawValue)"))
        }
        .buttonStyle(StartButtonStyle(height: 56))
    }

    /// Was die Ringe sagen; ohne Runde, wie man eine bekommt.
    @ViewBuilder private func ringSentence(_ sport: Sport, _ route: HomeRoute?) -> some View {
        if let route {
            let runs = Library.runs(of: route, in: activities), best = Library.best(of: route, in: activities)
            let ring = memo.ring(route, last: runs.first, best: best, compares: compares)
            let text = Self.ringText(sport, runs: runs.count, hasBest: best != nil, colored: ring.verdicts.contains { $0 != .even },
                                     claimed: best.map { Library.isClaimed($0, on: route) } ?? false)
            // Bei sehr großer Schrift steht das Wort zum letzten Lauf schon als eigene Zeile da (`lastLine`).
            let word = typeSize.isAccessibilitySize ? nil : ring.note
            let spoken: [String?] = [best.map { T("today.best", RouteMath.durationText($0.moving)) }, word, text, Self.spokenRing(ring)]
            Text(text)
                .font(S.text(15)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true)
                // Die Zeiten und die Farben stehen nur in der Zeichnung; VoiceOver sagt sie dazu.
                .accessibilityLabel(spoken.compactMap { $0 }.joined(separator: ". "))
        } else {
            Text(T(sport == .ride ? "today.first.ride" : "today.first.run")).font(S.text(16)).foregroundStyle(S.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Für VoiceOver, was der äußerste Ring zeigt: „langsamer: km 1, 5, 6“.
    static func spokenRing(_ ring: LastRing) -> String? {
        guard ring.isCompared else { return nil }
        func parts(_ verdict: RouteVerdict, _ word: String) -> String? {
            let found = ring.sections.indices.filter { ring.sections[$0] == verdict }
            return found.isEmpty ? nil : "\(word): \(Units.distanceUnit) " + found.map { "\($0 + 1)" }.joined(separator: ", ")
        }
        let words = [parts(.slower, T("sum.slower")), parts(.faster, T("sum.faster"))].compactMap { $0 }
        return words.isEmpty ? nil : words.joined(separator: ". ")
    }

    /// Erklärt die Ringe: „6 Läufe, 6 Ringe. Grün ist deine Bestzeit.“
    /// `colored`: Der äußerste Ring trägt Farben, dann steht dabei, was sie heißen.
    /// `claimed`: Die Bestzeit ist nur nach eigener Angabe die ganze Runde, das steht dabei.
    static func ringText(_ sport: Sport, runs: Int, hasBest: Bool, colored: Bool = false, claimed: Bool = false) -> String {
        let shown = min(runs, GrowthRings.most)
        let times = runs == 1 ? T("count.\(sport.rawValue).one") : T("count.\(sport.rawValue)", runs)
        let rings = runs > shown ? T("today.rings.last", times, shown) : (runs == 1 ? T("today.rings.one", times) : T("today.rings", times, shown))
        guard hasBest else { return rings }
        return rings + " " + T(colored ? "today.rings.outer" : "today.rings.green") + (claimed ? " " + T("today.rings.own") : "")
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
                VStack(alignment: .leading, spacing: short ? 8 : 10) {
                    Text(T("offer.title")).font(S.text(17, weight: .medium)).foregroundStyle(S.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(Self.offerText(route, times: runs.count, length: length, named: route.id != mainRoute.route?.id)).font(S.text(15)).foregroundStyle(S.sub)
                    let row = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
                    row {
                        answer("offer.yes", route, true)
                        answer("offer.no", route, false)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(short ? 14 : 16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: S.radius, style: .continuous).fill(S.card))
            }
        }
    }

    /// `named`: Die Frage gilt nicht der Runde, die groß oben steht, dann nennt der Satz ihren Namen.
    static func offerText(_ route: HomeRoute, times: Int, length: Double, named: Bool) -> String {
        let new = "\(Units.distance(length)) \(Units.distanceUnit)", old = "\(Units.distance(route.length)) \(Units.distanceUnit)"
        let what = new == old ? T("offer.other", times) : T("offer.length", times, new, old)
        return (named ? route.name + ": " : "") + what + " " + T("offer.keeps")
    }

    private func answer(_ key: String, _ route: HomeRoute, _ isNew: Bool) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) { Library.answerOffer(route, isNewRoute: isNew, context: context) }
            Haptics.tick()
        } label: {
            Text(T(key)).font(S.text(16, weight: .medium)).foregroundStyle(S.ink).multilineTextAlignment(.center)
                .padding(.horizontal, 8).padding(.vertical, 6)
                .frame(maxWidth: .infinity, minHeight: 44)
                .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(S.tint))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: Woche

    /// Letzter Tag der Woche, bis zu dem das Ziel gilt.
    static func weekEnd(_ day: Date) -> Date {
        WeekBand.isoCalendar.dateInterval(of: .weekOfYear, for: day)?.end.addingTimeInterval(-3600) ?? day
    }

    private var week: some View {
        let band = Library.weekBand(activities, weekOf: today)
        let sunday = Self.weekEnd(today)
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

    // MARK: Weitere Runden

    /// Höchstens zwei andere Runden, die häufigsten zuerst. Die Runde von oben steht nicht noch einmal da; alle stehen unter „Runden“.
    @ViewBuilder private var others: some View {
        let main = mainRoute.route?.id
        let shown = routes.filter { $0.id != main }
            .map { (route: $0, count: Library.runs(of: $0, in: activities).count) }
            .sorted { $0.count > $1.count }.prefix(2).map(\.route)
        VStack(spacing: 0) {
            ForEach(shown) { route in
                Rectangle().fill(S.hair).frame(height: 1)
                otherRow(route)
            }
        }
    }

    private func otherRow(_ route: HomeRoute) -> some View {
        let last = Library.runs(of: route, in: activities).first
        let best = Library.best(of: route, in: activities)
        let large = typeSize.isAccessibilitySize
        let layout = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 12))
        return Button { onStart(route.sport, route) } label: {
            layout {
                Text(route.name).font(S.text(17, weight: .medium)).foregroundStyle(S.ink)
                    .lineLimit(large ? 2 : 1).multilineTextAlignment(.leading)
                if !large { Spacer(minLength: 0) }
                VStack(alignment: large ? .leading : .trailing, spacing: 0) {
                    Text(best.map { RouteMath.durationText($0.moving) } ?? "–").font(S.num(20)).foregroundStyle(S.ink)
                    if let last {
                        Text(Library.lastText(last, best: best, on: route))
                            .font(S.text(13)).foregroundStyle(S.sub)
                    }
                }
                .lineLimit(1).fixedSize()
            }
            .monospacedDigit()
            .frame(maxWidth: .infinity, minHeight: 60, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Library.spoken(route, in: activities))
    }
}
