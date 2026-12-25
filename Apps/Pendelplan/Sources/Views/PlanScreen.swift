import SwiftUI
import PhotoCore

/// Plan: Name des Modells in einer Zeile, darunter der Monat als sieben Tage breite Straßen mit antippbaren Tagen und die
/// Tage je Zuhause. Danach Absprachen, Termine, Ferien und Feiertage und die Kalenderdatei.
struct PlanScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    @State private var month: CivilDay = CivilDay.today.firstOfMonth
    @State private var showWizard = false
    @State private var editSwap: SwapRequest?
    @State private var editEvent: FamilyEvent?
    @State private var showDay: CivilDay?
    @State private var showYear = false
    @State private var showHoliday = false
    @State private var showAllSwaps = false
    @State private var shareFile: SharedFile?
    @State private var showPlus = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                if let calculator = store.calculator {
                    VStack(alignment: .leading, spacing: 0) {
                        ScreenTitle(T("tab.plan"))
                        summary(calculator)
                    }
                    .padding(.bottom, -14)
                    MonthGrid(month: $month, calculator: calculator, store: store) { showDay = $0 }
                    monthShare(calculator)
                    swaps
                    events
                    holidays
                    calendarFile(calculator)
                } else {
                    ScreenTitle(T("tab.plan"))
                    SampleStreet(lit: nil, sky: Style.background)
                        .padding(.horizontal, -Style.gutter)
                    VStack(alignment: .leading, spacing: 16) {
                        Text(T("plan.empty")).font(Style.head(.title3)).foregroundStyle(Style.ink)
                        Button(T("plan.create")) { showWizard = true }.buttonStyle(BlockButtonStyle.ink)
                    }
                }
            }
            .padding(.horizontal, Style.gutter)
            .padding(.top, 12)
            .padding(.bottom, 36)
        }
        .timecardBackground()
        .statusBarCover()
        .sheet(isPresented: $showWizard) { PlanWizard(onDone: {}) }
        .sheet(item: $editSwap) { SwapSheet(swap: $0) }
        .sheet(item: $editEvent) { event in
            EventEditor(event: event, isNew: !store.data.events.contains { $0.id == event.id })
        }
        .sheet(item: $showDay) { DaySheet(day: $0) }
        .sheet(isPresented: $showYear) { YearShareSheet(year: month.year) }
        .sheet(isPresented: $showHoliday) { OwnHolidaySheet() }
        .sheet(item: $shareFile) { file in ShareSheet(items: [file.url]) }
        .plusPage(isPresented: $showPlus)
        .onAppear(perform: openForScreenshot)
    }

    /// Nur für automatische Bildschirmfotos (`-shotSheet day|year|event`).
    private func openForScreenshot() {
        switch ScreenshotSupport.takeSheet(["day", "year", "event", "wizard"]) {
        case "day": showDay = store.upcomingEvents.first?.day ?? store.today
        case "year": showYear = true
        case "event": editEvent = store.upcomingEvents.first
        case "wizard": showWizard = true
        default: break
        }
    }

    /// „2-2-5-5 · Übergabe 16:30 · Ändern“
    private func summary(_ calculator: PlanCalculator) -> some View {
        let plan = calculator.plan
        return Button { showWizard = true } label: {
            VStack(alignment: .leading, spacing: 2) {
                (Text(T("model.\(plan.model.rawValue)")) + Text(" · ") + Text(T("plan.handover", Fmt.time(plan.handoverMinutes)))
                    + Text(" · ") + Text(T("common.edit")).foregroundStyle(Style.action).fontWeight(.semibold))
                    .foregroundStyle(Style.mute)
                if store.today < plan.begins {
                    Text(T("plan.begins", Fmt.day(plan.begins))).foregroundStyle(Style.mute)
                }
            }
            .font(Style.text(.subheadline))
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, minHeight: Style.tap, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("plan.change"))
    }

    // MARK: Tage je Zuhause

    @ViewBuilder
    private func monthShare(_ calculator: PlanCalculator) -> some View {
        let share = calculator.coveredShare(in: .month(month.year, month.month))
        VStack(alignment: .leading, spacing: 6) {
            if share.total > 0 {
                ShareScale(share: share, names: store.names)
            } else {
                Text(T("plan.month.before")).font(Style.text(.body)).foregroundStyle(Style.mute)
            }
            ArrowRow(text: T("plan.year", "\(month.year)")) { showYear = true }
                .rowRule()
        }
    }

    // MARK: Termine

    private var events: some View {
        let list = store.upcomingEvents
        return VStack(alignment: .leading, spacing: 0) {
            sectionHead(T("plan.events"), add: T("event.new")) {
                editEvent = FamilyEvent(title: "", day: store.today)
            }
            if list.isEmpty {
                Text(T("plan.events.empty")).font(Style.text(.footnote)).foregroundStyle(Style.mute)
            }
            ForEach(list.prefix(20)) { event in
                ArrowRow(text: event.title, detail: Self.eventDetail(event)) { editEvent = event }
                    .rowRule()
            }
        }
    }

    /// „Do., 14. Jan. · 19:00“
    static func eventDetail(_ event: FamilyEvent) -> String {
        [Fmt.dayShort(event.day), event.startMinutes.map(Fmt.time)].compactMap { $0 }.joined(separator: " · ")
    }

    private func sectionHead(_ title: String, add: String, action: @escaping () -> Void) -> some View {
        HStack {
            SectionTitle(title)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(action: action) {
                Image(systemName: "plus")
                    .font(Style.text(.title3, weight: .medium))
                    .foregroundStyle(Style.action)
                    .frame(minWidth: Style.tap, minHeight: Style.tap, alignment: .trailing)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(add)
        }
    }

    // MARK: Tausch und Ausnahmen

    private var swaps: some View {
        let list = store.data.swaps.sorted { $0.day > $1.day }
        let shown = showAllSwaps ? list : Array(list.prefix(5))
        return VStack(alignment: .leading, spacing: 8) {
            sectionHead(T("plan.swaps"), add: T("plan.swap.add")) {
                editSwap = SwapRequest.proposal(on: store.today.adding(days: 1), calculator: store.calculator)
            }
            if list.isEmpty {
                Text(T("plan.swaps.empty")).font(Style.text(.footnote)).foregroundStyle(Style.mute)
            }
            ForEach(shown) { swap in
                SwapRow(swap: swap) { editSwap = swap }
            }
            if list.count > shown.count {
                Button(T("plan.swaps.all", "\(list.count)")) { showAllSwaps = true }
                    .font(Style.text(.subheadline, weight: .semibold))
                    .foregroundStyle(Style.action)
                    .frame(minHeight: Style.tap)
            }
        }
    }

    // MARK: Ferien und Feiertage

    @ViewBuilder
    private var holidays: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionTitle(T("plan.holidays"))
            if let state = store.data.state {
                let feasts = PublicHolidays.list(year: month.year, state: state).filter { $0.day.month == month.month }
                ForEach(feasts, id: \.self) { feast in
                    Text("\(Fmt.dayShort(feast.day)) · \(T("holiday.\(feast.key)"))")
                        .font(Style.text(.body))
                        .foregroundStyle(Style.ink)
                }
                Text(feasts.isEmpty ? T("plan.holidays.none", Fmt.monthYear(month)) + " " + T("plan.holidays.state", state.officialName)
                     : T("plan.holidays.state", state.officialName))
                    .font(Style.text(.footnote)).foregroundStyle(Style.mute)
            } else {
                Text(T("plan.holidays.nostate")).font(Style.text(.footnote)).foregroundStyle(Style.mute)
            }
            if core.purchases.hasAccess {
                schoolHolidays
            } else {
                // Wer die Aufteilung mit Plus eingeschaltet hat, kann sie auch ohne Plus wieder ausschalten.
                if store.data.holidaySplit.enabled { splitToggle }
                Text(T("plan.holidays.plus", Brand.plusName)).font(Style.text(.footnote)).foregroundStyle(Style.mute)
                Button(T("plus.open")) { showPlus = true }
                    .font(Style.text(.body, weight: .semibold))
                    .foregroundStyle(Style.action)
                    .frame(minHeight: Style.tap)
            }
        }
    }

    @ViewBuilder
    private var splitToggle: some View {
        Toggle(T("plan.split"), isOn: Binding(
            get: { store.data.holidaySplit.enabled },
            set: { value in store.update { $0.holidaySplit.enabled = value } }
        ))
        .font(Style.text(.body))
        .tint(Style.action)
        if store.data.holidaySplit.enabled {
            ParentPicker(title: T("plan.split.even"), role: Binding(
                get: { store.data.holidaySplit.firstHalfInEvenYears },
                set: { value in store.update { $0.holidaySplit.firstHalfInEvenYears = value } }
            ))
            .pickerStyle(.segmented)
            .accessibilityLabel(T("plan.split.even"))
            Text(T("plan.split.even") + ". " + T("plan.split.hint", "\(SchoolHolidayFile.shortestSplit)"))
                .font(Style.text(.footnote)).foregroundStyle(Style.mute)
        }
    }

    @ViewBuilder
    private var schoolHolidays: some View {
        splitToggle
        if let state = store.data.state, let file = store.holidayFile {
            let list = file.periods(for: state).filter { ($0.range?.end ?? store.today) >= store.today }.prefix(6)
            ForEach(Array(list), id: \.self) { period in
                if let range = period.range {
                    Text("\(T("vacation.\(period.kind)")): \(Fmt.days(range))")
                        .font(Style.text(.body)).foregroundStyle(Style.ink)
                }
            }
            if let asOf = CivilDay(iso: file.asOf) {
                Text(T("plan.school.source", Fmt.dayFull(asOf), Fmt.dayFull(file.coversUntil.flatMap { CivilDay(iso: $0) } ?? asOf)))
                    .font(Style.text(.footnote)).foregroundStyle(Style.mute)
            }
        }
        ForEach(store.data.ownHolidays, id: \.self) { range in
            HStack {
                Text(T("plan.own.range", Fmt.dayFull(range.start), Fmt.dayFull(range.end)))
                    .font(Style.text(.body)).foregroundStyle(Style.ink)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button {
                    store.update { data in data.ownHolidays.removeAll { $0 == range } }
                } label: {
                    Image(systemName: "trash")
                        .foregroundStyle(Style.warning)
                        .frame(width: Style.tap, height: Style.tap)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(T("common.delete"))
            }
        }
        Button { showHoliday = true } label: { Label(T("plan.own.add"), systemImage: "plus") }
            .font(Style.text(.body, weight: .semibold))
            .foregroundStyle(Style.action)
            .frame(minHeight: Style.tap)
    }

    private func calendarFile(_ calculator: PlanCalculator) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Button {
                let changes = calculator.changeovers(in: DayRange(store.today, store.today.adding(days: 365)))
                let text = CalendarExport.ics(changeovers: changes, names: store.names, place: calculator.plan.handoverPlace)
                shareFile = CalendarExport.writeFile(text).map(SharedFile.init(url:))
            } label: {
                Label(T("plan.ics"), systemImage: "calendar.badge.plus")
            }
            .buttonStyle(LineButtonStyle())
            Text(T("plan.ics.note")).font(Style.text(.footnote)).foregroundStyle(Style.mute)
        }
    }
}

/// Datei zum Teilen über das Teilen-Menü.
struct SharedFile: Identifiable {
    let url: URL
    var id: String { url.absoluteString }
}

/// Monatsansicht: Jede Woche ist eine Straße, jeder Aufenthalt darin ein Haus. Am heutigen Tag brennt Licht. Zeichen im
/// Tag: Punkt = Feiertag, Pfeile = Tausch, Viereck = Termin. Tage vor dem ersten Plan bleiben ohne Haus.
struct MonthGrid: View {
    @Binding var month: CivilDay
    let calculator: PlanCalculator
    let store: DataStore
    let onSelect: (CivilDay) -> Void
    @ScaledMetric(relativeTo: .body) private var scaledRow: CGFloat = 56

    /// Dachhöhe über den Tagen.
    private static let roof: CGFloat = 12
    private var rowHeight: CGFloat { min(max(scaledRow, 56), 74) }

    private struct Marks {
        var feasts: Set<CivilDay> = []
        var swaps: Set<CivilDay> = []
        var events: Set<CivilDay> = []
        var isEmpty: Bool { feasts.isEmpty && swaps.isEmpty && events.isEmpty }
    }

    var body: some View {
        let first = month.firstOfMonth
        let leading = first.isoWeekday - 1
        let count = CivilDay.daysIn(month: first.month, year: first.year)
        let marks = self.marks(DayRange(first, first.lastOfMonth))
        VStack(alignment: .leading, spacing: 8) {
            header(first)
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
            VStack(spacing: 6) {
                ForEach(0..<((leading + count + 6) / 7), id: \.self) { row in
                    week(Self.days(first: first, leading: leading, count: count, row: row), marks: marks)
                }
            }
            if !marks.isEmpty { legend(marks).padding(.top, 4) }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
    }

    /// Die sieben Tage einer Kalenderzeile; nil = gehört nicht zum Monat.
    static func days(first: CivilDay, leading: Int, count: Int, row: Int) -> [CivilDay?] {
        (0..<7).map { column in
            let index = row * 7 + column - leading
            return (0..<count).contains(index) ? first.adding(days: index) : nil
        }
    }

    private func role(_ day: CivilDay?) -> ParentRole? {
        guard let day, day >= calculator.firstDay else { return nil }
        return calculator.caretaker(on: day)
    }

    private func week(_ days: [CivilDay?], marks: Marks) -> some View {
        HStack(spacing: 0) {
            ForEach(0..<7, id: \.self) { index in
                if let day = days[index] {
                    cell(day, marks: marks)
                } else {
                    Color.clear.frame(maxWidth: .infinity)
                }
            }
        }
        .frame(height: rowHeight)
        .background { WeekHouses(roles: days.map(role), roof: Self.roof) }
    }

    private func header(_ first: CivilDay) -> some View {
        HStack(spacing: 0) {
            SectionTitle(Fmt.monthYear(first))
                .frame(maxWidth: .infinity, alignment: .leading)
            step("chevron.left", label: T("plan.month.prev")) { month = first.previousMonth }
            step("chevron.right", label: T("plan.month.next")) { month = first.nextMonth }
        }
    }

    private func step(_ symbol: String, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(Style.text(.body, weight: .semibold))
                .foregroundStyle(Style.ink)
                .frame(minWidth: Style.tap, minHeight: Style.tap)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private func marks(_ range: DayRange) -> Marks {
        var result = Marks()
        if let state = store.data.state {
            result.feasts = Set(PublicHolidays.list(year: range.start.year, state: state).map(\.day).filter(range.contains))
        }
        for swap in calculator.swaps where swap.isEffective {
            if let part = swap.range.intersection(range) { result.swaps.formUnion(part.days) }
        }
        result.events = Set(store.data.events.map(\.day).filter(range.contains))
        return result
    }

    private func cell(_ day: CivilDay, marks: Marks) -> some View {
        let covered = day >= calculator.firstDay
        let role = calculator.caretaker(on: day)
        let isToday = day == store.today
        return Button { onSelect(day) } label: {
            VStack(spacing: 1) {
                Text(verbatim: "\(day.day)")
                    .font(Style.number(.body, weight: isToday ? .semibold : .regular))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                HStack(spacing: 3) {
                    if marks.feasts.contains(day) { Circle().frame(width: 4, height: 4) }
                    if marks.swaps.contains(day) {
                        Image(systemName: "arrow.left.arrow.right").font(.system(size: 8, weight: .bold))
                    }
                    if marks.events.contains(day) { Rectangle().frame(width: 4, height: 4) }
                }
                .frame(height: 7)
            }
            .foregroundStyle(isToday ? Style.onLight : covered ? Style.ink : Style.mute)
            .padding(.top, 3)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background {
                if isToday {
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(Style.light)
                        .frame(maxWidth: 40)
                }
            }
            .padding(.top, Self.roof + 4)
            .padding(.bottom, 4)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(cellLabel(day, covered: covered, role: role, marks: marks))
        .accessibilityHint(T("plan.day.hint"))
    }

    private func cellLabel(_ day: CivilDay, covered: Bool, role: ParentRole, marks: Marks) -> String {
        var parts = [Fmt.day(day)]
        if covered { parts.append(role == .me ? T("at.you") : T("at.other", store.name(.other))) }
        if marks.feasts.contains(day) { parts.append(T("plan.mark.holiday")) }
        if marks.swaps.contains(day) { parts.append(T("today.stamp.swap")) }
        if marks.events.contains(day) { parts.append(T("today.stamp.event")) }
        return parts.joined(separator: ", ")
    }

    /// Erklärt nur die Zeichen, die in diesem Monat vorkommen.
    private func legend(_ marks: Marks) -> some View {
        HStack(spacing: 14) {
            if !marks.feasts.isEmpty {
                HStack(spacing: 5) { Circle().frame(width: 5, height: 5); Text(T("plan.mark.holiday")) }
            }
            if !marks.swaps.isEmpty {
                HStack(spacing: 5) {
                    Image(systemName: "arrow.left.arrow.right").font(.system(size: 8, weight: .bold))
                    Text(T("today.stamp.swap"))
                }
            }
            if !marks.events.isEmpty {
                HStack(spacing: 5) { Rectangle().frame(width: 5, height: 5); Text(T("today.stamp.event")) }
            }
        }
        .font(Style.text(.footnote))
        .foregroundStyle(Style.mute)
        .accessibilityHidden(true)
    }
}

/// Eine Kalenderwoche als Straße: getönte Wände, damit die Zahlen lesbar bleiben, und Dächer in voller Farbe.
private struct WeekHouses: View {
    /// Zuhause je Wochentag; nil = kein Haus.
    let roles: [ParentRole?]
    let roof: CGFloat

    private struct Part: Identifiable {
        let id: Int
        let role: ParentRole
        var days: Int
    }

    private var parts: [Part] {
        var result: [Part] = []
        for (index, role) in roles.enumerated() {
            guard let role else { continue }
            if let last = result.last, last.role == role, last.id + last.days == index {
                result[result.count - 1].days += 1
            } else {
                result.append(Part(id: index, role: role, days: 1))
            }
        }
        return result
    }

    var body: some View {
        GeometryReader { proxy in
            let column = proxy.size.width / 7
            ZStack(alignment: .topLeading) {
                ForEach(parts) { part in
                    VStack(spacing: 0) {
                        HouseBody(role: part.role, roof: roof - 2).frame(height: roof)
                        Rectangle().fill(Style.homeTint(part.role))
                    }
                    .padding(.horizontal, 2)
                    .frame(width: column * CGFloat(part.days), height: proxy.size.height)
                    .offset(x: column * CGFloat(part.id))
                }
            }
        }
        .accessibilityHidden(true)
    }
}

extension SwapRequest {
    /// Vorschlag für einen neuen Eintrag: an dem Tag wären die Kinder beim jeweils anderen Elternteil.
    static func proposal(on day: CivilDay, calculator: PlanCalculator?) -> SwapRequest {
        SwapRequest(day: day, newCaretaker: calculator?.caretaker(on: day).opposite ?? .other)
    }
}

/// Zeile eines Tausch- oder Änderungswunsches. Antippen öffnet ihn zum Ändern oder Löschen.
struct SwapRow: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    let swap: SwapRequest
    let onEdit: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Button(action: onEdit) {
                VStack(alignment: .leading, spacing: 6) {
                    layout {
                        Text(Fmt.days(swap.range))
                            .font(Style.text(.body, weight: .semibold))
                            .foregroundStyle(Style.ink)
                            .frame(maxWidth: .infinity, alignment: .leading)
                        Text(stateText)
                            .font(Style.text(.subheadline, weight: .semibold))
                            .foregroundStyle(color)
                    }
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        HouseMark(swap.newCaretaker.opposite)
                        Image(systemName: "arrow.right")
                            .font(Style.text(.footnote, weight: .semibold))
                            .foregroundStyle(Style.mute)
                            .accessibilityHidden(true)
                        // Gestrichelt, solange nicht zugestimmt ist: Der Plan ist noch der alte.
                        HouseMark(swap.newCaretaker, isPlanned: swap.response != .accepted)
                        Text(move)
                            .font(Style.text(.body))
                            .foregroundStyle(Style.ink)
                    }
                    if !detail.isEmpty {
                        Text(detail)
                            .font(Style.text(.footnote))
                            .foregroundStyle(Style.mute)
                    }
                }
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: Style.tap, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("common.edit"))
            if swap.response == .pending {
                ButtonPair {
                    Button(isMine ? T("swap.other.yes", store.name(.other)) : T("swap.me.yes")) { answer(.accepted) }
                        .buttonStyle(LineButtonStyle())
                } second: {
                    Button(isMine ? T("swap.other.no", store.name(.other)) : T("swap.me.no")) { answer(.declined) }
                        .buttonStyle(LineButtonStyle())
                }
            }
        }
        .padding(.vertical, 8)
        .rowRule()
    }

    private var layout: AnyLayout {
        typeSize >= .xxxLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
            : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 8))
    }

    /// Mein eigener Wunsch: Die Antwort gibt der andere Elternteil, ich trage sie nur ein.
    private var isMine: Bool { swap.requestedBy == .me }

    /// Wer ist dran? „wartet auf dich“ / „wartet auf Jana“, danach der Stand.
    private var stateText: String {
        guard swap.response == .pending else { return T("swap.\(swap.response.rawValue)") }
        return isMine ? T("swap.wait.other", store.name(.other)) : T("swap.wait.me")
    }

    /// „von dir zu Jana“
    private var move: String {
        swap.newCaretaker == .me ? T("swap.move.toMe", store.name(.other)) : T("swap.move.toOther", store.name(.other))
    }

    private var detail: String {
        var parts: [String] = []
        if !swap.note.isEmpty { parts.append(swap.note) }
        if swap.response != .pending { parts.append(T("swap.by", store.name(swap.requestedBy))) }
        if let day = swap.respondedOn { parts.append(T("report.answered", Fmt.day(day))) }
        return parts.joined(separator: " · ")
    }

    private var color: Color {
        switch swap.response {
        case .pending: return isMine ? Style.mute : Style.warning
        case .accepted: return Style.action
        case .declined: return Style.mute
        }
    }

    private func answer(_ response: SwapResponse) {
        let today = store.today
        store.update { data in
            guard let index = data.swaps.firstIndex(where: { $0.id == swap.id }) else { return }
            data.swaps[index].response = response
            data.swaps[index].respondedOn = today
        }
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
    @State private var start: CivilDay = .today
    @State private var end: CivilDay = CivilDay.today.adding(days: 6)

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
