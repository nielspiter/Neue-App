import SwiftUI
import SwiftData
import PhotoCore

/// „Sammelklagen“: nur Klagen, zu denen es noch keine Akte gibt; begonnene stehen allein unter „Akten“ (und „Fristen“).
/// Endet eine Anmeldung bald, steht sie groß oben. Darunter die übrigen Klagen nach Stand der Anmeldung; der Stand
/// steht einmal als Überschrift, jede Zeile sagt kurz, wer betroffen sein kann. Die Liste wird nachgeladen (Sammelklagen-P4).
@MainActor
struct ProceedingsView: View {
    @Environment(AppNav.self) private var nav
    @Environment(\.modelContext) private var context
    @Query private var cases: [CaseFile]
    @State private var store = CatalogStore.shared
    @State private var selected: Proceeding?
    @State private var country: String?
    @State private var match = ProceedingMatch()
    @State private var isAsking = false
    /// Akte, für die gerade der Tag der Anmeldung gewählt wird (neu angelegt wird sie erst beim Sichern).
    @State private var registering: CaseFile?
    @Environment(\.today) private var today

    private var joined: Set<String> { Set(cases.map(\.proceedingID).filter { !$0.isEmpty }) }

    /// Die Klage ganz oben: Ihre Anmeldung endet in höchstens 30 Tagen, und Sie haben noch keine Akte dazu.
    static func featured(_ list: [Proceeding], cases: [CaseFile], now: Date) -> Proceeding? {
        ProceedingCatalog.endingSoon(list, now: now).first { p in !cases.contains { $0.proceedingID == p.id } }
    }

    var body: some View {
        let list = store.proceedings
        let matching = match.apply(list, now: today)
        let top = Self.featured(matching, cases: cases, now: today)
        let begun = list.filter { joined.contains($0.id) }.count
        let shown = ProceedingCatalog.filtered(matching.filter { !joined.contains($0.id) && $0.id != top?.id }, country: country, now: today)
        // Endet eine Anmeldung bald, steht sie in ihrer Gruppe zuerst.
        let ending = ProceedingCatalog.endingSoon(shown, now: today)
        let others = ending + shown.filter { p in !ending.contains { $0.id == p.id } }
        let groups = ProceedingCatalog.byState(others, now: today)
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                VStack(alignment: .leading, spacing: 6) {
                    ScreenHeader(title: T("tab.proceedings"))
                    if store.isStale { StaleListHint(updated: store.updated) }
                    if let top {
                        featuredBlock(top)
                    } else {
                        Text(T("proc.intro")).font(Typo.text(17)).foregroundStyle(Palette.ink).lineSpacing(2)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                matchBlock(isEmpty: shown.isEmpty && top == nil)
                if ProceedingCatalog.countries(list).count > 1 { countryFilter(list) }
                ForEach(groups.indices, id: \.self) { i in
                    let state = groups[i].0
                    group(T(state == .open && top != nil ? "proc.more" : "proc.reg.\(state.rawValue)"), groups[i].1,
                          note: state == .open ? T("proc.deadline.short") : "")
                }
                if begun > 0 {
                    Button { nav.tab = .files } label: { LinkRow(title: T("proc.begun"), value: String(begun)) }
                        .buttonStyle(.plain)
                        .accessibilityIdentifier("begunClaims")
                }
                Link(destination: ProceedingCatalog.registerURL) {
                    Text(T("proc.register.all")).multilineTextAlignment(.leading).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.accent)
                        .frame(minHeight: 44)
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("proc.updated", store.updated.map { $0.longDay } ?? "–")).accessibilityIdentifier("catalogLine")
                    Text(T("proc.disclaimer"))
                }
                .font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.bottom, 24)
        }
        .background(Palette.paper)
        .statusBarShield(Palette.paper)
        .sheet(item: $selected) { p in NavigationStack { ProceedingDetail(proceeding: p) } }
        .sheet(isPresented: $isAsking) { MatchSheet(match: $match, list: store.proceedings) }
        .sheet(item: $registering) { c in
            StepDateSheet(file: c, action: .markRegistered) {
                if !cases.contains(where: { $0.uuid == c.uuid }) { context.insert(c) }
                try? context.save()
            }
        }
        .task { await store.refreshIfNeeded() }
        .refreshable { await store.refresh() }
    }

    // MARK: Bald zu Ende

    private func featuredBlock(_ p: Proceeding) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(p.localTitle()).font(Typo.lead(.semibold)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("featuredClaim")
            Text(p.shortAffected).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 2)
            badge(p).padding(.top, 2)
            if !p.verified { unverified.padding(.top, 2) }
            Group {
                if ClaimBand.fits(p, now: today) { ClaimBand(proceeding: p) } else { RegistrationDeadline(proceeding: p) }
            }
            .padding(.top, 10)
            MainButton(title: T("proc.go")) { selected = p }
                .accessibilityIdentifier("goRegister")
                .padding(.top, 20)
            Text(T("proc.freeShort")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .padding(.top, 8)
            TextLink(title: T("reg.markRegistered")) { alreadyRegistered(p) }
                .accessibilityIdentifier("alreadyRegistered")
                .padding(.top, 2)
        }
    }

    /// „Schon angemeldet“: Tag wählen; beim Sichern entsteht die Akte.
    /// Eine angemeldete Klage belegt den Gratis-Platz nicht (`Ledger.occupied`), darum gibt es hier keine Bezahlseite.
    private func alreadyRegistered(_ p: Proceeding) {
        registering = ProceedingDetail.newCase(p)
    }

    // MARK: Was betrifft Sie?

    private func matchBlock(isEmpty: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Hairline()
            Button { isAsking = true } label: { LinkRow(title: T("match.title"), value: T(match.isActive ? "match.on" : "match.three")) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("matchQuestions")
            Hairline()
            if match.isActive {
                Text(T(isEmpty ? "match.none" : "match.note")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 8)
                    .accessibilityIdentifier("matchNote")
                TextLink(title: T("match.reset")) { match = ProceedingMatch() }
                    .accessibilityIdentifier("matchReset")
            }
        }
    }

    // MARK: Liste

    private func group(_ title: String, _ items: [Proceeding], note: String = "") -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionTitle(String(title.prefix(1)).uppercased(with: AppLang.locale) + String(title.dropFirst()))
            if !note.isEmpty {
                Text(note).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 2)
            }
            RowStack(items: items) { p in
                Button { selected = p } label: { row(p) }.buttonStyle(.plain)
            }
        }
    }

    /// Land als eigener Filter (nur wenn es mehr als ein Land gibt): feine Textknöpfe, Akzent nur für die Auswahl.
    private func countryFilter(_ list: [Proceeding]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 18) {
                filterButton(T("proc.country.all"), nil)
                ForEach(ProceedingCatalog.countries(list), id: \.self) { code in
                    filterButton(Locale(identifier: AppLang.current).localizedString(forRegionCode: code) ?? code, code)
                }
            }
        }
    }

    private func filterButton(_ title: String, _ code: String?) -> some View {
        Button { country = code } label: {
            Text(title).font(Typo.text(15, country == code ? .semibold : .regular, .subheadline))
                .foregroundStyle(country == code ? Palette.accent : Palette.muted)
                .frame(minHeight: 44).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var unverified: some View {
        Text(T("proc.unverified.title")).font(Typo.text(13, .regular, .footnote)).foregroundStyle(Palette.muted)
    }

    /// Seit dem Nachladen dazugekommen oder, bei vorgemerkten Klagen, inzwischen offen; bis man den Eintrag öffnet.
    @ViewBuilder private func badge(_ p: Proceeding) -> some View {
        let opened = store.memory.hasOpened(p.id) && p.state(now: today) == .open
        if opened || store.memory.isNew(p.id, now: .now) {
            Text(T(opened ? "proc.nowOpen" : "proc.new")).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.accent)
                .accessibilityIdentifier("claimBadge")
        }
    }

    /// Name und kurz, wer betroffen sein kann. Steht der letzte Tag fest, auch dieser; und nur am betreffenden Eintrag, dass
    /// er noch nicht geprüft ist.
    private func row(_ p: Proceeding) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(p.localTitle()).font(Typo.text(17, .medium, .body)).foregroundStyle(Palette.ink)
                Text(p.shortAffected).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                if p.registrationUntil != nil {
                    let ends = p.endsSoon(now: today)
                    Text(ProceedingLine.deadline(p, now: today)).font(Typo.text(15, ends ? .semibold : .regular, .subheadline))
                        .foregroundStyle(ends ? Palette.accent : Palette.ink)
                }
                badge(p)
                if !p.verified { unverified }
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            Chevron()
        }
        .padding(.vertical, 12)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }
}

/// Drei kurze Fragen; jede Antwort gilt sofort und lässt sich wieder abwählen.
struct MatchSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var match: ProceedingMatch
    let list: [Proceeding]

    private var showButton: some View {
        MainButton(title: T("match.show")) { dismiss() }.accessibilityIdentifier("matchShow")
    }

    var body: some View {
        let areas = ProceedingMatch.areaChoices(list)
        let companies = match.companyChoices(list)
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                VStack(alignment: .leading, spacing: 0) {
                    SectionTitle(T("match.q.area"))
                    RowStack(items: areas) { area in
                        choice(T("proc.kind.\(area.rawValue)"), isOn: match.areas.contains(area)) { match.toggle(area: area, in: list) }
                    }
                }
                VStack(alignment: .leading, spacing: 0) {
                    SectionTitle(T("match.q.company"))
                    RowStack(items: companies) { p in
                        let name = String(p.defendant.prefix { $0 != "," })
                        choice(name, detail: p.localTitle(), isOn: match.companies.contains(p.defendant)) { match.toggle(company: p.defendant) }
                    }
                }
                VStack(alignment: .leading, spacing: 0) {
                    SectionTitle(T("match.q.open"))
                    choice(T("match.open.yes"), isOn: match.onlyOpen) { match.onlyOpen = true }
                    Hairline()
                    choice(T("match.open.all"), isOn: !match.onlyOpen) { match.onlyOpen = false }
                }
                if typeSize.isAccessibilitySize { showButton }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .background(Palette.paper)
        .fixedFooter(shown: !typeSize.isAccessibilitySize) { showButton }
        .fixedHeader { SheetHeader(title: T("match.title"), font: Typo.lead(.semibold), lines: 2) { dismiss() } }
        .presentationBackground(Palette.paper)
    }

    private func choice(_ title: String, detail: String = "", isOn: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(Typo.text(17, isOn ? .semibold : .regular)).foregroundStyle(Palette.ink)
                    if !detail.isEmpty {
                        Text(detail).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: "checkmark").font(Typo.fixed(16, .semibold, max: 28)).foregroundStyle(Palette.accent)
                    .opacity(isOn ? 1 : 0)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 10)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? [.isSelected] : [])
    }
}

/// Eine Zeile zur Frist einer Klage: der letzte Tag, sonst der nächste Termin, sonst ehrlich „steht noch nicht fest“.
enum ProceedingLine {
    static func deadline(_ p: Proceeding, now: Date = .now) -> String {
        switch p.state(now: now) {
        case .closed:
            return p.registrationUntil.flatMap { DayKey.date($0) }.map { T("proc.until.over", $0.longDay) } ?? T("proc.reg.closed")
        case .soon: return T("proc.line.soon")
        case .open, .unknown:
            if let until = p.registrationUntil.flatMap({ DayKey.date($0) }) { return T("proc.until", until.longDay) }
            if p.nextEvent == .hearing, let day = p.nextDate.flatMap({ DayKey.date($0) }), Deadlines.daysLeft(until: day, now: now) >= 0 {
                return T("proc.line.hearing", day.longDay)
            }
            return T("proc.line.noDate")
        }
    }
}

@MainActor
struct ProceedingDetail: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @Environment(CoreServices.self) private var core
    @Environment(AppNav.self) private var nav
    @Query private var cases: [CaseFile]
    @State private var store = CatalogStore.shared
    @Environment(\.today) private var today
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var problem: String?
    let proceeding: Proceeding

    private var big: Bool { typeSize.isAccessibilitySize }

    private var prepareButton: some View {
        MainButton(title: T("proc.prepare")) { prepare() }.accessibilityIdentifier("prepareRegistration")
    }

    /// Neue Akte zu einer Klage, noch nicht gespeichert.
    static func newCase(_ p: Proceeding) -> CaseFile {
        let c = CaseFile(kind: .proceeding, counterparty: p.defendant, reference: p.localTitle())
        c.proceedingID = p.id
        return c
    }

    var body: some View {
        let state = proceeding.state(now: today)
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(T("proc.kind.\(proceeding.kind.rawValue)"))
                    Text(T("proc.parties", proceeding.plaintiff, proceeding.defendant))
                }
                .font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                if store.isStale { StaleListHint(updated: store.updated) }
                if ClaimBand.fits(proceeding, now: today) {
                    ClaimBand(proceeding: proceeding, size: 68)
                } else if proceeding.registrationUntil != nil {
                    RegistrationDeadline(proceeding: proceeding)
                }
                Hairline()
                labeled(T("proc.affected"), proceeding.localAffected())
                if let court = proceeding.court {
                    labeled(T("proc.court"), court + (proceeding.caseNumber.map { " · " + T("proc.casenumber", $0) } ?? ""))
                }
                labeled(T("proc.reg"), registrationText)
                if state == .soon { WatchToggle(proceeding: proceeding) }
                labeled(T("proc.type"), T("proc.kindof.\(proceeding.procedureKind.rawValue)"))
                if state != .closed, proceeding.registrationUntil == nil { labeled(T("proc.deadline"), T("proc.deadline.rule")) }
                if let next = nextText { labeled(T("proc.next"), next) }
                if let asOf = proceeding.asOf.flatMap(ProceedingCatalog.day) {
                    labeled(T("proc.asof"), asOf.longDay)
                }
                Text(T(proceeding.verified ? "proc.verified.long" : "proc.unverified.long")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                if state != .closed {
                    Text(T("proc.free")).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Link(T("proc.source"), destination: proceeding.source).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.accent)
                    .frame(minHeight: 44)
                Link(T("proc.register.entry"), destination: proceeding.registerLink).font(Typo.text(15, .semibold, .subheadline)).foregroundStyle(Palette.accent)
                    .frame(minHeight: 44)
                if big, state != .closed { prepareButton }
            }
            .padding(.horizontal, 20)
            .padding(.bottom, 32)
        }
        .background(Palette.paper)
        .onAppear { store.markSeen(proceeding.id) }
        .tellsProblem($problem)
        .fixedFooter(shown: state != .closed && !big) { prepareButton }
        .fixedHeader { SheetHeader(title: proceeding.localTitle(), font: Typo.lead(.semibold), lines: 3) { dismiss() } }
    }

    /// Stand der Anmeldung laut Quelle, mit „offen seit …“, falls bekannt.
    private var registrationText: String {
        let now = proceeding.state(now: today)
        let state = T("proc.reg.\(now.rawValue).long")
        guard now != .closed, let since = proceeding.openSince.flatMap(ProceedingCatalog.day) else { return state }
        let day = since.longDay
        return state + " " + T("proc.openSince", day)
    }

    /// Nächster Termin; liegt er schon zurück, steht nichts Veraltetes da.
    private var nextText: String? {
        guard let event = proceeding.nextEvent else { return nil }
        guard let date = proceeding.nextDate.flatMap({ DayKey.date($0) }) else { return event == .eugh ? T("proc.next.eugh") : nil }
        guard Deadlines.daysLeft(until: date, now: today) >= 0 else { return nil }
        return T("proc.next.\(event.rawValue)", date.longDay)
    }

    private func labeled(_ label: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label).font(Typo.text(13, .medium, .footnote)).foregroundStyle(Palette.muted)
            Text(value).font(Typo.text(16, .regular, .body)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
        }
    }

    /// Legt eine Akte „Anmeldung vorbereiten“ an (eine je Verfahren).
    private func prepare() {
        if let existing = cases.first(where: { $0.proceedingID == proceeding.id }) {
            dismiss()
            nav.tab = .files
            nav.openCase = existing
            return
        }
        guard Ledger.canAdd(openCount: Ledger.occupied(cases), hasAccess: core.purchases.hasAccess) else {
            // Die Bezahlseite erscheint an der Wurzel der App: erst dieses Blatt schließen, sonst zeigt iOS sie nicht.
            dismiss()
            Task {
                try? await Task.sleep(for: .milliseconds(600))
                core.isPaywallPresented = true
            }
            return
        }
        let c = Self.newCase(proceeding)
        guard CaseStore.add([c], to: context) else {
            problem = T("save.failed")
            return
        }
        dismiss()
        nav.tab = .files
        nav.openCase = c
    }
}

/// Freiwillig bei Klagen mit „Anmeldung bald“: vormerken. Darunter steht nur dann ein Tag, wenn die Erinnerung wirklich geplant ist.
@MainActor
struct WatchToggle: View {
    let proceeding: Proceeding
    @Query private var cases: [CaseFile]
    @State private var store = CatalogStore.shared
    @State private var day: Date?
    @State private var isBlocked = false
    @Environment(\.scenePhase) private var scenePhase

    private var isOn: Bool { store.memory.isWatched(proceeding.id) }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Toggle(isOn: Binding(get: { isOn }, set: { change($0) })) {
                Text(T("watch.title")).font(Typo.text(16)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .toggleStyle(LineSwitchStyle())
            .accessibilityIdentifier("watchToggle")
            Text(note).font(Typo.text(15, .regular, .subheadline)).foregroundStyle(Palette.muted)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityIdentifier("watchNote")
        }
        .task { await check() }
        // Zurück aus den iOS-Einstellungen: Mitteilungen können jetzt erlaubt sein.
        .onChange(of: scenePhase) { _, phase in if phase == .active { Task { await check() } } }
    }

    private var note: String {
        guard isOn else { return T("watch.note") }
        if isBlocked { return T("watch.blocked") }
        return day.map { T("watch.on", $0.longDay) } ?? T("watch.note")
    }

    private func change(_ on: Bool) {
        store.setWatched(proceeding.id, on)
        let list = cases
        Task {
            if on, SentFlow.remindersOn, await Reminders.promise() == .ifAllowed { await Reminders.requestPermission() }
            await ReminderPlanner.refresh(cases: list)
            await check()
        }
    }

    private func check() async {
        let isAllowed = await Reminders.isAuthorized() && SentFlow.remindersOn
        isBlocked = isOn && !isAllowed
        let plan = ReminderPlanner.watchPlans([proceeding], memory: store.memory, cases: cases).first
        day = isAllowed ? plan.map(\.date).flatMap { $0 > .now ? $0 : nil } : nil
    }
}

/// Hinweis „Liste älter als 30 Tage“ (Sammelklagen-P4), auf der Liste und im Einzelbild.
struct StaleListHint: View {
    let updated: Date?

    var body: some View {
        let day = updated.map { $0.longDay } ?? "–"
        Text(T("proc.stale", day)).font(Typo.text(15, .semibold, .callout)).foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
        .accessibilityIdentifier("catalogStale")
    }
}
