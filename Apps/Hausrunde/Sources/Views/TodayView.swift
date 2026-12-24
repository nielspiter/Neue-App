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
            VStack(alignment: .leading, spacing: 18) {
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
                    .frame(maxWidth: .infinity).frame(height: typeSize.isAccessibilitySize ? 150 : 214)
            } else {
                OpenLoop().frame(maxWidth: .infinity).frame(height: typeSize.isAccessibilitySize ? 120 : 200)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(route?.name ?? sport.title).font(S.head(28)).foregroundStyle(S.ink).lineLimit(2)
                if !typeSize.isAccessibilitySize { ringSentence(sport, route) }
            }
            if !typeSize.isAccessibilitySize { startButton }
            if !recorder.isActive {
                let row = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
                row {
                    ForEach(Sport.allCases.filter { $0 != sport }) { other in
                        Button { onStart(other, nil) } label: {
                            Label(other.title, systemImage: other.symbol)
                                .font(S.text(16, weight: .medium)).foregroundStyle(S.ink)
                                .lineLimit(1)
                                .frame(maxWidth: .infinity, minHeight: 44)
                                .background(Capsule().fill(S.tint))
                                .contentShape(Capsule())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("today.start.a11y", other.title))
                    }
                }
            }
            if typeSize.isAccessibilitySize { ringSentence(sport, route) }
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
            let text = Self.ringText(sport, runs: runs.count, hasBest: best != nil, colored: ring.verdicts.contains { $0 != .even })
            let spoken: [String?] = [best.map { T("today.best", RouteMath.durationText($0.moving)) }, ring.note, text, Self.spokenRing(ring, shape: route.shape)]
            let shown: [String?] = [typeSize.isAccessibilitySize ? ring.note.map { $0 + "." } : nil, text]
            // Sehr große Schrift: In der kleinen Zeichnung hat das Wort zum letzten Lauf keinen Platz.
            Text(shown.compactMap { $0 }.joined(separator: " "))
                .font(S.text(15)).foregroundStyle(S.sub).fixedSize(horizontal: false, vertical: true)
                // Die Zeiten und die Farben stehen nur in der Zeichnung; VoiceOver sagt sie dazu.
                .accessibilityLabel(spoken.compactMap { $0 }.joined(separator: ". "))
        } else {
            Text(T(sport == .ride ? "today.first.ride" : "today.first.run")).font(S.text(16)).foregroundStyle(S.sub)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Für VoiceOver, was der äußerste Ring zeigt: „langsamer: km 1, 5, 6“.
    static func spokenRing(_ ring: LastRing, shape: [GeoPoint]) -> String? {
        guard ring.isCompared else { return nil }
        let index = RouteBook.splitIndex(shape, every: Units.unitMeters)
        func parts(_ verdict: RouteVerdict, _ word: String) -> String? {
            let found = Set(zip(index, ring.verdicts).filter { $0.1 == verdict }.map(\.0)).sorted()
            return found.isEmpty ? nil : "\(word): \(Units.distanceUnit) " + found.map { "\($0 + 1)" }.joined(separator: ", ")
        }
        let words = [parts(.slower, T("sum.slower")), parts(.faster, T("sum.faster"))].compactMap { $0 }
        return words.isEmpty ? nil : words.joined(separator: ". ")
    }

    /// Erklärt die Ringe: „6 Läufe, 6 Ringe. Grün ist deine Bestzeit.“
    /// `colored`: Der äußerste Ring trägt Farben, dann steht dabei, was sie heißen.
    static func ringText(_ sport: Sport, runs: Int, hasBest: Bool, colored: Bool = false) -> String {
        let shown = min(runs, GrowthRings.most)
        let times = runs == 1 ? T("count.\(sport.rawValue).one") : T("count.\(sport.rawValue)", runs)
        let rings = runs > shown ? T("today.rings.last", times, shown) : (runs == 1 ? T("today.rings.one", times) : T("today.rings", times, shown))
        guard hasBest else { return rings }
        return colored ? rings + " " + T("today.rings.outer") : rings + " " + T("today.rings.green")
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
    @ViewBuilder private var offer: some View {
        if let route = routes.first(where: { $0.offer != nil && Library.offered($0, in: activities).count > 1 }) {
            let runs = Library.offered(route, in: activities)
            if let length = route.offer, runs.count > 1 {
                VStack(alignment: .leading, spacing: 10) {
                    Text(T("offer.title")).font(S.text(17, weight: .medium)).foregroundStyle(S.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(Self.offerText(route, times: runs.count, length: length)).font(S.text(15)).foregroundStyle(S.sub)
                    let row = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
                    row {
                        answer("offer.yes", route, true)
                        answer("offer.no", route, false)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: S.radius, style: .continuous).fill(S.card))
            }
        }
    }

    static func offerText(_ route: HomeRoute, times: Int, length: Double) -> String {
        let new = "\(Units.distance(length)) \(Units.distanceUnit)", old = "\(Units.distance(route.length)) \(Units.distanceUnit)"
        return (new == old ? T("offer.other", route.name, times) : T("offer.length", route.name, times, new, old)) + " " + T("offer.keeps")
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
