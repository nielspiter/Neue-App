import SwiftUI
import PhotoCore

/// Start „Woche“ (SOLL.md V1, V2): die Pläne der kommenden Tage. Oben die Tagesleiste mit einem Kreispaar je Tag, dann
/// der nächste Plan groß mit Ortsbild, die anderen als Zeilen. Erst der Plan, dann die Person.
struct WeekView: View {
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Gemessene Unterkanten der Pläne und die sichtbare Höhe, siehe `stretch`.
    @State private var edges: [RowEdge] = []
    @State private var viewport: CGFloat = 0

    /// Um so viel wird das Bild des ersten Plans höher (oder flacher), damit über der Leiste eine ganze Zeile endet. Gerechnet wird mit
    /// den Kanten ohne diese Anpassung, deshalb kann sich das Messen nicht selbst anstoßen.
    private var stretch: CGFloat {
        guard !typeSize.isAccessibilitySize else { return 0 }
        return PageFit.stretch(bottoms: edges.map { PageFit.snapped($0.bottom - $0.stretch) }, viewport: PageFit.snapped(viewport))
    }

    private var now: Date { nav.now }
    private var city: City { Cities.city(dating.me.cityID) }
    private var plans: [DatePlan] { dating.weekPlans(now: now, cityID: city.id) }

    /// Offene Pläne gibt es, aber der Filter lässt keinen davon übrig.
    private func filterHidesAll(_ plans: [DatePlan]) -> Bool {
        !plans.contains { $0.status == .open }
            && dating.weekPlans(now: now, cityID: city.id, filtered: false).contains { $0.status == .open }
    }

    var body: some View {
        @Bindable var nav = nav
        let plans = self.plans
        NavigationStack(path: $nav.weekPath) {
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        WeekHeader(city: city, showsMark: !plans.isEmpty)
                        DayBar(plans: plans) { id in
                            withAnimation { proxy.scrollTo(id, anchor: .top) }
                        }
                        if dating.recoveredFromDamage { DamageNotice().padding(.top, 14) }
                        PausedBanner()
                        content(plans)
                    }
                    .padding(.horizontal, Palette.margin)
                    .padding(.bottom, 24)
                    .coordinateSpace(name: RowEdge.space)
                    .onPreferenceChange(RowEdges.self) { edges = $0 }
                }
                .scrollForScreenshots()
                .background {
                    GeometryReader { geo in
                        Color.clear.onChange(of: geo.size.height, initial: true) { _, height in viewport = height }
                    }
                }
            }
            .clearStatusBar()
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: UUID.self) { id in PlanDetailView(planID: id) }
        }
        .tint(Palette.ink)
        .sheet(isPresented: $nav.showFilter) {
            FilterView()
                .environment(dating)
                .environment(nav)
        }
    }

    @ViewBuilder
    private func content(_ plans: [DatePlan]) -> some View {
        if let lead = plans.first {
            LeadPlan(plan: lead, picture: 104 + stretch).reportsBottom(stretch: stretch).id(lead.id)
            ForEach(plans.dropFirst()) { plan in
                Hair()
                PlanRow(plan: plan).reportsBottom(stretch: stretch).id(plan.id)
            }
            // Die eigene Verabredung bleibt immer stehen; passt sonst kein Plan zum Filter, steht das hier.
            if filterHidesAll(plans) {
                Hair()
                NothingFits(city: city, besideAgreed: true)
            }
        } else if dating.hiddenByFilter(now: now, cityID: city.id) > 0 {
            NothingFits(city: city, besideAgreed: false)
        } else {
            NoPlans(city: city)
        }
    }
}

/// Unterkante eines Plans in der Woche und die Anpassung, mit der gerade gezeichnet wurde.
struct RowEdge: Equatable {
    static let space = "week"
    let bottom: CGFloat
    let stretch: CGFloat
}

struct RowEdges: PreferenceKey {
    static let defaultValue: [RowEdge] = []
    static func reduce(value: inout [RowEdge], nextValue: () -> [RowEdge]) { value += nextValue() }
}

private extension View {
    func reportsBottom(stretch: CGFloat) -> some View {
        background {
            GeometryReader { geo in
                Color.clear.preference(key: RowEdges.self,
                                       value: [RowEdge(bottom: geo.frame(in: .named(RowEdge.space)).maxY, stretch: stretch)])
            }
        }
    }
}

/// Titel und die Marke „Beispiele“ (öffnet die Erklärung), rechts der Filter. Wie viele Anfragen noch frei sind, steht dort,
/// wo man anfragt: unter „Mitkommen“.
private struct WeekHeader: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    let city: City
    let showsMark: Bool

    var body: some View {
        let active = dating.filter.activeCount(cityID: city.id)
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(text: T("week.title", city.name)) {
                RoundButton(symbol: "line.3.horizontal.decrease", label: active > 0 ? T("filter.active", active) : T("filter.title"),
                            active: active > 0) { nav.showFilter = true }
                    .accessibilityIdentifier("filterButton")
            }
            if showsMark {
                Button { nav.showCircles = true } label: {
                    Mark(text: T("week.samples"))
                        // Gezeichnet 22 hoch, antippbar 44.
                        .padding(.vertical, 11)
                        .contentShape(Rectangle())
                        .padding(.vertical, -11)
                }
                .buttonStyle(.plain)
                .padding(.top, 1)
                .accessibilityLabel(T("week.samples"))
                .accessibilityHint(T("week.samples.hint"))
                .accessibilityIdentifier("sampleMark")
            }
        }
    }
}

// MARK: Tagesleiste

/// Montag bis Sonntag, heute auf zarter Fläche, je Tag mit Plan ein Kreispaar im wichtigsten Stand. Ein Tipp springt zum ersten Plan des Tages. Stehen
/// schon Pläne in der nächsten Woche, wischt man seitlich weiter.
struct DayBar: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    let plans: [DatePlan]
    let onDay: (UUID) -> Void

    var body: some View {
        let weeks = DayStrip.weeks(now: nav.now, plans: plans.map(\.start))
        Group {
            if typeSize.isAccessibilitySize {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 4) {
                        ForEach(weeks.flatMap { $0 }.filter { !isPast($0) }, id: \.self) { day in
                            cell(day).frame(minWidth: 104)
                        }
                    }
                }
                // Rollt bis an den Bildschirmrand, beginnt aber an derselben Kante wie Titel und Text.
                .contentMargins(.horizontal, Palette.margin, for: .scrollContent)
                .padding(.horizontal, -Palette.margin)
            } else if weeks.count > 1 {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(spacing: 0) {
                        ForEach(weeks, id: \.self) { week in
                            row(week).containerRelativeFrame(.horizontal)
                        }
                    }
                    .scrollTargetLayout()
                }
                .scrollTargetBehavior(.paging)
                .frame(height: plans.isEmpty ? 56 : 74)
            } else if let week = weeks.first {
                row(week)
            }
        }
        .padding(.horizontal, typeSize.isAccessibilitySize ? 0 : -6)
        .padding(.top, 16)
    }

    private func row(_ week: [Date]) -> some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(week, id: \.self) { cell($0).frame(maxWidth: .infinity) }
        }
    }

    private func isPast(_ day: Date) -> Bool { day < Calendar.current.startOfDay(for: nav.now) }

    private func cell(_ day: Date) -> some View {
        let calendar = Calendar.current
        let here = plans.filter { calendar.isDate($0.start, inSameDayAs: day) }
        let today = calendar.isDate(day, inSameDayAs: nav.now)
        let past = isPast(day)
        return Button {
            if let first = here.first {
                Haptics.tick()
                onDay(first.id)
            }
        } label: {
            VStack(spacing: 0) {
                Txt(day.weekdayShort, .foot, today ? Palette.ink : Palette.sub)
                Txt(day.dayPlain, .day, past ? Palette.sub : Palette.ink, weight: today ? .semibold : .regular)
                    .padding(.bottom, 5)
                if !plans.isEmpty { dots(here) }
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .padding(.top, 7)
            .padding(.bottom, 7)
            .background(today ? Palette.soft : Color.clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .disabled(here.isEmpty)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(day, here))
        .accessibilityAddTraits(here.isEmpty ? [] : .isButton)
    }

    private func dots(_ here: [DatePlan]) -> some View {
        let shown = DayStrip.shown(here.count)
        // Bei sehr großer Schrift wachsen Kreise und „+1“ mit dem Tag darüber.
        let large = typeSize.isAccessibilitySize
        let points: CGFloat = large ? TextRole.mark.points(typeSize) : 11
        let circle: CGFloat = large ? points * 0.9 : 13
        return HStack(spacing: large ? 5 : 2) {
            if let state = DayStrip.lead(here.map { dating.state(of: $0, now: nav.now) }) { StateDots(state: state, height: circle) }
            if shown.more > 0 {
                Text(verbatim: "+\(shown.more)").font(Typo.inter(points, .semibold)).foregroundStyle(Palette.sub).fixedSize()
            }
        }
        .frame(height: large ? points * 1.25 : 15)
    }

    /// „Samstag, 30. Januar, 2 Pläne“
    private func spoken(_ day: Date, _ here: [DatePlan]) -> String {
        here.isEmpty ? day.longDay : day.longDay + ", " + P("plans.count", here.count)
    }
}

// MARK: Pläne

/// Der nächste Plan: Ortsbild mit den zwei Kreisen, daneben die Uhrzeit, darunter Titel, Person und ein Knopf.
struct LeadPlan: View {
    @Environment(CoreServices.self) private var core
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    let plan: DatePlan
    /// Höhe des Ortsbilds.
    var picture: CGFloat = 104

    var body: some View {
        let state = dating.state(of: plan, now: nav.now)
        let parts = PlanText.parts(plan.what)
        if typeSize.isAccessibilitySize { large(state, parts.title, parts.rest) } else { regular(state, parts.title, parts.rest) }
    }

    /// Bei sehr großer Schrift stehen Kreise und Uhrzeit nebeneinander und der Knopf gleich unter dem Titel, damit man „Mitkommen“
    /// ohne Blättern sieht. Person und Ort folgen darunter.
    private func large(_ state: PlanState, _ title: String, _ rest: String?) -> some View {
        let seats = dating.seats(for: plan)
        let inset = 2 * Palette.margin + DuoCircles.width(88, state: .free) + 16
        return VStack(alignment: .leading, spacing: 0) {
            Button { nav.open(planID: plan.id) } label: {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .center, spacing: 16) {
                        DuoCircles(left: seats.left, right: seats.right, state: state, size: 88)
                        VStack(alignment: .leading, spacing: 0) {
                            Txt(plan.start.timeText, .time, inset: inset)
                            Txt(plan.start.relativeDay(to: nav.now), .note, Palette.sub, inset: inset)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    Txt(title, .heading)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(T("plan.open.hint"))
            action(state).padding(.top, 14)
            VStack(alignment: .leading, spacing: 4) {
                if let rest { Txt(rest, .note, Palette.sub) }
                Txt(PlanText.line(plan, person: dating.person(plan.ownerID)), .note, Palette.sub)
            }
            .accessibilityElement(children: .combine)
            .padding(.top, 14)
            .padding(.bottom, 20)
        }
        .padding(.top, 20)
    }

    private func regular(_ state: PlanState, _ title: String, _ rest: String?) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Button { nav.open(planID: plan.id) } label: {
                VStack(alignment: .leading, spacing: 0) {
                    DuoPicture(plan: plan, seats: dating.seats(for: plan), state: state, height: picture, circle: 88,
                               when: (plan.start.relativeDay(to: nav.now), plan.start.timeText))
                    Txt(title, .heading).padding(.top, 12)
                    if let rest { Txt(rest, .note, Palette.sub).padding(.top, 2) }
                    Txt(PlanText.line(plan, person: dating.person(plan.ownerID)), .note, Palette.sub).padding(.top, 2)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(T("plan.open.hint"))
            action(state).padding(.top, 14).padding(.bottom, 16)
        }
        .padding(.top, 20)
    }

    @ViewBuilder
    private func action(_ state: PlanState) -> some View {
        switch state {
        case .free:
            let left = dating.applicationsLeft(plus: core.purchases.hasAccess, now: nav.now)
            VStack(spacing: 8) {
                Pill(T("week.join"), height: 48) { nav.open(planID: plan.id, writing: true) }
                    .accessibilityIdentifier("joinButton")
                FootLine(text: left == 0 ? T("apply.none") : P("apply.left", left), centered: !typeSize.isAccessibilitySize)
            }
        case .applied:
            Pill(T("week.seeRequest"), .second, height: 48) { nav.open(planID: plan.id) }
        case .agreed:
            Pill(T("apply.toMeeting"), .second, height: 48) { nav.tab = .meetings }
        case .closed:
            EmptyView()
        }
    }
}

/// Eine Zeile der Woche.
struct PlanRow: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    let plan: DatePlan

    var body: some View {
        let state = dating.state(of: plan, now: nav.now)
        let seats = dating.seats(for: plan)
        Button { nav.open(planID: plan.id) } label: {
            DuoRow(left: seats.left, right: seats.right, state: state,
                   when: PlanText.day(plan.start, now: nav.now) + ", " + plan.start.timeText,
                   status: state == .free ? nil : T(state.a11yKey),
                   title: PlanText.title(plan.what),
                   line: [dating.person(plan.ownerID)?.nameAge, plan.district].compactMap { $0 }.joined(separator: " · "))
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("plan.open.hint"))
    }
}

// MARK: Leere Seiten

/// Der Filter lässt nichts übrig: jede Bedingung lässt sich einzeln wegnehmen.
private struct NothingFits: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    let city: City
    let besideAgreed: Bool

    var body: some View {
        let count = dating.weekPlans(now: nav.now, cityID: city.id, filtered: false).filter { $0.status == .open }.count
        VStack(alignment: .leading, spacing: 0) {
            if !besideAgreed {
                DuoCircles(left: .me, right: .nobody, state: .free, size: 104, spoken: false)
                    .padding(.bottom, 26)
            }
            Txt(T(besideAgreed ? "filter.empty.other" : "filter.empty.title"), besideAgreed ? .heading : .title)
                .accessibilityAddTraits(.isHeader)
            Txt(P("filter.empty.body", count, city.name)).padding(.top, 8)
            ChipRow {
                ForEach(dating.filter.parts(cityID: city.id), id: \.self) { part in
                    Chip(title: Self.name(part), symbol: "xmark") {
                        Haptics.tick()
                        withAnimation { dating.setFilter(dating.filter.removing(part)) }
                    }
                    .accessibilityHint(T("filter.remove.hint"))
                }
            }
            .padding(.top, 18)
            Pill(P("filter.showAll", count)) { withAnimation { dating.setFilter(PlanFilter()) } }
                .padding(.top, 30)
                .accessibilityIdentifier("filterReset")
            Pill(T("filter.change"), .second) { nav.showFilter = true }.padding(.top, 10)
        }
        .padding(.top, besideAgreed ? 22 : 36)
    }

    /// „30 bis 40 Jahre“, „ab 30 Jahren“
    static func name(_ part: PlanFilter.Part) -> String {
        switch part {
        case .seeking(let seeking): return T(seeking.titleKey)
        case .district(let name): return name
        case .intent(let intent): return T(intent.titleKey)
        case .ages(let low, let high):
            if high >= PlanFilter.ages.upperBound { return T("filter.ages.from", low) }
            return T("filter.ages", low, high)
        }
    }
}

/// In der Stadt steht gerade gar nichts an.
private struct NoPlans: View {
    @Environment(AppNav.self) private var nav
    let city: City

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            DuoPicture(motif: .street, light: .dusk, left: .me, right: .nobody, state: .free, height: 200, spoken: false)
            Txt(T("week.empty.title", city.name), .heading).padding(.top, 20).accessibilityAddTraits(.isHeader)
            Txt(T("week.empty.body")).padding(.top, 6)
            Pill(T("propose.create")) { nav.showPropose = true }.padding(.top, 26)
        }
        .padding(.top, 14)
    }
}

enum Durations {
    static let choices = [60, 90, 120, 180]

    static func text(_ minutes: Int) -> String {
        if minutes % 60 == 0 { return T("duration.hours", minutes / 60) }
        if minutes == 90 { return T("duration.ninety") }
        return T("duration.minutes", minutes)
    }

    /// Ausgeschrieben für den Satz und die Auswahl: „1½ Stunden“.
    static func long(_ minutes: Int) -> String {
        if minutes % 60 == 0 { return P("duration.long", minutes / 60) }
        if minutes == 90 { return T("duration.long.ninety") }
        return T("duration.minutes", minutes)
    }
}
