import SwiftUI
import PhotoCore

/// Plan: der Monat als Titel, darunter der Kalender aus Häusern, die Nächte je Zuhause und offene Anfragen zum direkten
/// Beantworten. Ferien, Termine, Absprachen, Jahr und Kalenderdatei sind je eine Zeile.
struct PlanScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Erster Tag des gezeigten Monats; nil = der laufende.
    @State private var picked: CivilDay?
    @State private var sheet: PlanSheet?

    private var month: CivilDay { picked ?? store.today.firstOfMonth }

    var body: some View {
        Group {
            if let calculator = store.calculator { calendar(calculator) } else { empty }
        }
        .pageBackground()
        .statusBarCover()
        .sheet(item: $sheet) { PlanSheetContent(sheet: $0, year: month.year) }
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

    /// Die erste offene Anfrage steht über dem Kalender, weitere darunter; bei großer Schrift alle darunter.
    private func calendar(_ calculator: PlanCalculator) -> some View {
        let pending = store.pendingSwaps
        let above = typeSize.isAccessibilitySize ? 0 : 1
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header
                summary(calculator)
                ForEach(pending.prefix(above)) { swap in
                    RequestCard(swap: swap) { sheet = .swap(swap) }.padding(.bottom, 10)
                }
                MonthGrid(month: month, calculator: calculator, store: store) { sheet = .day($0) }
                    .padding(.top, 8)
                MonthLegend(month: month, calculator: calculator, store: store)
                    .padding(.top, 14)
                ForEach(pending.dropFirst(above)) { swap in
                    RequestCard(swap: swap) { sheet = .swap(swap) }
                }
                rows(calculator)
            }
            .padding(.horizontal, Style.gutter)
            .padding(.top, 8)
            .padding(.bottom, 28)
        }
    }

    // MARK: Kopf

    private var header: some View {
        HStack(alignment: .center, spacing: 0) {
            ScreenTitle(Fmt.capitalized(Fmt.monthYear(month)), width: 240)
                .frame(maxWidth: .infinity, alignment: .leading)
            step("chevron.left", label: T("plan.month.prev")) { picked = month.previousMonth }
            step("chevron.right", label: T("plan.month.next")) { picked = month.nextMonth }
        }
    }

    private func step(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 20, weight: .semibold))
                .foregroundStyle(Style.ink)
                .frame(width: Style.tap, height: Style.tap)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    /// „2-2-5-5, Übergabe um 16:30“, rechts „Ändern“.
    private func summary(_ calculator: PlanCalculator) -> some View {
        let plan = calculator.plan
        let stacked = typeSize >= .xxxLarge
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("model.\(plan.model.rawValue)") + ", " + T("plan.handover", Fmt.time(plan.handoverMinutes)))
                if store.today < plan.begins { Text(T("plan.begins", Fmt.day(plan.begins))) }
            }
            .font(Style.number(.subheadline))
            .foregroundStyle(Style.mute)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            TextButton(T("common.edit")) { sheet = .wizard }
                .accessibilityLabel(T("plan.change"))
        }
    }

    // MARK: Zeilen

    private func rows(_ calculator: PlanCalculator) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Rectangle().fill(Style.hairline).frame(height: 1)
            holidayRow
            ArrowRow(text: T("plan.events"), value: nextEvent) { sheet = .events }.rowRule()
            ArrowRow(text: T("plan.swaps"), value: store.data.swaps.isEmpty ? nil : "\(store.data.swaps.count)") { sheet = .swaps }
                .rowRule()
            ArrowRow(text: T("plan.year", "\(month.year)")) { sheet = .year }.rowRule()
            ArrowRow(text: T("plan.ics"), detail: T("plan.ics.note")) { shareCalendar(calculator) }
        }
        .padding(.top, 18)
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
        let changes = calculator.changeovers(in: DayRange(store.today, store.today.adding(days: 365)))
        let text = CalendarExport.ics(changeovers: changes, names: store.publicNames, place: calculator.plan.handoverPlace)
        if let url = CalendarExport.writeFile(text) { sheet = .share(SharedFile(url: url)) }
    }

    /// Nur für automatische Bildschirmfotos (`-shotSheet day|year|event`).
    private func openForScreenshot() {
        switch ScreenshotSupport.takeSheet(["day", "year", "event", "wizard", "holidays", "events", "swaps"]) {
        case "day": sheet = .day(store.today)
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
    case swap(SwapRequest)
    case event(FamilyEvent)
    case share(SharedFile)
    case events, swaps, holidays, year, wizard

    var id: String {
        switch self {
        case .day(let day): return "day-" + day.iso
        case .swap(let swap): return "swap-" + swap.id.uuidString
        case .event(let event): return "event-" + event.id.uuidString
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
        case .swap(let swap): SwapSheet(swap: swap)
        case .event(let event): EventEditor(event: event, isNew: !store.data.events.contains { $0.id == event.id })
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

/// Offene Anfrage: wer was möchte, was es bedeutet, und die Antwort. Antippen des Textes öffnet sie zum Ändern.
struct RequestCard: View {
    @Environment(DataStore.self) private var store
    let swap: SwapRequest
    let onEdit: () -> Void

    /// Mein eigener Wunsch: Die Antwort gibt der andere Elternteil, ich trage sie nur ein.
    private var isMine: Bool { swap.requestedBy == .me }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Button(action: onEdit) {
                HStack(spacing: 12) {
                    // Gestrichelt: noch nicht vereinbart, der Plan ist noch der alte.
                    HouseMark(swap.newCaretaker, isPlanned: true)
                    VStack(alignment: .leading, spacing: 2) {
                        // Derselbe offene Kreis steht im Kalender am gefragten Tag und erklärt sich hier.
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            MonthMark(kind: .request)
                            Text(title).font(Style.text(.body, weight: .semibold)).foregroundStyle(Style.ink)
                        }
                        Text(detail).font(Style.text(.subheadline)).foregroundStyle(Style.mute)
                    }
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    RowArrow()
                }
                .frame(minHeight: Style.tap)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("common.edit"))
            ButtonPair {
                Button(isMine ? T("swap.other.no", store.name(.other)) : T("swap.me.no")) { answer(.declined) }
                    .buttonStyle(.smallSoft)
            } second: {
                Button(isMine ? T("swap.other.yes", store.name(.other)) : T("swap.me.yes")) { answer(.accepted) }
                    .buttonStyle(.smallInk)
            }
        }
        .padding(.top, 14)
        .overlay(alignment: .top) { Rectangle().fill(Style.hairline).frame(height: 1) }
        .padding(.top, 8)
    }

    private var title: String {
        isMine ? T("today.open.swap.mine", Fmt.days(swap.range)) : T("today.open.swap.other", store.name(.other), Fmt.days(swap.range))
    }

    /// „Geburtstag Oma, 1 Nacht von dir zu Jana“
    private var detail: String {
        [swap.note, SwapText.move(swap, other: store.name(.other))].filter { !$0.isEmpty }.joined(separator: ", ")
    }

    private func answer(_ response: SwapResponse) {
        Haptics.success()
        let today = store.today
        store.update { data in
            guard let index = data.swaps.firstIndex(where: { $0.id == swap.id }) else { return }
            data.swaps[index].response = response
            data.swaps[index].respondedOn = today
        }
    }
}

enum SwapText {
    /// „1 Nacht von dir zu Jana“
    static func move(_ swap: SwapRequest, other: String) -> String {
        TN("count.nights", swap.range.count) + " "
            + (swap.newCaretaker == .me ? T("swap.move.toMe", other) : T("swap.move.toOther", other))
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
        var parts = [SwapText.move(swap, other: store.name(.other))]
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
                        ArrowRow(text: event.title, detail: EventText.line(event, store: store),
                                 mark: event.attending.count == 1 ? HouseMark(event.attending[0]) : nil) { edit = event }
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
                }
            }
        }
    }

    @ViewBuilder
    private var splitToggle: some View {
        Toggle(T("plan.split"), isOn: Binding(
            get: { store.data.holidaySplit.enabled },
            set: { value in store.update { $0.holidaySplit.enabled = value } }
        ))
        .tint(Style.toggleOn)
        if store.data.holidaySplit.enabled {
            ParentPicker(title: T("plan.split.even"), role: Binding(
                get: { store.data.holidaySplit.firstHalfInEvenYears },
                set: { value in store.update { $0.holidaySplit.firstHalfInEvenYears = value } }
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
                        store.update { data in data.ownHolidays.removeAll { $0 == range } }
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
    var requests: Set<CivilDay> = []
    var feasts: Set<CivilDay> = []

    init(range: DayRange, state: GermanState?, events: [CivilDay], requests: [DayRange]) {
        self.events = Set(events.filter(range.contains))
        for request in requests {
            if let part = request.intersection(range) { self.requests.formUnion(part.days) }
        }
        if let state {
            for year in range.start.year...range.end.year {
                feasts.formUnion(PublicHolidays.list(year: year, state: state).map(\.day).filter(range.contains))
            }
        }
    }

    @MainActor
    init(month: CivilDay, store: DataStore) {
        self.init(range: DayRange.month(month.year, month.month), store: store)
    }

    @MainActor
    init(range: DayRange, store: DataStore, extra: [CivilDay] = []) {
        self.init(range: range, state: store.data.state, events: store.data.events.map(\.day) + extra,
                  requests: store.pendingSwaps.map(\.range))
    }
}

/// Monatskalender: Dächer in voller Farbe über den Nächten eines Aufenthalts, darunter die Tage zart. Am Wechseltag ragt
/// das vorige Zuhause als schmaler Keil herein, in den linken 12 pt, damit die Zahl frei bleibt.
/// Punkt = Termin, offener Kreis = Anfrage, Strich = Feiertag. Tage vor dem ersten Plan bleiben ohne Haus.
struct MonthGrid: View {
    let month: CivilDay
    let calculator: PlanCalculator
    let store: DataStore
    /// Zusätzliche Termine, die noch nicht gesichert sind (Prüfung eines Briefs).
    var extraEvents: [CivilDay] = []
    /// Nur diese Wochen (Montage) statt des ganzen Monats, auch über den Monatswechsel.
    var weeks: [CivilDay]?
    var isCompact = false
    var onSelect: ((CivilDay) -> Void)?
    @ScaledMetric(relativeTo: .body) private var scaledTile: CGFloat = 46

    init(month: CivilDay, calculator: PlanCalculator, store: DataStore, extraEvents: [CivilDay] = [], weeks: [CivilDay]? = nil,
         isCompact: Bool = false, onSelect: ((CivilDay) -> Void)? = nil) {
        self.month = month
        self.calculator = calculator
        self.store = store
        self.extraEvents = extraEvents
        self.weeks = weeks
        self.isCompact = isCompact
        self.onSelect = onSelect
    }

    /// Wachstum gegenüber der Standardschrift.
    private var scale: CGFloat { scaledTile / 46 }
    private var tile: CGFloat { (isCompact ? 40 : 46) * min(max(scale, 1), 1.5) }
    private var ring: CGFloat { 30 * min(max(scale, 1), 1.4) }

    var body: some View {
        let rows = self.rows
        let shown = rows.flatMap { $0 }.compactMap { $0 }
        let marks = MonthMarks(range: DayRange(shown.first ?? month, shown.last ?? month), store: store, extra: extraEvents)
        VStack(spacing: 4) {
            HStack(spacing: 0) {
                ForEach(0..<7, id: \.self) { index in
                    Text(Fmt.weekdayShort(CivilDay(2024, 1, 1).adding(days: index)))
                        .font(Style.text(.footnote))
                        .foregroundStyle(Style.mute)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .frame(maxWidth: .infinity)
                        .accessibilityHidden(true)
                }
            }
            VStack(spacing: 5) {
                ForEach(rows.indices, id: \.self) { index in
                    week(rows[index], marks: marks)
                }
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    private var rows: [[CivilDay?]] {
        if let weeks {
            return weeks.map { monday in (0..<7).map { offset -> CivilDay? in monday.adding(days: offset) } }
        }
        let first = month.firstOfMonth
        let leading = first.isoWeekday - 1
        let count = CivilDay.daysIn(month: first.month, year: first.year)
        return (0..<((leading + count + 6) / 7)).map { Self.days(first: first, leading: leading, count: count, row: $0) }
    }

    /// Montage der Wochen, in denen diese Tage liegen, der Reihe nach.
    nonisolated static func mondays(of days: [CivilDay]) -> [CivilDay] {
        Set(days.map { $0.adding(days: 1 - $0.isoWeekday) }).sorted()
    }

    /// Die sieben Tage einer Kalenderzeile; nil = gehört nicht zum Monat.
    nonisolated static func days(first: CivilDay, leading: Int, count: Int, row: Int) -> [CivilDay?] {
        (0..<7).map { column in
            let index = row * 7 + column - leading
            return (0..<count).contains(index) ? first.adding(days: index) : nil
        }
    }

    private func week(_ days: [CivilDay?], marks: MonthMarks) -> some View {
        HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { index in
                if let day = days[index] {
                    cell(day, marks: marks)
                } else {
                    Color.clear.frame(maxWidth: .infinity)
                }
            }
        }
        .frame(height: WeekTiles.top + tile)
        .background { WeekTiles(stays: WeekTiles.stays(days, calculator: calculator)) }
    }

    @ViewBuilder
    private func cell(_ day: CivilDay, marks: MonthMarks) -> some View {
        if let onSelect {
            Button { onSelect(day) } label: { face(day, marks: marks) }
                .buttonStyle(.plain)
                .accessibilityLabel(cellLabel(day, marks: marks))
                .accessibilityHint(T("plan.day.hint"))
        } else {
            face(day, marks: marks)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(cellLabel(day, marks: marks))
        }
    }

    private func face(_ day: CivilDay, marks: MonthMarks) -> some View {
        let isToday = day == store.today
        return Text(verbatim: "\(day.day)")
            .font(Style.number(.body, weight: isToday ? .semibold : .regular))
            .foregroundStyle(day >= calculator.firstDay ? Style.ink : Style.mute)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .frame(width: ring, height: ring)
            .background {
                if isToday {
                    Circle().fill(Style.background).overlay(Circle().strokeBorder(Style.ink, lineWidth: 2))
                }
            }
            .padding(.top, isCompact ? 2 : 5)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .overlay(alignment: .bottom) {
                HStack(spacing: 4) {
                    if marks.feasts.contains(day) { MonthMark(kind: .feast) }
                    if marks.requests.contains(day) { MonthMark(kind: .request) }
                    if marks.events.contains(day) { MonthMark(kind: .event) }
                }
                .frame(height: 6)
                .padding(.bottom, isCompact ? 2 : 4)
            }
            .padding(.top, WeekTiles.top)
            .contentShape(Rectangle())
    }

    private func cellLabel(_ day: CivilDay, marks: MonthMarks) -> String {
        var parts = [Fmt.day(day)]
        if day == store.today { parts.append(T("today.word")) }
        if day >= calculator.firstDay { parts.append(store.place(calculator.caretaker(on: day))) }
        if let change = calculator.changeovers(in: DayRange(day, day)).first {
            parts.append(T("plan.handover", Fmt.time(change.minutes)))
        }
        if marks.feasts.contains(day) { parts.append(T("plan.mark.holiday")) }
        if marks.requests.contains(day) { parts.append(T("plan.mark.request")) }
        if marks.events.contains(day) { parts.append(T("today.stamp.event")) }
        return parts.joined(separator: ", ")
    }
}

/// Eines der drei Zeichen im Kalender.
struct MonthMark: View {
    enum Kind { case event, request, feast }
    let kind: Kind

    var body: some View {
        Group {
            switch kind {
            case .event: Circle().fill(Style.ink).frame(width: 5.6, height: 5.6)
            case .request: Circle().strokeBorder(Style.ink, lineWidth: 1.7).frame(width: 7, height: 7)
            case .feast: Capsule().fill(Style.ink).frame(width: 14, height: 2.2)
            }
        }
        .accessibilityHidden(true)
    }
}

/// Häuser einer Kalenderwoche.
struct WeekTiles: View {
    struct Stay: Equatable, Identifiable {
        /// Erste Spalte.
        var id: Int
        var role: ParentRole
        var days: Int
        /// Voriges Zuhause, wenn der Aufenthalt an diesem Tag mit einem Wechsel beginnt.
        var from: ParentRole?
    }

    static let roof: CGFloat = 11
    /// Oberkante der Tage.
    static let top: CGFloat = 14
    /// Breite des Keils am Wechseltag.
    static let cut: CGFloat = 12

    let stays: [Stay]

    nonisolated static func stays(_ days: [CivilDay?], calculator: PlanCalculator) -> [Stay] {
        var result: [Stay] = []
        for (index, day) in days.enumerated() {
            guard let day, day >= calculator.firstDay else { continue }
            let role = calculator.caretaker(on: day)
            if let last = result.last, last.role == role, last.id + last.days == index {
                result[result.count - 1].days += 1
                continue
            }
            let before = day > calculator.firstDay ? calculator.caretaker(on: day.adding(days: -1)) : role
            result.append(Stay(id: index, role: role, days: 1, from: before == role ? nil : before))
        }
        return result
    }

    var body: some View {
        GeometryReader { proxy in
            let column = proxy.size.width / 7
            ZStack(alignment: .topLeading) {
                ForEach(stays) { stay in
                    part(stay, height: proxy.size.height)
                        .frame(width: column * CGFloat(stay.days), height: proxy.size.height)
                        .offset(x: column * CGFloat(stay.id))
                }
            }
        }
        .accessibilityHidden(true)
    }

    private func part(_ stay: Stay, height: CGFloat) -> some View {
        VStack(spacing: WeekTiles.top - WeekTiles.roof) {
            HouseShape(role: stay.role, roof: Self.roof, inset: 2)
                .fill(Style.home(stay.role))
                .overlay(HouseShape(role: stay.role, roof: Self.roof, inset: 2)
                    .stroke(Style.home(stay.role), style: StrokeStyle(lineWidth: 2, lineJoin: .round)))
                .frame(height: Self.roof)
                .clipped()
            Rectangle()
                .fill(Style.homeTint(stay.role))
                .overlay(alignment: .leading) {
                    if let from = stay.from { wedge(from) }
                }
                .clipped()
        }
    }

    private func wedge(_ from: ParentRole) -> some View {
        ZStack {
            CutShape(closed: true).fill(Style.homeTint(from))
            CutShape(closed: false).stroke(Style.background, lineWidth: 2.5)
        }
        .frame(width: Self.cut)
    }
}

/// Schnitt am Wechseltag: beginnt genau an der Dachkante oben links und endet unten 12 pt weiter rechts.
private struct CutShape: Shape {
    let closed: Bool

    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        if closed {
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.closeSubpath()
        }
        return path
    }
}

/// Nächte je Zuhause und die Zeichen, die im Monat vorkommen, in einer Zeile. Passt es nicht, in zweien.
struct MonthLegend: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let month: CivilDay
    let calculator: PlanCalculator
    let store: DataStore

    var body: some View {
        let share = calculator.coveredShare(in: .month(month.year, month.month))
        let marks = MonthMarks(month: month, store: store)
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 8) {
                    nights(share, stacked: true)
                    signs(marks, stacked: true)
                }
            } else {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: 14) {
                        nights(share, stacked: false)
                        signs(marks, stacked: false)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        nights(share, stacked: false)
                        signs(marks, stacked: false)
                    }
                    VStack(alignment: .leading, spacing: 8) {
                        nights(share, stacked: true)
                        signs(marks, stacked: true)
                    }
                }
            }
        }
        .font(Style.number(.footnote))
        .foregroundStyle(Style.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(share))
    }

    private func spoken(_ share: CareShare) -> String {
        guard share.total > 0 else { return T("plan.month.before") }
        return T("bar.me") + " " + TN("count.nights", share.me) + ", " + store.name(.other) + " " + TN("count.nights", share.other)
    }

    /// „Du 16  Jana 15 Nächte“
    @ViewBuilder
    private func nights(_ share: CareShare, stacked: Bool) -> some View {
        if share.total == 0 {
            Text(T("plan.month.before")).fixedSize(horizontal: false, vertical: true)
        } else {
            let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(spacing: 14))
            layout {
                item(T("bar.me") + " " + (stacked ? TN("count.nights", share.me) : "\(share.me)")) { HouseMark(.me) }
                item(store.name(.other) + " " + TN("count.nights", share.other)) { HouseMark(.other) }
            }
        }
    }

    @ViewBuilder
    private func signs(_ marks: MonthMarks, stacked: Bool) -> some View {
        // Der offene Kreis einer Anfrage steht schon neben der Anfrage selbst.
        if !marks.feasts.isEmpty || !marks.events.isEmpty {
            let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6)) : AnyLayout(HStackLayout(spacing: 14))
            layout {
                if !marks.feasts.isEmpty { item(T("plan.mark.holiday")) { MonthMark(kind: .feast) } }
                if !marks.events.isEmpty { item(T("today.stamp.event")) { MonthMark(kind: .event) } }
            }
        }
    }

    private func item<Mark: View>(_ text: String, @ViewBuilder mark: () -> Mark) -> some View {
        HStack(spacing: 6) {
            mark()
            Text(text).lineLimit(1).fixedSize()
        }
    }
}

extension SwapRequest {
    /// Vorschlag für einen neuen Eintrag: an dem Tag wären die Kinder beim jeweils anderen Elternteil.
    static func proposal(on day: CivilDay, calculator: PlanCalculator?) -> SwapRequest {
        SwapRequest(day: day, newCaretaker: calculator?.caretaker(on: day).opposite ?? .other)
    }
}

/// Tausch- oder Änderungswunsch eintragen, ändern oder löschen; auch über mehrere Tage.
struct SwapSheet: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var swap: SwapRequest
    @State private var end: CivilDay

    init(swap: SwapRequest) {
        _swap = State(initialValue: swap)
        _end = State(initialValue: swap.range.end)
    }

    private var isNew: Bool { !store.data.swaps.contains { $0.id == swap.id } }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DayPicker(title: T("swap.day"), day: $swap.day)
                    DayPicker(title: T("swap.end"), day: $end)
                    ParentPicker(title: T("swap.new"), role: $swap.newCaretaker)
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
                            store.update { data in data.swaps.removeAll { $0.id == swap.id } }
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
        }
    }

    private func save() {
        let range = DayRange(swap.day, end)
        let before = store.data.swaps.first { $0.id == swap.id }
        var saved = swap
        saved.day = range.start
        saved.endDay = range.count > 1 ? range.end : nil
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
                        store.update { $0.ownHolidays.append(range) }
                        dismiss()
                    }
                }
            }
        }
    }
}
