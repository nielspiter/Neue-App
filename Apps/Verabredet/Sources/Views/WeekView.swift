import SwiftUI
import PhotoCore

/// Start „Woche“ (SOLL.md V1, V2): die Pläne der kommenden Tage. Oben die Tagesleiste mit einem Kreis je Plan, dann der nächste Plan
/// groß mit Ortsbild, die anderen als Zeilen, der eigene Plan mitten darunter. Erst der Plan, dann die Person.
struct WeekView: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    /// Gemessene Unterkanten der Pläne und die sichtbare Höhe, siehe `stretch`.
    @State private var edges: [RowEdge] = []
    @State private var viewport: CGFloat = 0
    /// Weggerollt: Was oben hinausläuft, endet weich unter der Uhr.
    @State private var scrolled = false

    private static let scrollSpace = "weekScroll"

    /// Höhe des ersten Bilds ohne Anpassung.
    private static let picture: CGFloat = 168

    /// Um so viel wird das Bild des ersten Plans höher (oder flacher), damit über der Leiste eine ganze Zeile endet. Gerechnet wird mit
    /// den Kanten ohne diese Anpassung, deshalb kann sich das Messen nicht selbst anstoßen.
    private var stretch: CGFloat {
        guard !typeSize.isAccessibilitySize else { return 0 }
        return PageFit.stretch(bottoms: edges.map { PageFit.snapped($0.bottom - $0.stretch) }, viewport: PageFit.snapped(viewport))
    }

    private var now: Date { nav.now }
    private var city: City { Cities.city(dating.me.cityID) }

    /// Offene Pläne gibt es, aber der Filter lässt keinen davon übrig.
    private func filterHidesAll(_ plans: [DatePlan]) -> Bool {
        !plans.contains { $0.status == .open }
            && dating.weekPlans(now: now, cityID: city.id, filtered: false).contains { $0.status == .open }
    }

    var body: some View {
        @Bindable var nav = nav
        NavigationStack(path: $nav.weekPath) {
            Group {
                if LookVariant.shown(lookRaw) == .bold { WeekStageView() } else { classic }
            }
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: AppNav.WeekRoute.self) { route in
                switch route {
                case .all: WeekListView()
                case .plan(let id): PlanDetailView(planID: id)
                }
            }
        }
        .tint(Palette.ink)
        .sheet(isPresented: $nav.showFilter) {
            FilterView()
                .environment(dating)
                .environment(nav)
        }
    }

    /// Bisherige Fassung: Tagesleiste und alle Pläne auf einer Seite.
    private var classic: some View {
        let plans = dating.weekPlans(now: now, cityID: city.id)
        let own = dating.ownWeekPlans(now: now, cityID: city.id)
        return ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    WeekHeader(city: city, showsMark: !plans.isEmpty)
                    DayBar(plans: plans, own: own) { id in
                        withAnimation { proxy.scrollTo(id, anchor: .top) }
                    }
                    if dating.recoveredFromDamage { DamageNotice().padding(.top, 14) }
                    SaveNotice()
                    PausedBanner()
                    content(plans, own: own)
                }
                .padding(.horizontal, Palette.margin)
                .padding(.bottom, 24)
                .coordinateSpace(name: RowEdge.space)
                .onPreferenceChange(RowEdges.self) { edges = $0 }
                .background {
                    GeometryReader { geo in
                        let away = geo.frame(in: .named(Self.scrollSpace)).minY < -8
                        Color.clear.onChange(of: away, initial: true) { _, new in scrolled = new }
                    }
                }
            }
            .coordinateSpace(name: Self.scrollSpace)
            .scrollForScreenshots()
            .background {
                GeometryReader { geo in
                    Color.clear.onChange(of: geo.size.height, initial: true) { _, height in viewport = height }
                }
            }
        }
        .clearStatusBar(soft: scrolled)
        .paperBackground()
    }

    @ViewBuilder
    private func content(_ plans: [DatePlan], own: [DatePlan]) -> some View {
        if let lead = plans.first {
            LeadPlan(plan: lead, picture: Self.picture + stretch).reportsBottom(stretch: stretch).id(lead.id)
            rows(Array(plans.dropFirst()) + own)
            // Die eigene Verabredung bleibt immer stehen; passt sonst kein Plan zum Filter, steht das hier.
            if filterHidesAll(plans) {
                Hair().padding(.top, 12)
                NothingFits(city: city, besideAgreed: true)
            }
        } else {
            VStack(alignment: .leading, spacing: 0) { rows(own) }.padding(.top, own.isEmpty ? 0 : 14)
            if dating.hiddenByFilter(now: now, cityID: city.id) > 0 {
                NothingFits(city: city, besideAgreed: false)
            } else {
                NoPlans(city: city)
            }
        }
    }

    /// Alle Zeilen nach Beginn: die Pläne der anderen und dazwischen meine.
    private func rows(_ list: [DatePlan]) -> some View {
        ForEach(list.sorted { $0.start < $1.start }) { plan in
            Group {
                if dating.isMine(plan) { OwnRow(plan: plan) } else { PlanRow(plan: plan) }
            }
            .reportsBottom(stretch: stretch)
            .id(plan.id)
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

/// Titel, darunter leise, dass alles Beispiele sind (ein Tipp öffnet die Erklärung), rechts der Filter. Bei sehr großer Schrift beides kurz,
/// damit der erste Plan mit seinem Knopf auf die erste Seite passt.
private struct WeekHeader: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    let city: City
    let showsMark: Bool

    var body: some View {
        let active = dating.filter.activeCount(cityID: city.id)
        let big = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 0) {
            PageTitle(text: big ? T("tab.plans") : T("week.title", city.name)) {
                RoundButton(symbol: "line.3.horizontal.decrease", label: active > 0 ? T("filter.active", active) : T("filter.title"),
                            active: active > 0) { nav.showFilter = true }
                    .accessibilityIdentifier("filterButton")
            }
            if showsMark {
                Button { nav.showCircles = true } label: {
                    Txt(big ? T("week.samples.short") : T("week.samples"), .foot, Palette.sub)
                        // Gezeichnet eine Zeile, antippbar 44.
                        .padding(.vertical, 13)
                        .contentShape(Rectangle())
                        .padding(.vertical, -13)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("week.samples"))
                .accessibilityHint(T("week.samples.hint"))
                .accessibilityIdentifier("sampleMark")
            }
        }
    }
}

// MARK: Tagesleiste

/// Montag bis Sonntag, heute auf zarter Fläche. Je Plan ein Zeichen wie in der Liste darunter: ein kleines Gesicht, wenn zugesagt ist,
/// sonst der Platz in seinem Stand (gestrichelt = frei); mein eigener Plan ist die kleine Person. Ein Tipp springt zum ersten Plan des Tages. Stehen schon Pläne in der nächsten
/// Woche, wischt man seitlich weiter. Bei sehr großer Schrift eine Reihe von Tagen ohne Zeichen.
struct DayBar: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    let plans: [DatePlan]
    let own: [DatePlan]
    /// Neue Gestaltung: „2 frei“ und ein Punkt für die Zusage statt Kreisen und Gesichtern.
    var counts = false
    let onDay: (UUID) -> Void

    private var all: [DatePlan] { (plans + own).sorted { $0.start < $1.start } }
    /// Tage der Stadt, deren Woche hier steht.
    private var calendar: Calendar { dating.cityCalendar }

    var body: some View {
        let weeks = DayStrip.weeks(now: nav.now, plans: all.map(\.start), calendar: calendar)
        Group {
            if typeSize.isAccessibilitySize {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(weeks.flatMap { $0 }.filter { !isPast($0) }, id: \.self) { chip($0) }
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
                .frame(height: all.isEmpty ? 56 : 77)
            } else if let week = weeks.first {
                row(week)
            }
        }
        .padding(.horizontal, typeSize.isAccessibilitySize ? 0 : -6)
        .padding(.top, 12)
    }

    private func row(_ week: [Date]) -> some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(week, id: \.self) { cell($0).frame(maxWidth: .infinity) }
        }
    }

    private func isPast(_ day: Date) -> Bool { day < calendar.startOfDay(for: nav.now) }

    private func onSameDay(_ day: Date) -> [DatePlan] { all.filter { calendar.isDate($0.start, inSameDayAs: day) } }

    private func cell(_ day: Date) -> some View {
        let here = onSameDay(day)
        let today = calendar.isDate(day, inSameDayAs: nav.now)
        return dayButton(day, here) {
            VStack(spacing: 0) {
                Txt(day.at(calendar).weekdayShort, .foot, today ? Palette.ink : Palette.sub)
                Txt(day.at(calendar).dayPlain, .day, isPast(day) ? Palette.sub : Palette.ink, weight: today ? .semibold : .regular)
                    .padding(.bottom, 5)
                if !all.isEmpty {
                    if counts { tally(here).frame(height: 18) } else { marks(here).frame(height: 18) }
                }
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .padding(.vertical, 7)
            .background(today ? Palette.soft : Color.clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .contentShape(Rectangle())
        }
    }

    /// „Do 28“ bei sehr großer Schrift.
    private func chip(_ day: Date) -> some View {
        let here = onSameDay(day)
        let today = calendar.isDate(day, inSameDayAs: nav.now)
        return dayButton(day, here) {
            Txt(day.at(calendar).weekdayShort + "\u{00A0}" + day.at(calendar).dayPlain, .foot,
                here.isEmpty ? Palette.sub : Palette.ink, weight: today ? .semibold : .regular)
                .padding(.horizontal, 18)
                .frame(minHeight: 56)
                .background(today ? Palette.soft : Palette.card, in: Capsule())
                .contentShape(Capsule())
        }
    }

    private func dayButton<Label: View>(_ day: Date, _ here: [DatePlan], @ViewBuilder label: () -> Label) -> some View {
        Button {
            if let first = here.first {
                Haptics.tick()
                onDay(first.id)
            }
        } label: {
            label()
        }
        .buttonStyle(.plain)
        .disabled(here.isEmpty)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(day, here))
        .accessibilityAddTraits(here.isEmpty ? [] : .isButton)
    }

    /// Mein Plan zuerst, damit er auch an einem vollen Tag nie hinter „+n“ verschwindet.
    private func marks(_ here: [DatePlan]) -> some View {
        let sorted = here.filter { dating.isMine($0) } + here.filter { !dating.isMine($0) }
        let shown = DayStrip.shown(sorted.count)
        let circles = Array(sorted.prefix(shown.circles))
        let faces = circles.filter { companion($0) != nil }.count
        // Mehrere Gesichter an einem Tag überlappen etwas, sonst passen drei nicht in die Spalte.
        return HStack(spacing: faces > 1 ? -3 : 1.5) {
            ForEach(circles) { mark($0) }
            if shown.more > 0 {
                Text(verbatim: "+\(shown.more)").font(Typo.inter(11, .semibold)).foregroundStyle(Palette.sub).fixedSize()
            }
        }
    }

    private func tallied(_ here: [DatePlan]) -> DayStrip.Tally {
        DayStrip.tally(here.map { (state: dating.state(of: $0, now: nav.now), mine: dating.isMine($0)) })
    }

    /// „2 frei“, davor der Punkt für eine Zusage. Passt das Wort nicht daneben, steht nur die Zahl da.
    @ViewBuilder
    private func tally(_ here: [DatePlan]) -> some View {
        let day = tallied(here)
        ViewThatFits(in: .horizontal) {
            tallyLine(day, text: P("week.day.free", day.free))
            tallyLine(day, text: String(day.free))
        }
    }

    private func tallyLine(_ day: DayStrip.Tally, text: String) -> some View {
        HStack(spacing: 3) {
            ForEach(day.marks, id: \.self) { MarkSign(mark: $0) }
            if day.free > 0 {
                Text(verbatim: text).font(Typo.inter(12, .semibold)).foregroundStyle(Palette.accent).fixedSize()
            }
        }
    }

    /// Mit wem ein Plan zugesagt ist.
    private func companion(_ plan: DatePlan) -> Person? {
        guard dating.state(of: plan, now: nav.now) == .agreed else { return nil }
        return dating.meeting(for: plan.id).flatMap { dating.person($0.partnerID) }
    }

    @ViewBuilder
    private func mark(_ plan: DatePlan) -> some View {
        if let person = companion(plan) {
            Portrait(person: person, size: 18)
        } else if dating.isMine(plan) {
            Image(systemName: "person").font(.system(size: 14, weight: .bold)).foregroundStyle(Palette.accent)
        } else {
            StateMark(state: dating.state(of: plan, now: nav.now))
        }
    }

    /// „Samstag, 30. Januar, 2 Pläne, Ihr Plan“
    private func spoken(_ day: Date, _ here: [DatePlan]) -> String {
        guard !here.isEmpty else { return day.at(calendar).longDay }
        let mine = here.contains { dating.isMine($0) } ? ", " + T("mine.yours") : ""
        let plain = day.at(calendar).longDay + ", " + P("plans.count", here.count)
        guard counts else { return plain + mine }
        let day = tallied(here)
        let free = day.free > 0 ? ", " + P("week.day.free", day.free) : ""
        let agreed = day.marks.contains(.agreed) ? ", " + T(PlanState.agreed.a11yKey) : ""
        return plain + free + agreed + mine
    }
}

// MARK: Pläne

/// Der nächste Plan: Ortsbild mit den zwei Kreisen auf der Unterkante, darunter Titel, Tag und Uhrzeit mit der Person und ein Knopf.
struct LeadPlan: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var typeSize
    let plan: DatePlan
    /// Höhe des Ortsbilds.
    var picture: CGFloat = 168

    var body: some View {
        let state = dating.state(of: plan, now: nav.now)
        if typeSize.isAccessibilitySize { large(state) } else { regular(state) }
    }

    /// Bei sehr großer Schrift stehen Kreise und Uhrzeit nebeneinander und der Knopf gleich unter dem Titel, damit man „Anfragen“
    /// ohne Blättern sieht. Person, Ort und Dauer folgen darunter, jedes für sich.
    private func large(_ state: PlanState) -> some View {
        let seats = dating.seats(for: plan)
        let inset = 2 * Palette.margin + DuoCircles.width(96, state: .free) + 14
        return VStack(alignment: .leading, spacing: 0) {
            Button { nav.open(planID: plan.id) } label: {
                VStack(alignment: .leading, spacing: 12) {
                    HStack(alignment: .center, spacing: 14) {
                        DuoCircles(left: seats.left, right: seats.right, state: state, size: 96)
                        VStack(alignment: .leading, spacing: 0) {
                            Txt(plan.local.relativeDay(to: nav.now), .body, inset: inset)
                            Txt(plan.local.timeText, .time, inset: inset)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    Txt(PlanText.title(plan.what), .title)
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
                Txt(dating.person(plan.ownerID)?.nameAge ?? "")
                Txt(plan.district, .body, Palette.sub).padding(.top, 8)
                Txt(Durations.text(plan.durationMinutes), .body, Palette.sub)
                if let owner = dating.person(plan.ownerID), let prompt = ProfilePrompt(sentences: owner.sentences) {
                    PromptLines(name: owner.firstName, prompt: prompt).padding(.top, 8)
                }
            }
            .accessibilityElement(children: .combine)
            .padding(.top, 18)
            .padding(.bottom, 20)
        }
        .padding(.top, 20)
    }

    private func regular(_ state: PlanState) -> some View {
        let seats = dating.seats(for: plan)
        return VStack(alignment: .leading, spacing: 0) {
            Button { nav.open(planID: plan.id) } label: {
                VStack(alignment: .leading, spacing: 0) {
                    DuoPicture(motif: .of(plan.what), light: .of(plan.start, calendar: plan.calendar), left: seats.left, right: seats.right, state: state, height: picture,
                               onPicture: true)
                    Txt(PlanText.title(plan.what), .plan).padding(.top, 14)
                    PairLine(first: withWhom, second: plan.district, color: Palette.ink).padding(.top, 2)
                    if let owner = dating.person(plan.ownerID), let prompt = ProfilePrompt(sentences: owner.sentences) {
                        PromptLines(name: owner.firstName, prompt: prompt).padding(.top, 8)
                    }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityHint(T("plan.open.hint"))
            action(state).padding(.top, 12).padding(.bottom, 15)
        }
        .padding(.top, 16)
    }

    /// „Heute 19:30 mit Jonas, 36“: Tag, Uhrzeit und Person in einem Satz, gleich unter dem Vorschlag.
    private var withWhom: String {
        let day = PlanText.dayTime(plan.start, now: nav.now, calendar: plan.calendar)
        return dating.person(plan.ownerID).map { T("meeting.title", day, $0.nameAge) } ?? day
    }

    @ViewBuilder
    private func action(_ state: PlanState) -> some View {
        switch state {
        case .free:
            Pill(T("week.join"), height: 48) { nav.open(planID: plan.id) }
                .accessibilityIdentifier("joinButton")
        case .applied:
            Pill(T("week.seeRequest"), .second, height: 48) { nav.open(planID: plan.id) }
        case .agreed:
            Pill(T("apply.toMeeting"), .second, height: 48) { nav.showMeeting(of: plan, in: dating) }
        case .closed, .withdrawn:
            EmptyView()
        }
    }
}

/// Profilfrage leise, darunter die Antwort in Anführungszeichen.
struct PromptLines: View {
    let name: String
    let prompt: ProfilePrompt

    var body: some View {
        VStack(alignment: .leading, spacing: 1) {
            Txt(T(prompt.questionKey, name), .foot, Palette.sub)
            Txt(T("quote", prompt.answer), .note)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Eine Zeile der Woche: Plan einer anderen Person.
struct PlanRow: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    let plan: DatePlan
    /// Neue Gestaltung: weniger Ebenen, siehe `PlanLine`.
    var calm = false

    var body: some View {
        let state = dating.state(of: plan, now: nav.now)
        let owner = dating.person(plan.ownerID)
        Button { nav.open(planID: plan.id) } label: {
            if calm {
                PlanLine(plan: plan, faces: owner.map { [$0] } ?? [], when: PlanText.when(plan, now: nav.now) + " · " + plan.district,
                         line: owner.map { T("week.with", $0.nameAge) } ?? "", mark: PlanMark.of(state, mine: false),
                         status: state == .free ? nil : T(state.a11yKey))
            } else {
                classic(state, owner: owner)
            }
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("plan.open.hint"))
    }

    private func classic(_ state: PlanState, owner: Person?) -> some View {
        DuoRow(plan: plan, front: owner.map(Seat.person) ?? .nobody, second: .seat(state),
               when: PlanText.when(plan, now: nav.now) + " · " + plan.district,
               status: state == .free ? nil : T(state.a11yKey), line: owner.map { T("week.with", $0.nameAge) } ?? plan.district,
               answer: owner.flatMap { ProfilePrompt(sentences: $0.sentences) }.map { T("quote", $0.answer) })
    }
}

/// Mein eigener Plan zwischen den anderen: vorn, wer mitkommen möchte, sonst ein freier Platz. Ein Tipp führt zu den Anfragen, nach der
/// Zusage zum Treffen.
struct OwnRow: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    let plan: DatePlan
    /// Neue Gestaltung: weniger Ebenen, siehe `PlanLine`.
    var calm = false

    var body: some View {
        let waiting = dating.waitingApplicants(for: plan.id)
        let partner = dating.meeting(for: plan.id).flatMap { dating.person($0.partnerID) }
        Button {
            if partner != nil { nav.showMeeting(of: plan, in: dating) } else { nav.tab = .mine }
        } label: {
            if calm {
                PlanLine(plan: plan, faces: partner.map { [$0] } ?? Array(waiting.prefix(2)), when: PlanText.when(plan, now: nav.now),
                         line: partner.map { T("week.with", $0.nameAge) } ?? Joining.line(waiting),
                         mark: partner == nil ? .mine : .agreed,
                         status: partner == nil ? T("mine.yours") : T("mine.yours") + ", " + T(PlanState.agreed.a11yKey))
            } else {
                DuoRow(plan: plan, front: (partner ?? waiting.first).map(Seat.person) ?? .nobody, second: second(waiting, agreed: partner != nil),
                       when: PlanText.when(plan, now: nav.now), status: T("mine.yours"),
                       line: partner.map { T("week.with", $0.nameAge) } ?? Joining.line(waiting))
            }
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("ownPlanRow")
    }

    private func second(_ waiting: [Person], agreed: Bool) -> RowSecond {
        if agreed { return .seat(.agreed) }
        return waiting.count > 1 ? .person(waiting[1]) : .none
    }
}

/// „Zwei möchten mitkommen“, „Nina möchte mitkommen“, „Noch keine Anfrage“: gleich in der Woche und unter „Anfragen“.
enum Joining {
    static func line(_ people: [Person]) -> String {
        switch people.count {
        case 0: return T("week.mine.none")
        case 1: return T("mine.joining.single", people[0].firstName)
        case 2: return T("mine.joining.two")
        default: return T("mine.joining.many", people.count)
        }
    }
}

// MARK: Leere Seiten

/// Der Filter lässt nichts übrig: jede Bedingung lässt sich einzeln wegnehmen.
struct NothingFits: View {
    let city: City
    let besideAgreed: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if !besideAgreed {
                DuoCircles(left: .me, right: .nobody, state: .free, size: 72, spoken: false)
                    .padding(.bottom, 18)
            }
            Txt(T(besideAgreed ? "filter.empty.other" : "filter.empty.title"), besideAgreed ? .heading : .title)
                .accessibilityAddTraits(.isHeader)
            FilterWayOut(city: city).padding(.top, 8)
        }
        // Knapp genug, dass „Filter ändern“ mit Abstand über der Leiste steht.
        .padding(.top, besideAgreed ? 22 : 28)
    }
}

/// Wege aus einem zu engen Filter: jede Bedingung einzeln wegnehmen, alle Pläne zeigen oder den Filter ändern.
struct FilterWayOut: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    let city: City

    var body: some View {
        let count = dating.weekPlans(now: nav.now, cityID: city.id, filtered: false).filter { $0.status == .open }.count
        VStack(alignment: .leading, spacing: 0) {
            Txt(P("filter.empty.body", count, city.name))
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
                .padding(.top, 24)
                .accessibilityIdentifier("filterReset")
            Pill(T("filter.change"), .second) { nav.showFilter = true }.padding(.top, 10)
        }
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
