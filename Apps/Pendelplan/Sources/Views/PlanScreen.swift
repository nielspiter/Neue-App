import SwiftUI
import PhotoCore

/// Plan: der Monat als Titel, darunter die Wochen als Straßen und die Nächte je Zuhause. Solange eine Anfrage offen ist, steht sie
/// mit „Antworten“ fest über der Menüleiste. Plan, Ferien, Termine, Absprachen, Jahr und Kalenderdatei sind je eine Zeile.
struct PlanScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Erster Tag des gezeigten Monats; nil = der laufende.
    @State private var picked: CivilDay?
    @State private var sheet: PlanSheet?
    @State private var message: ShareItems?
    @State private var problem: String?

    private var month: CivilDay { picked ?? store.today.firstOfMonth }

    var body: some View {
        Group {
            if let calculator = store.calculator { calendar(calculator) } else { empty }
        }
        .pageBackground()
        .statusBarCover()
        .sheet(item: $sheet) { PlanSheetContent(sheet: $0, year: month.year) }
        .sheet(item: $message) { ShareSheet(items: $0.items) }
        .tellsProblem($problem)
        .onAppear(perform: openForScreenshot)
    }

    private var empty: some View {
        FooterPage {
            ScreenTitle(T("plan.empty")).padding(.horizontal, Style.gutter).padding(.top, 12)
            EmptyHouses(height: typeSize.isAccessibilitySize ? 150 : 230).padding(.top, 48)
        } footer: {
            Button(T("today.noplan.button")) { sheet = .wizard }.buttonStyle(.ink)
        }
    }

    @ViewBuilder
    private func calendar(_ calculator: PlanCalculator) -> some View {
        if let first = store.pendingSwaps.first {
            FooterPage {
                monthPage(calculator, more: Array(store.pendingSwaps.dropFirst()))
            } footer: {
                request(first)
            }
        } else {
            ScrollView { monthPage(calculator, more: []).padding(.bottom, 28) }
        }
    }

    private func monthPage(_ calculator: PlanCalculator, more: [SwapRequest]) -> some View {
        FoldColumn(offset: 8) {
            header.padding(.horizontal, Style.gutter)
            MonthGrid(month: month, calculator: calculator, store: store) { sheet = .day($0) }
                .padding(.top, 10)
            MonthLegend(month: month, calculator: calculator, store: store)
                .padding(.top, 14)
                .padding(.horizontal, Style.gutter)
            ForEach(more) { swap in
                ArrowRow(text: SwapText.wish(swap, other: store.name(.other)), detail: SwapText.back(swap, other: store.name(.other)),
                         mark: HouseMark(swap.newCaretaker, isPlanned: true)) { sheet = .request(swap) }
                    .padding(.horizontal, Style.gutter)
            }
            rows(calculator)
        }
        .padding(.top, 8)
    }

    /// „Jana möchte die Kinder am Sa., 20. März“, was dafür zurückkommt, und die Antwort.
    private func request(_ swap: SwapRequest) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(SwapText.wish(swap, other: store.name(.other)))
                    .font(Style.text(.body, weight: .semibold))
                    .foregroundStyle(Style.ink)
                Text(SwapText.summary(swap, other: store.name(.other)))
                    .font(Style.text(.subheadline))
                    .foregroundStyle(Style.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement(children: .combine)
            Button(swap.requestedBy == .me ? T("swap.enter.answer") : T("swap.reply")) { sheet = .request(swap) }.buttonStyle(.ink)
        }
        .padding(.top, 4)
    }

    // MARK: Kopf

    private var header: some View {
        HStack(alignment: .center, spacing: 8) {
            ScreenTitle(Fmt.capitalized(Fmt.monthYear(month)), width: 240)
                .frame(maxWidth: .infinity, alignment: .leading)
            RoundButton(symbol: "chevron.left", label: T("plan.month.prev")) { picked = month.previousMonth }
            RoundButton(symbol: "chevron.right", label: T("plan.month.next")) { picked = month.nextMonth }
        }
    }

    /// „2-2-5-5, Übergabe um 16:30“
    private func planDetail(_ plan: CarePlan) -> String {
        let begins = store.today < plan.begins ? ", " + T("plan.begins", Fmt.day(plan.begins)) : ""
        return T("model.\(plan.model.rawValue)") + ", " + T("plan.handover", Fmt.time(plan.handoverMinutes)) + begins
    }

    // MARK: Zeilen

    /// Jede Zeile für sich, damit beim Öffnen keine halb unter der Anfrage liegt.
    private func rows(_ calculator: PlanCalculator) -> some View {
        Group {
            VStack(alignment: .leading, spacing: 0) {
                Rectangle().fill(Style.hairline).frame(height: 1)
                ArrowRow(text: T("plan.change"), detail: planDetail(calculator.plan)) { sheet = .wizard }.rowRule()
            }
            .padding(.top, 18)
            .padding(.horizontal, Style.gutter)
            .takesSlack()
            Group {
                holidayRow
                ArrowRow(text: T("plan.events"), value: nextEvent) { sheet = .events }.rowRule()
                ArrowRow(text: T("plan.swaps"), value: store.data.swaps.isEmpty ? nil : "\(store.data.swaps.count)") { sheet = .swaps }
                    .rowRule()
                ArrowRow(text: T("plan.year", "\(month.year)")) { sheet = .year }.rowRule()
                ArrowRow(text: T("plan.ics"), detail: T("plan.ics.note") + " " + T("ics.update.note")) { shareCalendar(calculator) }
                    .rowRule()
                ArrowRow(text: T("plan.msg")) { message = ShareItems(items: [ShareText.handovers(calculator, today: store.today, names: store.publicNames)]) }
            }
            .padding(.horizontal, Style.gutter)
        }
    }

    private var nextEvent: String? { store.upcomingEvents.first.map { Fmt.dayMonth($0.day) } }

    /// „Osterferien ab 22. März“, rechts „nicht geteilt“.
    private var holidayRow: some View {
        let next = SchoolBreak.next(store: store, hasAccess: core.purchases.hasAccess)
        let split = store.data.holidaySplit.enabled ? T("plan.split.on") : T("plan.split.off")
        return ArrowRow(text: next.map { $0.text(today: store.today) } ?? T("plan.holidays"), value: next == nil ? nil : split) {
            sheet = .holidays
        }
        .rowRule()
    }

    private func shareCalendar(_ calculator: PlanCalculator) {
        let span = DayRange(store.today, store.today.adding(days: 365))
        let changes = calculator.changeovers(in: span)
        let text = CalendarExport.ics(changeovers: changes, names: store.publicNames, place: calculator.plan.handoverPlace,
                                      placeOn: { calculator.plan(on: $0).handoverPlace },
                                      events: store.data.events.flatMap { $0.occurrences(in: span) }, children: store.data.children)
        if let url = CalendarExport.writeFile(text, name: T("ics.filename.plan")) {
            sheet = .share(SharedFile(url: url))
        } else {
            problem = T("export.failed")
        }
    }

    /// Nur für automatische Bildschirmfotos (`-shotSheet day|request|year|event`).
    private func openForScreenshot() {
        switch ScreenshotSupport.takeSheet(["day", "request", "year", "event", "wizard", "holidays", "events", "swaps"]) {
        case "day": sheet = .day(store.today)
        case "request": sheet = store.pendingSwaps.first.map { PlanSheet.request($0) }
        case "year": sheet = .year
        case "event": sheet = store.upcomingEvents.first.map { PlanSheet.event($0) }
        case "events": sheet = .events
        case "swaps": sheet = .swaps
        case "holidays": sheet = .holidays
        case "wizard": sheet = .wizard
        default: break
        }
    }
}

/// Datei zum Teilen über das Teilen-Menü.
struct SharedFile: Identifiable {
    let url: URL
    var id: String { url.absoluteString }
}

/// Was sich über dem Plan öffnet.
enum PlanSheet: Identifiable {
    case day(CivilDay)
    case event(FamilyEvent)
    case request(SwapRequest)
    case share(SharedFile)
    case events, swaps, holidays, year, wizard

    var id: String {
        switch self {
        case .day(let day): return "day-" + day.iso
        case .event(let event): return "event-" + event.id.uuidString
        case .request(let swap): return "request-" + swap.id.uuidString
        case .share(let file): return "share-" + file.id
        case .events: return "events"
        case .swaps: return "swaps"
        case .holidays: return "holidays"
        case .year: return "year"
        case .wizard: return "wizard"
        }
    }
}

private struct PlanSheetContent: View {
    @Environment(DataStore.self) private var store
    let sheet: PlanSheet
    let year: Int

    var body: some View {
        switch sheet {
        case .day(let day): DaySheet(day: day)
        case .event(let event): EventEditor(event: event, isNew: !store.data.events.contains { $0.id == event.id })
        case .request(let swap): RequestPage(id: swap.id)
        case .share(let file): ShareSheet(items: [file.url])
        case .events: EventListSheet()
        case .swaps: SwapListSheet()
        case .holidays: HolidaySheet()
        case .year: YearShareSheet(year: year)
        case .wizard: PlanWizard(onDone: {})
        }
    }
}

/// Die nächsten Schulferien des Bundeslandes oder eigene Ferien.
struct SchoolBreak: Equatable {
    /// nil = selbst eingetragen.
    var kind: String?
    var range: DayRange

    @MainActor
    static func next(store: DataStore, hasAccess: Bool) -> SchoolBreak? {
        guard hasAccess else { return nil }
        var list = store.data.ownHolidays.map { SchoolBreak(kind: nil, range: $0) }
        if let state = store.data.state, let file = store.holidayFile {
            list += file.periods(for: state).compactMap { period in
                period.range.map { SchoolBreak(kind: period.kind, range: $0) }
            }
        }
        return list.filter { $0.range.end >= store.today }.min { $0.range.start < $1.range.start }
    }

    /// „Osterferien ab 22. März“, während der Ferien „Osterferien bis 2. Apr.“
    func text(today: CivilDay) -> String {
        let name = kind.map { T("vacation.\($0)") } ?? T("plan.own.name")
        return range.start > today ? T("plan.break.from", name, Fmt.dayMonth(range.start))
            : T("plan.break.until", name, Fmt.dayMonth(range.end))
    }
}

/// Offene Anfrage im Tagesblatt: wer die Kinder dann hat, was dafür zurückkommt, und der Weg zur Antwort.
struct RequestCard: View {
    @Environment(DataStore.self) private var store
    let swap: SwapRequest
    let onAnswer: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            RowFace(text: SwapText.wish(swap, other: store.name(.other)), detail: SwapText.summary(swap, other: store.name(.other)),
                    mark: HouseMark(swap.newCaretaker, isPlanned: true), isStrong: true, showsArrow: false)
                .accessibilityElement(children: .combine)
            Button(swap.requestedBy == .me ? T("swap.enter.answer") : T("swap.reply"), action: onAnswer).buttonStyle(.ink)
        }
    }
}

/// Anfrage beantworten: die betroffenen Wochenenden, wie sie jetzt sind und wie sie nach dem Tausch wären. Der andere Elternteil hat die App
/// nicht. Darum steht hier, wer die Anfrage eingetragen hat, und Frage oder Antwort gehen als Nachricht hinaus, nur wenn man sie
/// selbst über das Teilen-Menü schickt.
struct RequestPage: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let id: UUID
    @State private var message: ShareItems?
    @State private var editing: SwapRequest?

    private var other: String { store.name(.other) }

    var body: some View {
        Group {
            if let swap = store.data.swaps.first(where: { $0.id == id }) { page(swap) } else { Color.clear.onAppear { dismiss() } }
        }
        .pageBackground()
        .sheet(item: $message) { ShareSheet(items: $0.items) }
        .sheet(item: $editing) { SwapSheet(swap: $0) }
    }

    private func page(_ swap: SwapRequest) -> some View {
        FooterPage {
            VStack(alignment: .leading, spacing: 6) {
                TitleBar(title: title(swap)) { dismiss() }
                Text(lead(swap))
                    .font(Style.text(.body))
                    .foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Style.gutter)
            .padding(.top, 16)
            SwapHouses(swap: swap, calculator: store.calculator, names: store.houseNames).padding(.top, 28)
            VStack(alignment: .leading, spacing: 4) {
                Text(source(swap))
                    .font(Style.text(.subheadline))
                    .foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                if swap.response == .pending {
                    TextButton(T("swap.edit")) { editing = swap }
                }
            }
            .padding(.horizontal, Style.gutter)
            .padding(.top, 20)
        } footer: {
            if swap.response == .pending { answers(swap) } else { answered(swap) }
        }
    }

    // MARK: Worte

    private func title(_ swap: SwapRequest) -> String {
        switch swap.response {
        case .accepted, .declined: return SwapText.outcome(swap.response)
        case .pending:
            guard swap.returnDay != nil else { return SwapText.wish(swap, other: other) }
            return swap.requestedBy == .me ? T("swap.title.me") : T("swap.title.other", other)
        }
    }

    private func lead(_ swap: SwapRequest) -> String {
        guard swap.response == .pending, swap.returnDay != nil else { return SwapText.summary(swap, other: other) }
        return Fmt.sentence(SwapText.wish(swap, other: other)) + " " + SwapText.summary(swap, other: other)
    }

    private func source(_ swap: SwapRequest) -> String {
        guard swap.response == .pending else {
            // Wer geantwortet hat, weiß es schon.
            return swap.requestedBy == .me ? T("swap.told.me", other) : T("swap.told.other", other)
        }
        let day = Fmt.dayMonth(CivilDay(swap.createdAt))
        return T(swap.requestedBy == .me ? "swap.source.me" : "swap.source.other", other, day)
    }

    // MARK: Knöpfe

    @ViewBuilder
    private func answers(_ swap: SwapRequest) -> some View {
        let mine = swap.requestedBy == .me
        if mine {
            Button { message = ShareItems(items: [SwapText.question(swap)]) } label: {
                Label(T("swap.send.question"), systemImage: "square.and.arrow.up")
            }
            .buttonStyle(.soft)
        }
        ButtonPair {
            Button(mine ? T("swap.other.no", other) : T("swap.me.no")) { answer(.declined) }.buttonStyle(.soft)
        } second: {
            Button(mine ? T("swap.other.yes", other) : T("swap.me.yes")) { answer(.accepted) }.buttonStyle(.ink)
        }
    }

    @ViewBuilder
    private func answered(_ swap: SwapRequest) -> some View {
        if swap.requestedBy == .other {
            Button { message = ShareItems(items: [SwapText.reply(swap)]) } label: {
                Label(T("swap.send.answer"), systemImage: "square.and.arrow.up")
            }
            .buttonStyle(.ink)
            Button(T("common.done")) { dismiss() }.buttonStyle(.soft)
        } else {
            Button(T("common.done")) { dismiss() }.buttonStyle(.ink)
        }
    }

    private func answer(_ response: SwapResponse) {
        Haptics.success()
        let today = store.today
        store.update { $0.answerSwap(id, response, on: today) }
    }
}

/// Die betroffenen Wochenenden vorher und nachher: oben, wie der Plan jetzt ist, darunter, wie er mit dem Tausch wäre. Die
/// getauschten Tage sind wie im Kalender gestrichelt umrandet, solange nichts vereinbart ist. Abgelehnt: nur der Plan, wie er bleibt.
struct SwapHouses: View {
    struct Part: Equatable, Identifiable {
        let role: ParentRole
        let range: DayRange
        var id: String { range.start.iso + role.rawValue }
    }

    let swap: SwapRequest
    let calculator: PlanCalculator?
    let names: ParentNames
    /// Flacher, über den Feldern beim Eintragen.
    var isCompact = false

    nonisolated static func parts(_ swap: SwapRequest) -> [Part] {
        var result = [Part(role: swap.newCaretaker, range: swap.range)]
        if let back = swap.returnRange { result.append(Part(role: swap.newCaretaker.opposite, range: back)) }
        return result.sorted { $0.range.start < $1.range.start }
    }

    /// Gezeigte Tage: das ganze Wochenende ab Freitag, sonst je ein Tag davor und danach. Was sich überschneidet, wird eins.
    nonisolated static func windows(_ swap: SwapRequest) -> [DayRange] {
        var result: [DayRange] = []
        for part in parts(swap) {
            let next = window(part.range)
            if let last = result.last, next.start <= last.end {
                result[result.count - 1] = DayRange(last.start, max(last.end, next.end))
            } else {
                result.append(next)
            }
        }
        return result
    }

    nonisolated private static func window(_ range: DayRange) -> DayRange {
        let friday = range.start.adding(days: 5 - range.start.isoWeekday)
        let sunday = friday.adding(days: 2)
        if range.start >= friday, range.end <= sunday { return DayRange(friday, sunday) }
        return DayRange(range.start.adding(days: -1), range.end.adding(days: 1))
    }

    /// Bei wem die Kinder in jeder Nacht sind, ohne (`after` = false) oder mit diesem Tausch. Vor dem ersten Plan nil.
    nonisolated static func roles(_ swap: SwapRequest, calculator: PlanCalculator?, in range: DayRange, after: Bool) -> [ParentRole?] {
        var plan = calculator
        plan?.swaps.removeAll { $0.id == swap.id }
        return range.days.map { day -> ParentRole? in
            let new = swap.caretaker(on: day)
            if after, let new { return new }
            if let plan, day >= plan.firstDay { return plan.caretaker(on: day) }
            return new?.opposite
        }
    }

    private var look: StreetLook { isCompact ? .weekendCompact : .weekend }

    var body: some View {
        let windows = Self.windows(swap)
        // Bis vier Nächte passen zwei Zeiträume nebeneinander.
        let isBeside = windows.allSatisfy { $0.count <= 4 }
        VStack(spacing: 20) {
            if isBeside {
                board(windows)
            } else {
                ForEach(windows, id: \.self) { board([$0]) }
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
    }

    private var spoken: String {
        Self.parts(swap).map { names($0.role) + ": " + Fmt.daysBrief($0.range) }.joined(separator: ", ")
    }

    private func board(_ windows: [DayRange]) -> some View {
        let isDeclined = swap.response == .declined
        return VStack(alignment: .leading, spacing: 0) {
            if !isDeclined { caption(T("swap.before")) }
            streets(windows, after: false)
            if !isDeclined {
                caption(T("swap.after")).padding(.top, isCompact ? 10 : 18)
                streets(windows, after: true)
            }
            HStack(alignment: .top, spacing: Self.gap) {
                ForEach(windows, id: \.self) { days(under: $0, after: !isDeclined) }
            }
            .padding(.horizontal, Style.gutter)
        }
    }

    private static let gap: CGFloat = 18

    private func caption(_ text: String) -> some View {
        FieldLabel(text).padding(.horizontal, Style.gutter).padding(.bottom, isCompact ? 4 : 8)
    }

    private func streets(_ windows: [DayRange], after: Bool) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: Self.gap) {
                ForEach(windows, id: \.self) { window in
                    FittedStreet(runs: runs(window, after: after), look: look, names: names)
                }
            }
            .padding(.horizontal, Style.gutter)
            GroundLine()
        }
    }

    private func runs(_ window: DayRange, after: Bool) -> [RangeBand.Run] {
        RangeBand.runs(Self.roles(swap, calculator: calculator, in: window, after: after))
    }

    /// Wochentag und Zahl unter jeder Nacht; bei sehr langen Zeiträumen nur der Zeitraum.
    @ViewBuilder
    private func days(under window: DayRange, after: Bool) -> some View {
        if window.count <= 14 {
            let changed = window.days.filter { swap.caretaker(on: $0) != nil }
            GeometryReader { proxy in
                DayRow(days: window.days, layout: StreetLayout(runs: runs(window, after: after), width: proxy.size.width, look: look),
                       strong: swap.response == .accepted ? changed : [], asked: swap.response == .pending ? changed : [])
            }
            .frame(height: DayRow.height)
        } else {
            Text(Fmt.daysBrief(window))
                .font(Style.text(.body, weight: .semibold))
                .foregroundStyle(Style.ink)
                .frame(maxWidth: .infinity)
                .padding(.top, 12)
        }
    }
}

enum SwapText {
    /// „Jana möchte die Kinder am Sa., 20. März“: wer fragt und bei wem die Kinder dann wären.
    static func wish(_ swap: SwapRequest, other: String) -> String {
        let days = Fmt.daysBrief(swap.range)
        switch (swap.requestedBy, swap.newCaretaker) {
        case (.other, .other): return T("swap.wish.other.other", other, days)
        case (.other, .me): return T("swap.wish.other.me", other, days)
        case (.me, .me): return T("swap.wish.me.me", other, days)
        case (.me, .other): return T("swap.wish.me.other", other, days)
        }
    }

    /// „Dafür Sa., 27. März bei dir“ oder „Ohne Tag zurück“.
    static func back(_ swap: SwapRequest, other: String) -> String {
        guard let range = swap.returnRange else { return T("swap.back.none") }
        let place = swap.newCaretaker == .me ? T("at.other", other) : T("at.you")
        return T("swap.back", Fmt.daysBrief(range), place)
    }

    /// „Geburtstag Oma. Dafür Sa., 27. März bei dir.“
    static func summary(_ swap: SwapRequest, other: String) -> String {
        ([swap.note.trimmingCharacters(in: .whitespacesAndNewlines)].filter { !$0.isEmpty } + [back(swap, other: other)])
            .map(Fmt.sentence).joined(separator: " ")
    }

    /// „Tausch vereinbart“ / „Kein Tausch“
    static func outcome(_ response: SwapResponse) -> String { response == .accepted ? T("swap.done.yes") : T("swap.done.no") }

    /// „1 Nacht von dir zu Jana“
    static func move(_ swap: SwapRequest, other: String) -> String {
        TN("count.nights", swap.movedNights) + " "
            + (swap.newCaretaker == .me ? T("swap.move.toMe", other) : T("swap.move.toOther", other))
    }

    /// Frage an den anderen Elternteil, aus meiner Sicht geschrieben. Ohne Namen und ohne die eigene Notiz.
    static func question(_ swap: SwapRequest) -> String { T("swap.msg.ask") + " " + days(swap) }

    /// Antwort an den anderen Elternteil.
    static func reply(_ swap: SwapRequest) -> String {
        swap.response == .accepted ? T("swap.msg.yes") + " " + days(swap) : Fmt.sentence(T("swap.msg.no", Fmt.daysBrief(swap.range)))
    }

    /// „Die Kinder sind dann bei dir: Sa., 20. März. Dafür bei mir: Sa., 27. März.“
    private static func days(_ swap: SwapRequest) -> String {
        let toMe = swap.newCaretaker == .me
        var parts = [T(toMe ? "swap.msg.at.me" : "swap.msg.at.other", Fmt.daysBrief(swap.range))]
        if let back = swap.returnRange { parts.append(T(toMe ? "swap.msg.back.other" : "swap.msg.back.me", Fmt.daysBrief(back))) }
        return parts.map(Fmt.sentence).joined(separator: " ")
    }
}

/// Alle Absprachen mit Antwort und Datum; neue eintragen, vorhandene ändern.
struct SwapListSheet: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var edit: SwapRequest?

    var body: some View {
        let list = store.data.swaps.sorted { $0.day > $1.day }
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if list.isEmpty {
                        Text(T("plan.swaps.empty")).font(Style.text(.body)).foregroundStyle(Style.mute).padding(.vertical, 12)
                    }
                    ForEach(list) { swap in
                        ArrowRow(text: Fmt.days(swap.range), detail: detail(swap), value: state(swap),
                                 mark: HouseMark(swap.newCaretaker, isPlanned: swap.response != .accepted)) { edit = swap }
                            .rowRule()
                    }
                    AddRow(text: T("plan.swap.add")) {
                        edit = SwapRequest.proposal(on: store.today.adding(days: 1), calculator: store.calculator)
                    }
                }
                .padding(.horizontal, Style.gutter)
                .padding(.vertical, 8)
            }
            .pageBackground()
            .navigationTitle(T("plan.swaps"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
            .sheet(item: $edit) { SwapSheet(swap: $0) }
        }
    }

    private func detail(_ swap: SwapRequest) -> String {
        var parts = [SwapText.move(swap, other: store.name(.other)), SwapText.back(swap, other: store.name(.other))]
        if !swap.note.isEmpty { parts.append(swap.note) }
        parts.append(T("swap.by", store.name(swap.requestedBy)))
        if let day = swap.respondedOn { parts.append(T("report.answered", Fmt.day(day))) }
        return parts.joined(separator: ", ")
    }

    /// „wartet auf dich“ / „wartet auf Jana“, danach der Stand.
    private func state(_ swap: SwapRequest) -> String {
        guard swap.response == .pending else { return T("swap.\(swap.response.rawValue)") }
        return swap.requestedBy == .me ? T("swap.wait.other", store.name(.other)) : T("swap.wait.me")
    }
}

/// Kommende Termine; neue eintragen, vorhandene ändern.
struct EventListSheet: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var edit: FamilyEvent?

    var body: some View {
        let list = store.upcomingEvents
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if list.isEmpty {
                        Text(T("plan.events.empty")).font(Style.text(.body)).foregroundStyle(Style.mute).padding(.vertical, 12)
                    }
                    ForEach(list) { event in
                        ArrowRow(text: event.title, detail: EventText.line(event, store: store)) { edit = event }
                            .rowRule()
                    }
                    AddRow(text: T("event.new")) { edit = FamilyEvent(title: "", day: store.today) }
                }
                .padding(.horizontal, Style.gutter)
                .padding(.vertical, 8)
            }
            .pageBackground()
            .navigationTitle(T("plan.events"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
            .sheet(item: $edit) { event in
                EventEditor(event: event, isNew: !store.data.events.contains { $0.id == event.id })
            }
        }
    }
}

/// Ferien und Feiertage: Feiertage des Jahres, Schulferien, Aufteilung, eigene Ferien.
struct HolidaySheet: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var addOwn = false
    @State private var showPlus = false

    var body: some View {
        NavigationStack {
            List {
                if core.purchases.hasAccess {
                    schoolSection
                    ownSection
                } else {
                    plusSection
                }
                feastSection
            }
            .scrollContentBackground(.hidden)
            .pageBackground()
            .font(Style.text(.body))
            .foregroundStyle(Style.ink)
            .navigationTitle(T("plan.holidays"))
            .undoBar()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
            .sheet(isPresented: $addOwn) { OwnHolidaySheet(today: store.today) }
            .plusPage(isPresented: $showPlus)
        }
    }

    private var schoolSection: some View {
        Section {
            if let state = store.data.state, let file = store.holidayFile {
                let list = file.periods(for: state).filter { ($0.range?.end ?? store.today) >= store.today }.prefix(6)
                ForEach(Array(list), id: \.self) { period in
                    if let range = period.range {
                        LabeledContent(T("vacation.\(period.kind)"), value: Fmt.days(range))
                    }
                }
            }
            splitToggle
        } footer: {
            VStack(alignment: .leading, spacing: 6) {
                if store.data.state == nil {
                    Text(T("plan.holidays.nostate"))
                } else if let file = store.holidayFile, let asOf = CivilDay(iso: file.asOf) {
                    Text(T("plan.school.source", Fmt.dayFull(asOf), Fmt.dayFull(file.coversUntil.flatMap { CivilDay(iso: $0) } ?? asOf)))
                }
                if store.data.holidaySplit.enabled {
                    Text(T("plan.split.hint", "\(SchoolHolidayFile.shortestSplit)"))
                    Text(T("plan.split.fromtoday"))
                }
            }
        }
    }

    @ViewBuilder
    private var splitToggle: some View {
        Toggle(T("plan.split"), isOn: Binding(
            get: { store.data.holidaySplit.enabled },
            set: { value in store.changeHolidays { $0.holidaySplit.enabled = value } }
        ))
        .tint(Style.toggleOn)
        if store.data.holidaySplit.enabled {
            ParentPicker(title: T("plan.split.even"), role: Binding(
                get: { store.data.holidaySplit.firstHalfInEvenYears },
                set: { value in store.changeHolidays { $0.holidaySplit.firstHalfInEvenYears = value } }
            ))
        }
    }

    private var ownSection: some View {
        Section {
            ForEach(store.data.ownHolidays, id: \.self) { range in
                HStack {
                    Text(T("plan.own.range", Fmt.dayFull(range.start), Fmt.dayFull(range.end)))
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Button {
                        let today = store.today
                        store.remove(T("undo.holiday")) { data in
                            data.changeHolidays(on: today) { $0.ownHolidays.removeAll { $0 == range } }
                        }
                    } label: {
                        Image(systemName: "trash")
                            .frame(width: Style.tap, height: Style.tap)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("common.delete"))
                }
            }
            Button { addOwn = true } label: { Label(T("plan.own.add"), systemImage: "plus") }
        }
    }

    /// Wer die Aufteilung mit Plus eingeschaltet hat, kann sie auch ohne Plus wieder ausschalten.
    private var plusSection: some View {
        Section {
            if store.data.holidaySplit.enabled { splitToggle }
            Button(T("plus.open")) { showPlus = true }.fontWeight(.semibold)
        } footer: {
            Text(T("plan.holidays.plus", Brand.plusName))
        }
    }

    private var feastSection: some View {
        Section {
            if let state = store.data.state {
                ForEach(PublicHolidays.list(year: store.today.year, state: state), id: \.self) { feast in
                    LabeledContent(T("holiday.\(feast.key)"), value: Fmt.dayShort(feast.day))
                }
            }
        } header: {
            Text(T("plan.feasts", "\(store.today.year)"))
        } footer: {
            Text(store.data.state.map { T("plan.holidays.state", $0.officialName) } ?? T("plan.holidays.nostate"))
        }
    }
}

/// Zeichen eines Monats: Termin, offene Anfrage, Feiertag.
struct MonthMarks {
    var events: Set<CivilDay> = []
    /// Angefragte Tage und zu wem die Kinder dann sollen, auch die Tage, die dafür zurückkommen.
    var requests: [CivilDay: ParentRole] = [:]
    var feasts: Set<CivilDay> = []

    init(range: DayRange, state: GermanState?, events: [CivilDay], requests: [SwapRequest]) {
        self.events = Set(events.filter(range.contains))
        for request in requests {
            for day in request.ranges.compactMap({ $0.intersection(range) }).flatMap(\.days) {
                self.requests[day] = request.caretaker(on: day)
            }
        }
        if let state {
            for year in range.start.year...range.end.year {
                feasts.formUnion(PublicHolidays.list(year: year, state: state).map(\.day).filter(range.contains))
            }
        }
    }

    @MainActor
    init(month: CivilDay, store: DataStore) {
        let range = DayRange.month(month.year, month.month)
        self.init(range: range, state: store.data.state,
                  events: store.data.events.flatMap { $0.occurrences(in: range) }.flatMap(\.range.days),
                  requests: store.pendingSwaps)
    }
}

/// Monatskalender: jede Woche eine Straße, die Häuser sind ganze Aufenthalte. Reicht einer über das Wochenende, läuft sein Haus
/// über den Rand und kommt in der nächsten Zeile wieder herein. Gelb = heute, schwarzer Kreis = Termin, Strich = Feiertag,
/// gestrichelt = angefragt. Vergangene Tage sind blass, die des Nachbarmonats noch blasser, Tage vor dem ersten Plan ohne Haus.
struct MonthGrid: View {
    let month: CivilDay
    let calculator: PlanCalculator
    let store: DataStore
    let onSelect: (CivilDay) -> Void
    @ScaledMetric(relativeTo: .body) private var unit: CGFloat = 1

    /// Wachstum gegenüber der Standardschrift.
    private var scale: CGFloat { min(max(unit, 1), 1.4) }
    private var height: CGFloat { 66 * scale }
    private var roof: CGFloat { 20 * scale }
    private var sign: CGFloat { 31 * min(scale, 1.3) }

    var body: some View {
        let marks = MonthMarks(month: month, store: store)
        let weeks = Self.weeks(of: month)
        VStack(spacing: 6) {
            HStack(spacing: 0) {
                ForEach(weeks[0]) { day in
                    Text(Fmt.weekdayShort(day))
                        .font(Style.text(.footnote))
                        .foregroundStyle(Style.mute)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, Style.gutter)
            .accessibilityHidden(true)
            // So eng, dass die Legende auch auf dem 17e mit Luft über der Anfrage endet.
            VStack(spacing: 9) {
                ForEach(weeks.indices, id: \.self) { index in week(weeks[index], marks: marks) }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// Volle Wochen von Montag bis Sonntag, die den Monat enthalten.
    nonisolated static func weeks(of month: CivilDay) -> [[CivilDay]] {
        let first = month.firstOfMonth
        let monday = first.adding(days: 1 - first.isoWeekday)
        let count = (monday.days(until: first.lastOfMonth) + 7) / 7
        return (0..<count).map { row in (0..<7).map { monday.adding(days: row * 7 + $0) } }
    }

    /// Wie stark ein Tag zurücktritt: heute und künftig gar nicht.
    private func paleness(_ day: CivilDay) -> Double {
        if !isInMonth(day) { return 0.86 }
        return isPast(day) ? 0.7 : 0
    }

    private func isPast(_ day: CivilDay) -> Bool { day < store.today }

    private func isInMonth(_ day: CivilDay) -> Bool { day.year == month.year && day.month == month.month }

    private func week(_ days: [CivilDay], marks: MonthMarks) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(days) { day in cell(day, marks: marks) }
            }
            .padding(.horizontal, Style.gutter)
            .frame(height: height)
            .background { WeekHouses(days: days, stays: WeekHouses.stays(days, calculator: calculator), roof: roof, paleness: paleness) }
            .clipped()
            Rectangle().fill(Style.curb).frame(height: 1.5)
        }
    }

    private func cell(_ day: CivilDay, marks: MonthMarks) -> some View {
        Button { onSelect(day) } label: {
            face(day, marks: marks)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(cellLabel(day, marks: marks))
        .accessibilityHint(T("plan.day.hint"))
    }

    private func face(_ day: CivilDay, marks: MonthMarks) -> some View {
        let isToday = day == store.today && isInMonth(day)
        let isEvent = marks.events.contains(day)
        return Text(verbatim: "\(day.day)")
            .font(Style.number(.body, weight: isToday || isEvent ? .semibold : isPast(day) ? .regular : .medium))
            .foregroundStyle(color(day, isToday: isToday, isEvent: isEvent))
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .frame(width: sign, height: sign)
            .background {
                if isEvent { Circle().fill(isPast(day) ? Style.mute : Style.ink).padding(isToday ? 2 : 0) }
            }
            .background {
                if isToday { RoundedRectangle(cornerRadius: 4, style: .continuous).fill(Style.light) }
            }
            .background {
                if isToday { shine }
            }
            .overlay {
                if marks.requests[day] != nil {
                    AskedFrame(color: onHouse(day), scale: scale)
                }
            }
            .overlay(alignment: .bottom) {
                if marks.feasts.contains(day) {
                    Capsule().fill(isEvent ? Style.onInk : isToday ? Style.onLight : onHouse(day))
                        .frame(width: 14 * scale, height: 2.2 * scale)
                        .padding(.bottom, 3)
                }
            }
            .padding(.bottom, 4)
    }

    /// Höchstens so weit wie ein Tag breit ist, sonst schiene das Licht bei großer Schrift auf das Haus nebenan.
    private var shine: some View {
        let reach = min(sign * 0.9, 26)
        let stops = [Gradient.Stop(color: Style.light.opacity(0.7), location: 0.3), Gradient.Stop(color: Style.light.opacity(0), location: 1)]
        return Circle()
            .fill(RadialGradient(gradient: Gradient(stops: stops), center: .center, startRadius: 0, endRadius: reach))
            .frame(width: reach * 2, height: reach * 2)
    }

    private func color(_ day: CivilDay, isToday: Bool, isEvent: Bool) -> Color {
        if isEvent { return Style.onInk }
        if isToday { return Style.onLight }
        return onHouse(day)
    }

    /// Schrift auf dem Haus dieses Tages.
    private func onHouse(_ day: CivilDay) -> Color {
        guard isInMonth(day), day >= calculator.firstDay else { return Style.mute }
        // Vergangene Häuser sind blass, darauf ist nur `ink` gut lesbar.
        return isPast(day) ? Style.ink : Style.onHome(calculator.caretaker(on: day))
    }

    private func cellLabel(_ day: CivilDay, marks: MonthMarks) -> String {
        var parts = [Fmt.day(day)]
        if day == store.today { parts.append(T("today.word")) }
        if day >= calculator.firstDay { parts.append(store.place(calculator.caretaker(on: day))) }
        if let change = calculator.changeovers(in: DayRange(day, day)).first {
            parts.append(T("plan.handover", Fmt.time(change.minutes)))
        }
        if marks.feasts.contains(day) { parts.append(T("plan.mark.holiday")) }
        if marks.requests[day] != nil { parts.append(T("plan.mark.request")) }
        if marks.events.contains(day) { parts.append(T("today.stamp.event")) }
        return parts.joined(separator: ", ")
    }
}

/// Häuser einer Kalenderwoche samt den Teilen, die aus der vorigen und in die nächste Woche laufen.
struct WeekHouses: View {
    struct Stay: Equatable, Identifiable {
        /// Spalte des ersten Tages; kleiner als 0, wenn der Aufenthalt vor dieser Woche beginnt.
        var id: Int
        var role: ParentRole
        var days: Int
    }

    let days: [CivilDay]
    let stays: [Stay]
    let roof: CGFloat
    /// Schleier je Tag: 0 = kräftig.
    let paleness: (CivilDay) -> Double

    /// Tage nebeneinander, die gleich blass sind.
    struct Veil: Equatable, Identifiable {
        var id: Int
        var last: Int
        var strength: Double
    }

    nonisolated static func veils(_ strengths: [Double]) -> [Veil] {
        var result: [Veil] = []
        for (index, strength) in strengths.enumerated() where strength > 0 {
            if let previous = result.last, previous.last == index - 1, previous.strength == strength {
                result[result.count - 1].last = index
            } else {
                result.append(Veil(id: index, last: index, strength: strength))
            }
        }
        return result
    }

    nonisolated static func stays(_ days: [CivilDay], calculator: PlanCalculator) -> [Stay] {
        guard let monday = days.first, let sunday = days.last, sunday >= calculator.firstDay else { return [] }
        var result: [Stay] = []
        var day = max(monday, calculator.firstDay)
        while day <= sunday {
            let role = calculator.caretaker(on: day)
            var start = day
            var end = day
            // Höchstens zwei Wochen über den Rand: Mehr sieht man ohnehin nicht.
            while start > calculator.firstDay, start > monday.adding(days: -14), calculator.caretaker(on: start.adding(days: -1)) == role {
                start = start.adding(days: -1)
            }
            while end < sunday.adding(days: 14), calculator.caretaker(on: end.adding(days: 1)) == role { end = end.adding(days: 1) }
            result.append(Stay(id: monday.days(until: start), role: role, days: start.days(until: end) + 1))
            day = end.adding(days: 1)
        }
        return result
    }

    var body: some View {
        GeometryReader { proxy in
            let column = max(proxy.size.width - 2 * Style.gutter, 0) / 7
            ZStack(alignment: .topLeading) {
                ForEach(stays) { stay in
                    HouseBody(role: stay.role, roof: roof, edge: 5, overhang: 0)
                        .frame(width: max(column * CGFloat(stay.days) - 5, 0), height: proxy.size.height)
                        .offset(x: Style.gutter + column * CGFloat(stay.id) + 2.5)
                }
                ForEach(Self.veils(days.map(paleness))) { veil in cover(veil, column: column, size: proxy.size) }
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
        }
        .accessibilityHidden(true)
    }

    /// Schleier über blassen Tagen, am Montag und Sonntag bis an den Bildschirmrand.
    private func cover(_ veil: Veil, column: CGFloat, size: CGSize) -> some View {
        let left = veil.id == 0 ? 0 : Style.gutter + column * CGFloat(veil.id)
        let right = veil.last == 6 ? size.width : Style.gutter + column * CGFloat(veil.last + 1)
        return Rectangle()
            .fill(Style.background.opacity(veil.strength))
            .frame(width: max(right - left, 0), height: size.height)
            .offset(x: left)
    }
}

/// Nächte je Zuhause, darunter die Zeichen, die im Monat vorkommen.
struct MonthLegend: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let month: CivilDay
    let calculator: PlanCalculator
    let store: DataStore

    var body: some View {
        let share = calculator.coveredShare(in: .month(month.year, month.month))
        let marks = MonthMarks(month: month, store: store)
        VStack(alignment: .leading, spacing: 12) {
            nights(share)
            signs(marks)
        }
        .foregroundStyle(Style.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(share))
    }

    private var isStacked: Bool { typeSize >= .xxLarge }

    private func spoken(_ share: CareShare) -> String {
        guard share.total > 0 else { return T("plan.month.before") }
        return T("bar.me") + " " + TN("count.nights", share.me) + ", " + store.name(.other) + " " + TN("count.nights", share.other)
    }

    /// „Du 16 Nächte  Jana 15 Nächte“
    @ViewBuilder
    private func nights(_ share: CareShare) -> some View {
        if share.total == 0 {
            Text(T("plan.month.before")).font(Style.text(.body)).fixedSize(horizontal: false, vertical: true)
        } else {
            let layout = isStacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(spacing: 26))
            layout {
                count(.me, T("bar.me"), share.me)
                count(.other, store.name(.other), share.other)
            }
        }
    }

    private func count(_ role: ParentRole, _ name: String, _ nights: Int) -> some View {
        HStack(spacing: 8) {
            HouseMark(role)
            (Text(name).fontWeight(.semibold) + Text(" " + TN("count.nights", nights)))
                .font(Style.number(.body))
                // Untereinander wird nichts gestaucht: Beide Namen beginnen an derselben Stelle.
                .lineLimit(isStacked ? nil : 1)
                .minimumScaleFactor(isStacked ? 1 : 0.7)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: isStacked ? .infinity : nil, alignment: .leading)
        }
    }

    /// Nur, was in diesem Monat vorkommt. Passen nicht alle in eine Zeile, steht die Anfrage darunter.
    @ViewBuilder
    private func signs(_ marks: MonthMarks) -> some View {
        let isNow = month.year == store.today.year && month.month == store.today.month
        let hasDays = isNow || !marks.feasts.isEmpty || !marks.events.isEmpty
        if typeSize.isAccessibilitySize {
            if hasDays || !marks.requests.isEmpty {
                VStack(alignment: .leading, spacing: 6) {
                    daySigns(marks, isNow: isNow)
                    askedSign(marks)
                }
            }
        } else if marks.requests.isEmpty {
            if hasDays { HStack(spacing: 18) { daySigns(marks, isNow: isNow) } }
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 14) {
                    daySigns(marks, isNow: isNow)
                    askedSign(marks)
                }
                VStack(alignment: .leading, spacing: 6) {
                    if hasDays { HStack(spacing: 18) { daySigns(marks, isNow: isNow) } }
                    askedSign(marks)
                }
            }
        }
    }

    @ViewBuilder
    private func daySigns(_ marks: MonthMarks, isNow: Bool) -> some View {
        if isNow {
            sign(Fmt.capitalized(T("today.word"))) { RoundedRectangle(cornerRadius: 3).fill(Style.light).frame(width: 13, height: 13) }
        }
        if !marks.events.isEmpty { sign(T("today.stamp.event")) { Circle().fill(Style.ink).frame(width: 12, height: 12) } }
        if !marks.feasts.isEmpty { sign(T("plan.mark.holiday")) { Capsule().fill(Style.ink).frame(width: 14, height: 2.2) } }
    }

    @ViewBuilder
    private func askedSign(_ marks: MonthMarks) -> some View {
        if !marks.requests.isEmpty {
            sign(T("plan.mark.request")) { AskedFrame(scale: 0.75).frame(width: 14, height: 14) }
        }
    }

    private func sign<Mark: View>(_ text: String, @ViewBuilder mark: () -> Mark) -> some View {
        HStack(spacing: 7) {
            mark()
            Text(text).font(Style.text(.footnote)).foregroundStyle(Style.mute).lineLimit(1)
        }
    }
}

extension SwapRequest {
    /// Vorschlag für einen neuen Eintrag: an dem Tag wären die Kinder beim jeweils anderen Elternteil, dafür kommt ein Tag zurück.
    static func proposal(on day: CivilDay, calculator: PlanCalculator?) -> SwapRequest {
        var swap = SwapRequest(day: day, newCaretaker: calculator?.caretaker(on: day).opposite ?? .other)
        swap.returnDay = calculator?.returnSuggestion(for: swap)
        return calculator?.settled(swap) ?? swap
    }
}

/// Tausch- oder Änderungswunsch eintragen, ändern oder löschen; auch über mehrere Tage. Oben stehen die Tage bisher
/// und nach dem Tausch. Sie ändern sich mit jeder Eingabe.
struct SwapSheet: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var swap: SwapRequest
    @State private var end: CivilDay
    /// Den Tag, der zurückkommt, hat man selbst gewählt.
    @State private var returnTouched = false

    init(swap: SwapRequest) {
        _swap = State(initialValue: swap)
        _end = State(initialValue: swap.range.end)
    }

    private var isNew: Bool { !store.data.swaps.contains { $0.id == swap.id } }

    var body: some View {
        NavigationStack {
            Form {
                if !typeSize.isAccessibilitySize { houses }
                Section {
                    DayPicker(title: T("swap.day"), day: $swap.day)
                    DayPicker(title: T("swap.end"), day: $end)
                    ParentPicker(title: T("swap.new"), role: $swap.newCaretaker)
                    returnFields
                    ParentPicker(title: T("swap.requested"), role: $swap.requestedBy)
                    Picker(T("swap.answer"), selection: $swap.response) {
                        ForEach(SwapResponse.allCases, id: \.self) { value in
                            Text(T("swap.\(value.rawValue)")).tag(value)
                        }
                    }
                    TextField(T("swap.note"), text: $swap.note, axis: .vertical)
                } footer: {
                    Text(T("swap.footer"))
                }
                if !isNew {
                    Section {
                        Button(T("common.delete"), role: .destructive) {
                            let id = swap.id
                            store.remove(T("undo.swap")) { data in data.swaps.removeAll { $0.id == id } }
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle(isNew ? T("plan.swap.add") : T("today.stamp.swap"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button(T("common.save"), action: save) }
            }
            // Der letzte Tag wandert mit, wenn der erste dahinter gelegt wird.
            .onChange(of: swap.day) { old, new in
                end = end < new || end == old ? new : end
            }
            .onChange(of: [swap.day.ordinal, end.ordinal, swap.newCaretaker == .me ? 1 : 0]) { _, _ in suggestReturn() }
            .keepsDraft(draftKey)
        }
    }

    /// Der Vorschlag für den Rückgabetag zählt erst, wenn man ihn selbst gewählt hat.
    private var draftKey: [String] {
        var key: [String] = [swap.day.iso, end.iso, "\(swap.newCaretaker)", "\(swap.requestedBy)", swap.response.rawValue, swap.note]
        key += ["\(swap.returnDay != nil)", returnTouched ? swap.returnDay?.iso ?? "" : ""]
        return key
    }

    private var houses: some View {
        Section {
            SwapHouses(swap: current, calculator: store.calculator, names: store.houseNames, isCompact: true)
                .padding(.top, 8)
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
        }
    }

    /// Welcher Tag dafür zurückkommt. Es sind genauso viele Nächte, wie laut Plan wechseln.
    @ViewBuilder
    private var returnFields: some View {
        Toggle(T("swap.return"), isOn: Binding(get: { swap.returnDay != nil }, set: { isOn in
            swap.returnDay = isOn ? suggestion : nil
            returnTouched = false
        }))
        .tint(Style.toggleOn)
        if let day = swap.returnDay {
            DayPicker(title: T("swap.return.day"), day: Binding(get: { day }, set: { new in
                swap.returnDay = new
                returnTouched = true
            }))
        }
        Text(balanceText).font(Style.text(.footnote)).foregroundStyle(Style.mute)
    }

    /// Der Tausch mit den gerade eingestellten Tagen, mit den Nächten, die er laut Plan ändert und zurückbringt.
    private var current: SwapRequest {
        var current = swap
        let range = DayRange(swap.day, end)
        current.day = range.start
        current.endDay = range.count > 1 ? range.end : nil
        // Ein gesicherter Tausch mit denselben Tagen bleibt, wie er vereinbart wurde, auch wenn sich der Plan inzwischen geändert hat.
        if let before = store.data.swaps.first(where: { $0.id == swap.id }), before.range == current.range,
           before.newCaretaker == current.newCaretaker, before.returnDay == current.returnDay { return current }
        return store.calculator?.settled(current) ?? current
    }

    /// „3 Nächte wechseln, 3 kommen zurück: 9. – 11. Januar“
    private var balanceText: String {
        let swap = current
        guard swap.movedNights > 0 else { return T("swap.nights.none") }
        let nights = TN("swap.nights", swap.movedNights)
        return swap.returnRange.map { nights + " " + T("swap.nights.back", Fmt.days($0)) } ?? nights
    }

    private var suggestion: CivilDay {
        store.calculator?.returnSuggestion(for: current) ?? current.range.end.adding(days: 1)
    }

    /// Bei einem neuen Eintrag wandert der Vorschlag mit, bis man selbst einen Tag gewählt hat.
    private func suggestReturn() {
        guard isNew, swap.returnDay != nil, !returnTouched else { return }
        swap.returnDay = suggestion
    }

    private func save() {
        let before = store.data.swaps.first { $0.id == swap.id }
        // Nur Nächte, die wirklich wechseln, kommen zurück; derselbe Tag kann nicht zugleich weggehen und zurückkommen.
        var saved = current
        if saved.response == .pending {
            saved.respondedOn = nil
        } else if before?.response != saved.response || saved.respondedOn == nil {
            saved.respondedOn = store.today
        }
        store.update { data in
            if let index = data.swaps.firstIndex(where: { $0.id == saved.id }) {
                data.swaps[index] = saved
            } else {
                data.swaps.append(saved)
            }
        }
        dismiss()
    }
}

/// Eigene Ferienzeit eintragen.
struct OwnHolidaySheet: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var start: CivilDay
    @State private var end: CivilDay

    init(today: CivilDay) {
        _start = State(initialValue: today)
        _end = State(initialValue: today.adding(days: 6))
    }

    var body: some View {
        NavigationStack {
            Form {
                DayPicker(title: T("plan.own.from"), day: $start)
                DayPicker(title: T("plan.own.to"), day: $end)
            }
            .navigationTitle(T("plan.own.add"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        let range = DayRange(start, end)
                        store.changeHolidays { $0.ownHolidays.append(range) }
                        dismiss()
                    }
                }
            }
        }
    }
}
