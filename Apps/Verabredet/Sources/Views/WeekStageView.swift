import SwiftUI
import PhotoCore

/// Welcher Plan groß auf der Bühne steht.
enum WeekLead {
    /// Der nächste Plan, an dem ich noch teilnehmen kann oder schon teilnehme, auch der eigene mit Zusage. Mein Plan ohne Zusage steht
    /// nur dann dort, wenn es sonst nichts gibt: Zuerst geht es darum, wohin man mitkommen kann.
    static func pick(others: [DatePlan], own: [DatePlan], state: (DatePlan) -> PlanState) -> DatePlan? {
        let open: [DatePlan] = others.filter { state($0).hasSeat }
        let agreed: [DatePlan] = own.filter { state($0) == .agreed }
        let next = (open + agreed).min { $0.start < $1.start }
        return next ?? own.first ?? others.first
    }

    /// Überschrift: ein Satz mit Tag, Uhrzeit und Stand („Heute 19:30 ist noch ein Platz frei“).
    static func headline(state: PlanState, mine: Bool, when: String, partner: String?) -> String {
        if state == .agreed, let partner { return T("week.now.agreed", when, partner) }
        if mine { return T("week.now.mine", when) }
        switch state {
        case .free: return T("week.now.free", when)
        case .applied, .agreed: return T("week.now.applied", when)
        case .closed: return T("week.now.closed")
        case .withdrawn: return T("week.now.withdrawn")
        }
    }

    /// „Noch 5 Pläne bis Sonntag“. `last` ist der Tag des letzten Plans. Polnisch beugt den Wochentag, dort steht das Datum.
    static func more(_ count: Int, last: Date, now: Date, calendar: Calendar, language: String = AppLang.current) -> String {
        if calendar.isDate(last, inSameDayAs: now) { return P("week.more.today", count) }
        let day = last.at(calendar)
        if language != "pl", PlanText.isThisWeek(last, now: now, calendar: calendar) { return P("week.more.day", count, day.weekdayLong) }
        return P("week.more.date", count, day.dayMonth)
    }
}

/// Start „Woche“, neue Fassung: ein Plan als Bühne. Oben groß der Ort mit den zwei Kreisen an ihrem Platz und der Satz, was gerade frei ist,
/// darunter der Plan, ein Knopf und eine Zeile zu allen weiteren Plänen (`WeekListView`). Bei sehr großer Schrift ohne Bild.
struct WeekStageView: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    @Environment(\.colorScheme) private var scheme
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Unterkante der Überschrift und Höhe von allem unter dem Bild. Beide hängen nicht von der Bildhöhe ab.
    @State private var head: CGFloat = 0
    @State private var below: CGFloat = 0
    /// Das Bild ist verschoben: Hinter der Uhr steht dann der Himmel des Bilds, nach dem Bild der Seitengrund.
    @State private var scrolled = false
    @State private var pastPicture = false

    private var now: Date { nav.now }
    private var city: City { Cities.city(dating.me.cityID) }
    private var isLarge: Bool { typeSize.isAccessibilitySize }

    /// Was die Seite zeigt.
    private struct Page {
        let plans: [DatePlan]
        let own: [DatePlan]
        let lead: DatePlan?
        /// Offene Pläne gibt es, aber der Filter lässt keinen davon übrig.
        let filterHidesAll: Bool

        var rest: [DatePlan] { (plans + own).filter { $0.id != lead?.id }.sorted { $0.start < $1.start } }
    }

    private var page: Page {
        let plans = dating.weekPlans(now: now, cityID: city.id)
        let own = dating.ownWeekPlans(now: now, cityID: city.id)
        let lead = WeekLead.pick(others: plans, own: own) { dating.state(of: $0, now: now) }
        let hides = !plans.contains { $0.status == .open } && dating.hiddenByFilter(now: now, cityID: city.id) > 0
        return Page(plans: plans, own: own, lead: lead, filterHidesAll: hides)
    }

    var body: some View {
        let page = self.page
        GeometryReader { geo in
            let inset = geo.safeAreaInsets.top
            let viewport = geo.size.height + inset
            let roomy = viewport >= 700
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if isLarge {
                        header(page, roomy: roomy).padding(.top, 6)
                        large(page)
                    } else {
                        stage(page, width: geo.size.width, viewport: viewport, inset: inset, roomy: roomy)
                        regular(page, roomy: roomy).weekHeight { below = $0 }
                    }
                }
                .frame(width: geo.size.width, alignment: .leading)
                .background {
                    GeometryReader { inner in
                        let y: CGFloat = inner.frame(in: .global).minY
                        let picture: CGFloat = inner.size.height - below - inset
                        Color.clear
                            .onChange(of: y < -8, initial: true) { _, new in scrolled = new }
                            .onChange(of: y < -picture, initial: true) { _, new in pastPicture = new }
                    }
                }
            }
            .scrollForScreenshots()
            // Das Bild reicht bis hinter Uhr und Batterie; bei sehr großer Schrift gibt es keins.
            .ignoresSafeArea(.container, edges: isLarge ? [] : .top)
            .modifier(ClearPictureTop())
        }
        .overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(clockGround(page), ignoresSafeAreaEdges: .top)
                .opacity(isLarge || scrolled ? 1 : 0)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
        .paperBackground()
    }

    // MARK: Bühne

    private func stage(_ page: Page, width: CGFloat, viewport: CGFloat, inset: CGFloat, roomy: Bool) -> some View {
        let motif = self.motif(page)
        let state: PlanState = page.lead.map { dating.state(of: $0, now: now) } ?? .free
        let seats = self.seats(page)
        let height = PlaceStage.height(motif, width: width, viewport: viewport, head: head, below: below)
        return ZStack(alignment: .topLeading) {
            StagePicture(motif: motif, light: light(page), left: seats.left, right: seats.right, state: state,
                         size: CGSize(width: width, height: height), head: head)
                .contentShape(Rectangle())
                // Für VoiceOver führt der Knopf darunter zum Plan.
                .onTapGesture { if let lead = page.lead { open(lead) } }
            header(page, roomy: roomy)
                .padding(.top, inset + PlaceStage.clearance(roomy: roomy))
                .weekHeight { head = $0 }
        }
    }

    /// Ohne Plan ein gedeckter Tisch: ein Platz für mich, einer noch frei.
    private func motif(_ page: Page) -> PlaceMotif {
        guard let lead = page.lead else { return .dinner }
        return PlaceMotif.of(lead.what)
    }

    private func light(_ page: Page) -> DayLight {
        guard let lead = page.lead else { return .dusk }
        return DayLight.of(lead.start, calendar: lead.calendar)
    }

    private func seats(_ page: Page) -> (left: Seat, right: Seat) {
        guard let lead = page.lead else { return (left: .me, right: .nobody) }
        return dating.seats(for: lead)
    }

    private func clockGround(_ page: Page) -> Color {
        if isLarge || pastPicture { return Palette.paper }
        return light(page).scene(inDark: scheme == .dark).sky
    }

    /// Satz, Hinweis auf die Beispiele und Filter.
    private func header(_ page: Page, roomy: Bool) -> some View {
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                Txt(headline(page), roomy && !isLarge ? .first : .title, inset: 100)
                    .accessibilityAddTraits(.isHeader)
                if showsSamples(page) { sampleNote.padding(.top, 5) }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            filterButton
        }
        .padding(.horizontal, Palette.margin)
    }

    private var filterButton: some View {
        WeekFilterButton(cityID: city.id, onPicture: !isLarge)
    }

    /// Sobald eine erfundene Person zu sehen ist.
    private func showsSamples(_ page: Page) -> Bool {
        !page.plans.isEmpty || page.own.contains { dating.state(of: $0, now: now) != .free }
    }

    private var sampleNote: some View { WeekSampleNote(color: isLarge ? Palette.sub : Palette.ink) }

    private func headline(_ page: Page) -> String {
        guard let lead = page.lead else { return page.filterHidesAll ? T("filter.empty.title") : T("week.empty.title", city.name) }
        let when = PlanText.dayTime(lead.start, now: now, calendar: lead.calendar)
        return WeekLead.headline(state: dating.state(of: lead, now: now), mine: dating.isMine(lead), when: when, partner: companion(lead)?.firstName)
    }

    /// Die andere Person: wer den Plan vorgeschlagen hat, beim eigenen Plan, wem ich zugesagt habe.
    private func companion(_ plan: DatePlan) -> Person? {
        guard dating.isMine(plan) else { return dating.person(plan.ownerID) }
        return dating.meeting(for: plan.id).flatMap { dating.person($0.partnerID) }
    }

    // MARK: Darunter

    private func regular(_ page: Page, roomy: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            notices
            if let lead = page.lead {
                VStack(alignment: .leading, spacing: 0) {
                    Txt(PlanText.title(lead.what), roomy ? .title : .plan)
                    details(lead, role: roomy ? .body : .note).padding(.top, roomy ? 5 : 3)
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityElement(children: .combine)
                .padding(.top, roomy ? 22 : 12)
                action(lead, height: roomy ? 54 : 50).padding(.top, roomy ? 22 : 10)
            }
            remainder(page, height: roomy ? 64 : 56).padding(.top, roomy ? 10 : 4)
        }
        .padding(.horizontal, Palette.margin)
        .padding(.bottom, roomy ? 14 : 5)
    }

    /// Sehr große Schrift: Plan und Knopf zuerst, dann die Kreise und die Einzelheiten.
    private func large(_ page: Page) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            notices
            if let lead = page.lead {
                let seats = dating.seats(for: lead)
                Txt(PlanText.title(lead.what), .plan).padding(.top, 20)
                action(lead, height: 54).padding(.top, 14)
                DuoCircles(left: seats.left, right: seats.right, state: dating.state(of: lead, now: now), size: 96, isTagged: true)
                    .padding(.top, 22)
                    .padding(.leading, 4)
                details(lead, role: .body)
                    .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                    .accessibilityElement(children: .combine)
                    .padding(.top, 14)
            }
            remainder(page, height: 64).padding(.top, 14)
        }
        .padding(.horizontal, Palette.margin)
        .padding(.bottom, 24)
    }

    @ViewBuilder
    private var notices: some View {
        if dating.recoveredFromDamage { DamageNotice().padding(.top, 14) }
        SaveNotice()
        PausedBanner()
    }

    /// „mit Jonas, 36 · Neubau, 2 Std.“, darunter der Stand, falls er nicht „frei“ ist, und die Antwort der Person.
    private func details(_ plan: DatePlan, role: TextRole) -> some View {
        let state = dating.state(of: plan, now: now)
        let place = plan.district + ", " + Durations.text(plan.durationMinutes)
        let person = companion(plan)
        let answer = person.flatMap { ProfilePrompt(sentences: $0.sentences) }?.answer
        return VStack(alignment: .leading, spacing: 2) {
            if let person { WeekPair(first: T("week.with", person.nameAge), second: place, role: role) } else { Txt(place, role) }
            if let standing = self.standing(of: plan, state: state) { Txt(standing, role, Palette.accent, weight: .semibold) }
            if !state.hasSeat { Txt(PlanText.when(plan, now: now), role) }
            if let answer { Txt(T("quote", answer), role, Palette.sub) }
        }
    }

    /// „Angefragt“, beim eigenen Plan, wer mitkommen möchte.
    private func standing(of plan: DatePlan, state: PlanState) -> String? {
        if dating.isMine(plan), state != .agreed { return Joining.line(dating.waitingApplicants(for: plan.id)) }
        guard state == .applied || state == .agreed else { return nil }
        let word: String = T(state.a11yKey)
        let start: String = word.prefix(1).uppercased()
        return start + String(word.dropFirst())
    }

    private func open(_ plan: DatePlan) {
        if dating.state(of: plan, now: now) == .agreed {
            nav.showMeeting(of: plan, in: dating)
        } else if dating.isMine(plan) {
            nav.tab = .mine
        } else {
            nav.open(planID: plan.id)
        }
    }

    @ViewBuilder
    private func action(_ plan: DatePlan, height: CGFloat) -> some View {
        let state = dating.state(of: plan, now: now)
        if state == .agreed {
            Pill(T("apply.toMeeting"), height: height) { open(plan) }
        } else if dating.isMine(plan) {
            Pill(T("plan.mine.open"), height: height) { open(plan) }
        } else if state == .applied {
            Pill(T("week.seeRequest"), .second, height: height) { open(plan) }
        } else {
            Pill(T("week.join"), state == .free ? .main : .second, height: height) { open(plan) }
                .accessibilityIdentifier("joinButton")
        }
    }

    // MARK: Alles Weitere

    /// Die Zeile zur Liste, der Weg aus einem zu engen Filter oder der erste eigene Vorschlag.
    @ViewBuilder
    private func remainder(_ page: Page, height: CGFloat) -> some View {
        let rest = page.rest
        VStack(alignment: .leading, spacing: 0) {
            if let last = rest.last { moreRow(rest, last: last, height: height, most: height > 60 ? 4 : 3) }
            if page.lead == nil {
                if page.filterHidesAll {
                    FilterWayOut(city: city).padding(.top, 14)
                } else {
                    Txt(T("week.empty.body")).padding(.top, 14)
                    Pill(T("propose.create")) { nav.showPropose = true }.padding(.top, 22)
                }
            } else if page.filterHidesAll {
                NothingFits(city: city, besideAgreed: true)
            }
        }
    }

    private func moreRow(_ rest: [DatePlan], last: DatePlan, height: CGFloat, most: Int) -> some View {
        let text = WeekLead.more(rest.count, last: last.start, now: now, calendar: last.calendar)
        let faces = self.faces(rest, most: most)
        return Button {
            Haptics.tick()
            nav.weekPath = [.all]
        } label: {
            HStack(spacing: 12) {
                Txt(text, .body, weight: .medium, inset: isLarge ? 74 : 210)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if !isLarge {
                    HStack(spacing: -9) {
                        ForEach(faces) { person in
                            Portrait(person: person, size: 34).background { Circle().fill(Palette.paper).padding(-2.5) }
                        }
                    }
                }
                Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.sub)
            }
            .frame(minHeight: height)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
        .accessibilityHint(T("week.all.hint"))
        .accessibilityAddTraits(.isButton)
        .accessibilityIdentifier("weekListButton")
    }

    /// Wer die weiteren Pläne vorschlägt, jede Person einmal, auf kleinen iPhones drei, sonst vier.
    private func faces(_ rest: [DatePlan], most: Int) -> [Person] {
        var people: [Person] = []
        for plan in rest {
            guard let person = companion(plan), !people.contains(where: { $0.id == person.id }) else { continue }
            people.append(person)
        }
        return Array(people.prefix(most))
    }
}

/// Alle Pläne der Woche, eine Ebene unter der Bühne: Tagesleiste, jeder Plan als Zeile, dazwischen der eigene, oben der Filter.
struct WeekListView: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav

    private var city: City { Cities.city(dating.me.cityID) }

    var body: some View {
        let plans = dating.weekPlans(now: nav.now, cityID: city.id)
        let own = dating.ownWeekPlans(now: nav.now, cityID: city.id)
        let all = (plans + own).sorted { $0.start < $1.start }
        let hidesAll = !plans.contains { $0.status == .open } && dating.hiddenByFilter(now: nav.now, cityID: city.id) > 0
        ScrollViewReader { proxy in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Txt(T("week.title", city.name), .title).accessibilityAddTraits(.isHeader).padding(.top, 8)
                    if !plans.isEmpty { WeekSampleNote(color: Palette.sub).padding(.top, 2) }
                    DayBar(plans: plans, own: own, counts: true) { id in
                        withAnimation { proxy.scrollTo(id, anchor: .top) }
                    }
                    .padding(.bottom, 8)
                    ForEach(all) { plan in
                        Group {
                            if dating.isMine(plan) { OwnRow(plan: plan, calm: true) } else { PlanRow(plan: plan, calm: true) }
                        }
                        .id(plan.id)
                    }
                    if hidesAll {
                        NothingFits(city: city, besideAgreed: !all.isEmpty)
                    } else if all.isEmpty {
                        Txt(T("week.empty.title", city.name), .heading).padding(.top, 20)
                        Txt(T("week.empty.body")).padding(.top, 6)
                        Pill(T("propose.create")) { nav.showPropose = true }.padding(.top, 26)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Palette.margin)
                .padding(.bottom, 24)
            }
            .scrollForScreenshots()
        }
        .pushedPage { WeekFilterButton(cityID: city.id) }
    }
}

// MARK: Bausteine

private struct WeekFilterButton: View {
    @Environment(ActiveDatingService.self) private var dating
    @Environment(AppNav.self) private var nav
    let cityID: String
    var onPicture = false

    var body: some View {
        let active = dating.filter.activeCount(cityID: cityID)
        RoundButton(symbol: "line.3.horizontal.decrease", label: active > 0 ? T("filter.active", active) : T("filter.title"),
                    active: active > 0, onPicture: onPicture) { nav.showFilter = true }
            .accessibilityIdentifier("filterButton")
    }
}

/// „Beispiele, keine echten Personen“, immer ausgeschrieben. Ein Tipp öffnet die Erklärung.
private struct WeekSampleNote: View {
    @Environment(AppNav.self) private var nav
    let color: Color

    var body: some View {
        Button { nav.showCircles = true } label: {
            Txt(T("week.samples"), .foot, color, inset: 100)
                .multilineTextAlignment(.leading)
                // Gezeichnet eine Zeile, antippbar 44.
                .padding(.vertical, 13)
                .contentShape(Rectangle())
                .padding(.vertical, -13)
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("week.samples.hint"))
        .accessibilityIdentifier("sampleMark")
    }
}

/// Zwei Angaben in einer Zeile mit „·“, oder untereinander, wenn sie nicht passen.
private struct WeekPair: View {
    let first: String
    let second: String
    let role: TextRole

    var body: some View {
        ViewThatFits(in: .horizontal) {
            Txt(first + " · " + second, role).fixedSize()
            VStack(alignment: .leading, spacing: 1) {
                Txt(first, role)
                Txt(second, role)
            }
        }
    }
}

private extension View {
    /// Meldet die Höhe, gerundet, damit das Messen nie schwankt.
    func weekHeight(_ set: @escaping (CGFloat) -> Void) -> some View {
        background {
            GeometryReader { geo in
                Color.clear.onChange(of: PageFit.snapped(geo.size.height), initial: true) { _, height in set(height) }
            }
        }
    }
}
