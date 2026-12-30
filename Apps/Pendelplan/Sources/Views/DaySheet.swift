import SwiftUI
import PhotoCore

/// Ein Tag aus dem Kalender: das Haus des Tages mit Übergabe, Feiertag und Ferien, eine offene Anfrage mit Antwort (sonst zwei
/// Knöpfe zum Eintragen), dann Termine, Absprachen und die Notiz zur Übergabe. Das Blatt ist so hoch wie sein Inhalt.
struct DaySheet: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    let day: CivilDay
    @State private var editEvent: FamilyEvent?
    @State private var editSwap: SwapRequest?
    @State private var answer: SwapRequest?
    @State private var noteFor: CivilDay?
    /// Höhe des Inhalts; der Startwert passt für einen Tag ohne Einträge.
    @State private var contentHeight: CGFloat = 312

    private var requests: [SwapRequest] { store.pendingSwaps.filter { $0.caretaker(on: day) != nil } }

    var body: some View {
        VStack(spacing: 0) {
            FlowBar(trailing: T("common.done"), onTrailing: { dismiss() }).padding(.top, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ScreenTitle(Fmt.capitalized(Fmt.dayShort(day)))
                    if let calculator = store.calculator {
                        if day < calculator.firstDay {
                            line(T("plan.month.before"))
                        } else {
                            StayHouse(calculator: calculator, day: day).padding(.top, 10)
                        }
                    }
                    ForEach(facts, id: \.self) { line($0) }
                    if requests.isEmpty {
                        ButtonPair {
                            Button(T("event.new"), action: addEvent).buttonStyle(.soft)
                        } second: {
                            Button(T("plan.swap.add")) { editSwap = SwapRequest.proposal(on: day, calculator: store.calculator) }
                                .buttonStyle(.soft)
                        }
                        .padding(.top, 18)
                    } else {
                        // Erst die Antwort: Sie ist hier die eine Haupthandlung.
                        ForEach(requests) { swap in
                            RequestCard(swap: swap) { answer = swap }.padding(.top, 12)
                        }
                        AddRow(text: T("event.new"), action: addEvent).padding(.top, 10)
                    }
                    events
                    swaps
                    note
                }
                .padding(.horizontal, Style.gutter)
                .padding(.bottom, 28)
                .background {
                    GeometryReader { proxy in
                        Color.clear.preference(key: DayContentHeight.self, value: proxy.size.height)
                    }
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .onPreferenceChange(DayContentHeight.self) { contentHeight = $0 }
        }
        .pageBackground()
        .undoBar()
        .presentationDetents(typeSize.isAccessibilitySize ? [.large] : [.height(contentHeight.rounded(.up) + Style.tap + 8), .large])
        .sheet(item: $editEvent) { event in
            EventEditor(event: event, isNew: !store.data.events.contains { $0.id == event.id })
        }
        .sheet(item: $editSwap) { SwapSheet(swap: $0) }
        .sheet(item: $answer) { RequestPage(id: $0.id) }
        .sheet(item: $noteFor) { HandoverNoteSheet(day: $0) }
    }

    private func addEvent() { editEvent = FamilyEvent(title: "", day: day) }

    private func line(_ text: String) -> some View {
        Text(text)
            .font(Style.text(.body))
            .foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 10)
    }

    @ViewBuilder
    private var events: some View {
        let list = store.events(on: day)
        if !list.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                SectionTitle(T("plan.events")).padding(.bottom, 4)
                ForEach(list) { event in
                    ArrowRow(text: event.title, detail: EventText.line(event, store: store)) { editEvent = event }
                        .rowRule()
                }
            }
            .padding(.top, 22)
        }
    }

    @ViewBuilder
    private var swaps: some View {
        let shown = Set(requests.map(\.id))
        let list = store.data.swaps.filter { $0.caretaker(on: day) != nil && !shown.contains($0.id) }
        if !list.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                SectionTitle(T("plan.swaps")).padding(.bottom, 4)
                ForEach(list) { swap in
                    ArrowRow(text: SwapText.move(swap, other: store.name(.other)), detail: SwapText.back(swap, other: store.name(.other)),
                             value: T("swap.\(swap.response.rawValue)"),
                             mark: HouseMark(swap.newCaretaker, isPlanned: swap.response != .accepted)) { editSwap = swap }
                        .rowRule()
                }
            }
            .padding(.top, 22)
        }
    }

    /// Nur an Übergabetagen, die schon da sind.
    @ViewBuilder
    private var note: some View {
        if day <= store.today, store.calculator?.changeovers(in: DayRange(day, day)).isEmpty == false {
            let saved = store.data.handoverNotes.last { $0.day == day }
            VStack(alignment: .leading, spacing: 0) {
                SectionTitle(T("note.title")).padding(.bottom, 4)
                ArrowRow(text: saved.map(Fmt.outcome) ?? T("day.note.add"),
                         detail: saved.flatMap { $0.text.isEmpty ? nil : $0.text }) { noteFor = day }
            }
            .padding(.top, 22)
        }
    }

    /// Ort der Übergabe, Feiertag und Ferien. Wo die Kinder sind und wann gewechselt wird, sagt schon das Haus.
    private var facts: [String] {
        var result: [String] = []
        if let calculator = store.calculator, !calculator.changeovers(in: DayRange(day, day)).isEmpty {
            let place = calculator.plan(on: day).handoverPlace
            if !place.isEmpty { result.append(T("today.place", place)) }
        }
        guard let state = store.data.state else { return result }
        if let feast = PublicHolidays.holiday(on: day, state: state) { result.append(T("holiday.\(feast.key)")) }
        if core.purchases.hasAccess, let period = store.holidayFile?.period(on: day, state: state), let range = period.range {
            result.append("\(T("vacation.\(period.kind)")): \(Fmt.days(range))")
        }
        return result
    }
}

/// Höhe des Inhalts im Tagesblatt.
private struct DayContentHeight: PreferenceKey {
    static var defaultValue: CGFloat = 312
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}

/// Termin eintragen, ändern oder löschen.
struct EventEditor: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let isNew: Bool
    @State private var event: FamilyEvent
    /// Letzter Tag; gleich dem ersten = eintägig.
    @State private var end: CivilDay
    @State private var hasTime: Bool
    @State private var minutes: Int
    @State private var bring: String
    @State private var who: Who
    /// Wochen bis zum nächsten Termin der Reihe; 0 = einmalig.
    @State private var weeks: Int
    /// Tag, an dem der Termin geöffnet wurde: Ab hier gelten Änderungen an einer Reihe.
    private let opened: CivilDay
    /// Geänderter Termin einer Reihe, für den noch gefragt wird: nur dieser Tag oder auch die folgenden.
    @State private var pending: FamilyEvent?

    /// Wer hingeht oder sich kümmert.
    enum Who: Hashable, CaseIterable { case open, me, other, both }

    init(event: FamilyEvent, isNew: Bool) {
        self.isNew = isNew
        opened = event.day
        _weeks = State(initialValue: event.isSeries ? event.repeatWeeks ?? 0 : 0)
        _event = State(initialValue: event)
        _end = State(initialValue: event.range.end)
        _hasTime = State(initialValue: event.startMinutes != nil)
        _minutes = State(initialValue: event.startMinutes ?? 9 * 60)
        _bring = State(initialValue: event.bring.joined(separator: ", "))
        let who: Who
        if event.together == true {
            who = .both
        } else {
            switch event.responsible {
            case .me: who = .me
            case .other: who = .other
            case nil: who = .open
            }
        }
        _who = State(initialValue: who)
    }

    /// Ein Termin über eine Woche oder länger lässt sich nicht wöchentlich wiederholen.
    private var canRepeat: Bool { event.day.days(until: end) < 7 }

    private var title: String { event.title.trimmingCharacters(in: .whitespacesAndNewlines) }

    private func label(_ who: Who) -> String {
        switch who {
        case .open: return T("review.responsible.open")
        case .me: return store.name(.me)
        case .other: return store.name(.other)
        case .both: return T("review.attendance.both")
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField(T("review.field.title"), text: $event.title, axis: .vertical)
                    DayPicker(title: T("review.field.day"), day: $event.day)
                    DayPicker(title: T("swap.end"), day: Binding(get: { end }, set: { end = max($0, event.day) }))
                    kidsRow
                    Toggle(T("review.field.hastime"), isOn: $hasTime).tint(Style.toggleOn)
                    if hasTime { MinutesPicker(title: T("review.field.time"), minutes: $minutes) }
                    if canRepeat {
                        Picker(T("event.repeat"), selection: $weeks) {
                            Text(T("event.repeat.none")).tag(0)
                            Text(T("event.repeat.weekly")).tag(1)
                            Text(T("event.repeat.biweekly")).tag(2)
                        }
                    }
                    ReminderToggle()
                } footer: {
                    if !isNew, event.isSeries { Text(T("event.repeat.hint")) }
                }
                Section {
                    Picker(T("review.responsible"), selection: $who) {
                        ForEach(Who.allCases, id: \.self) { Text(label($0)).tag($0) }
                    }
                    ChildToggles(selection: $event.childIDs)
                    TextField(T("event.bring"), text: $bring, axis: .vertical)
                    TextField(T("event.note"), text: $event.note, axis: .vertical)
                } footer: {
                    Text(T("event.bring.hint"))
                }
                if !isNew {
                    Section {
                        Button(event.isSeries ? T("event.delete.one") : T("common.delete"), role: .destructive) {
                            remove { $0.removeEvent($1) }
                        }
                        if event.isSeries {
                            Button(T("event.delete.following"), role: .destructive) { remove { $0.endSeries(at: $1) } }
                        }
                    }
                }
            }
            // Der letzte Tag wandert mit, wenn der erste dahinter gelegt wird.
            .onChange(of: event.day) { old, new in
                end = end < new || end == old ? new : end
            }
            .navigationTitle(isNew ? T("event.new") : T("today.stamp.event"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save"), action: save).disabled(title.isEmpty)
                }
            }
            .keepsDraft(draftKey)
            .confirmationDialog(T("event.save.title"), isPresented: Binding(get: { pending != nil }, set: { if !$0 { pending = nil } }),
                                titleVisibility: .visible, presenting: pending) { saved in
                Button(T("event.save.one")) {
                    store.update { $0.saveSingleEvent(saved, opened: opened) }
                    dismiss()
                }
                Button(T("event.save.following")) {
                    store.update { $0.saveEvent(saved, opened: opened) }
                    dismiss()
                }
                Button(T("common.cancel"), role: .cancel) {}
            }
        }
    }

    private var draftKey: [String] {
        var key: [String] = [event.title, event.day.iso, end.iso, "\(hasTime)", "\(minutes)", bring, "\(who)", "\(weeks)", event.note]
        key += (event.childIDs ?? []).map(\.uuidString)
        return key
    }

    /// „Kinder bei Jana“ am gewählten Tag: Danach entscheidet sich oft, wer sich kümmert.
    @ViewBuilder
    private var kidsRow: some View {
        if let calculator = store.calculator, event.day >= calculator.firstDay {
            let role = calculator.caretaker(on: event.day)
            HStack(spacing: 10) {
                HouseMark(role)
                Text(Fmt.capitalized(T("review.kids.at", store.place(role))))
            }
            .accessibilityElement(children: .combine)
        }
    }

    /// Gelöscht wird der Tag, der geöffnet wurde, auch wenn im Formular schon ein anderer steht.
    private func remove(_ change: (inout AppData, FamilyEvent) -> Void) {
        let target = event.moved(to: opened)
        store.remove(T("undo.event")) { change(&$0, target) }
        dismiss()
    }

    private func save() {
        var saved = event
        saved.title = title
        saved.endDay = end > saved.day ? end : nil
        saved.startMinutes = hasTime ? minutes : nil
        // Das Ende gilt nur, solange es hinter dem Beginn liegt.
        if !hasTime || (saved.endMinutes ?? 0) <= minutes { saved.endMinutes = nil }
        saved.bring = bring.split(whereSeparator: { $0 == "," || $0.isNewline })
            .map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        saved.together = who == .both ? true : nil
        switch who {
        case .me: saved.responsible = .me
        case .other: saved.responsible = .other
        case .open, .both: saved.responsible = nil
        }
        saved.repeatWeeks = canRepeat && weeks > 0 ? weeks : nil
        // Eine geänderte Reihe: erst fragen. Wer die Wiederholung selbst ändert, meint die ganze Reihe ab hier.
        if !isNew, event.isSeries, saved.repeatWeeks == event.repeatWeeks,
           let series = store.data.events.first(where: { $0.id == saved.id }), series.moved(to: opened) != saved {
            pending = saved
            return
        }
        store.update { $0.saveEvent(saved, opened: opened) }
        dismiss()
    }
}

/// Schalter „Erinnerung am Vorabend“: einer für alle Übergaben und Termine. Fragt erst beim Einschalten nach der Erlaubnis.
struct ReminderToggle: View {
    @Environment(DataStore.self) private var store
    @State private var denied = false

    var body: some View {
        Toggle(isOn: Binding(get: { store.data.handoverReminder == true }, set: { value in
            Task { denied = await !HandoverReminders.turn(value, store: store) }
        })) {
            VStack(alignment: .leading, spacing: 2) {
                Text(T("me.reminder")).font(Style.text(.body)).foregroundStyle(Style.ink)
                Text(T("me.reminder.note")).font(Style.text(.subheadline)).foregroundStyle(Style.mute)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .tint(Style.toggleOn)
        .alert(T("me.reminder.denied"), isPresented: $denied) {
            Button(T("common.ok"), role: .cancel) {}
        }
    }
}

/// Um welche Kinder es geht. Keins gewählt = alle. Nur bei mehreren Kindern.
struct ChildToggles: View {
    @Environment(DataStore.self) private var store
    @Binding var selection: [UUID]?

    var body: some View {
        let kids = store.data.children.filter { !$0.name.isEmpty }
        if kids.count > 1 {
            ForEach(kids) { child in
                Toggle(child.name, isOn: Binding(
                    get: { (selection ?? []).contains(child.id) },
                    set: { isOn in
                        var ids = (selection ?? []).filter { $0 != child.id }
                        if isOn { ids.append(child.id) }
                        selection = ids.isEmpty ? nil : ids
                    }
                ))
                .tint(Style.toggleOn)
            }
        }
    }
}

/// Nächte im ganzen Jahr und je Monat, mit Prozent. Jeder Monat ist ein Paar Häuser, so breit wie seine Nächte.
struct YearShareSheet: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var monthWidth: CGFloat = 52
    @ScaledMetric(relativeTo: .body) private var countWidth: CGFloat = 68
    @State var year: Int

    var body: some View {
        NavigationStack {
            List {
                if let calculator = store.calculator {
                    let total: CareShare = calculator.coveredShare(in: .year(year))
                    yearSection(total)
                    if total.total > 0 { monthSection(calculator) }
                }
            }
            .scrollContentBackground(.hidden)
            .pageBackground()
            .navigationTitle(T("share.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
        }
    }

    private func yearSection(_ total: CareShare) -> some View {
        Section {
            Stepper(value: $year, in: 2000...2100) {
                Text(verbatim: "\(year)").font(Style.number(.title2, weight: .semibold)).foregroundStyle(Style.ink)
            }
            if total.total > 0 {
                ShareHouses(share: total, names: store.houseNames, isFullWidth: false).padding(.vertical, 6)
                Text(percentLine(total)).font(Style.text(.body)).foregroundStyle(Style.ink)
            }
        } footer: {
            Text(T("share.note"))
        }
    }

    private func percentLine(_ total: CareShare) -> String {
        let mine: String = Fmt.percent(total.percentMe)
        let theirs: String = Fmt.percent(total.percentOther)
        return T("share.percent", mine, theirs, store.name(.other))
    }

    private func monthSection(_ calculator: PlanCalculator) -> some View {
        let title: String = T("share.header", T("bar.me"), store.name(.other))
        return Section {
            ForEach(1...12, id: \.self) { month in row(calculator, month: month) }
        } header: {
            Text(title)
        }
    }

    /// Tage vor dem ersten Plan bleiben leer; ein Zuhause ohne Nächte hat kein Haus.
    nonisolated static func runs(_ share: CareShare, days: Int) -> [RangeBand.Run] {
        [RangeBand.Run(role: nil, count: days - share.total), RangeBand.Run(role: .me, count: share.me),
         RangeBand.Run(role: .other, count: share.other)].filter { $0.count > 0 }
    }

    @ViewBuilder
    private func row(_ calculator: PlanCalculator, month: Int) -> some View {
        let share = calculator.coveredShare(in: .month(year, month))
        let large = typeSize.isAccessibilitySize
        HStack(spacing: 12) {
            Text(Fmt.monthShort(CivilDay(year, month, 1)))
                .font(Style.text(.body))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(width: large ? nil : monthWidth, alignment: .leading)
            if share.total > 0, !large {
                FittedStreet(runs: Self.runs(share, days: CivilDay(year, month, 1).lastOfMonth.day), look: .row)
            } else {
                Spacer(minLength: 0)
            }
            Text(share.total > 0 ? "\(share.me) / \(share.other)" : "–")
                .font(Style.number(.body))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .frame(width: large ? nil : countWidth, alignment: .trailing)
        }
        .foregroundStyle(Style.ink)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(rowLabel(share, month: month))
    }

    /// In Einzelschritten, sonst gibt der Übersetzer auf langsamen Rechnern auf.
    private func rowLabel(_ share: CareShare, month: Int) -> String {
        let title: String = Fmt.monthYear(CivilDay(year, month, 1))
        let mine: String = T("bar.me") + " " + TN("count.nights", share.me)
        let others: String = store.name(.other) + " " + TN("count.nights", share.other)
        return "\(title): \(mine), \(others)"
    }
}
