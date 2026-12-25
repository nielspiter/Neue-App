import SwiftUI
import PhotoCore

/// Ein Tag aus dem Kalender: bei wem die Kinder sind, Übergabe, Feiertag, Ferien, Termine, Notiz, Tausch.
struct DaySheet: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let day: CivilDay
    @State private var editEvent: FamilyEvent?
    @State private var editSwap: SwapRequest?
    @State private var noteFor: CivilDay?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(facts, id: \.self) { fact in
                        Text(fact).font(Style.text(.body)).foregroundStyle(Style.ink)
                    }
                }
                let events = store.events(on: day)
                Section {
                    ForEach(events) { event in
                        ArrowRow(text: event.title, detail: EventText.line(event, store: store)) { editEvent = event }
                    }
                    Button(T("event.new")) { editEvent = FamilyEvent(title: "", day: day) }
                        .foregroundStyle(Style.ink)
                } header: {
                    Text(T("plan.events"))
                }
                let swaps = store.data.swaps.filter { $0.range.contains(day) }
                Section {
                    ForEach(swaps) { swap in
                        ArrowRow(text: SwapText.move(swap, other: store.name(.other)), detail: swap.note.isEmpty ? nil : swap.note,
                                 value: T("swap.\(swap.response.rawValue)"),
                                 mark: HouseMark(swap.newCaretaker, isPlanned: swap.response != .accepted)) { editSwap = swap }
                    }
                    Button(T("plan.swap.add")) { editSwap = SwapRequest.proposal(on: day, calculator: store.calculator) }
                        .foregroundStyle(Style.ink)
                } header: {
                    Text(T("plan.swaps"))
                }
                if change != nil, day <= store.today {
                    let note = store.data.handoverNotes.last { $0.day == day }
                    Section {
                        ArrowRow(text: note.map(Fmt.outcome) ?? T("day.note.add"),
                                 detail: note.flatMap { $0.text.isEmpty ? nil : $0.text }) { noteFor = day }
                    } header: {
                        Text(T("note.title"))
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .pageBackground()
            .navigationTitle(Fmt.dayShort(day))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
            .sheet(item: $editEvent) { event in
                EventEditor(event: event, isNew: !store.data.events.contains { $0.id == event.id })
            }
            .sheet(item: $editSwap) { SwapSheet(swap: $0) }
            .sheet(item: $noteFor) { HandoverNoteSheet(day: $0) }
        }
    }

    private var change: Changeover? {
        store.calculator?.changeovers(in: DayRange(day, day)).first
    }

    /// „Die Kinder sind bei dir.“ / „Übergabe um 16:30, vorher bei Jana“ / Feiertag / Ferien.
    private var facts: [String] {
        var result: [String] = []
        if let calculator = store.calculator {
            if day < calculator.firstDay {
                result.append(T("plan.month.before"))
            } else {
                result.append(Fmt.capitalized(T("today.hero.many", T("today.kids"), store.place(calculator.caretaker(on: day)))))
            }
        }
        if let change { result.append(Fmt.capitalized(T("today.day.change", Fmt.time(change.minutes), store.place(change.from)))) }
        if let state = store.data.state {
            if let feast = PublicHolidays.holiday(on: day, state: state) { result.append(T("holiday.\(feast.key)")) }
            if core.purchases.hasAccess, let period = store.holidayFile?.period(on: day, state: state), let range = period.range {
                result.append("\(T("vacation.\(period.kind)")): \(Fmt.days(range))")
            }
        }
        return result
    }
}

/// Termin eintragen, ändern oder löschen.
struct EventEditor: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let isNew: Bool
    @State private var event: FamilyEvent
    @State private var hasTime: Bool
    @State private var minutes: Int
    @State private var bring: String
    @State private var who: Who

    /// Wer hingeht oder sich kümmert.
    enum Who: Hashable, CaseIterable { case open, me, other, both }

    init(event: FamilyEvent, isNew: Bool) {
        self.isNew = isNew
        _event = State(initialValue: event)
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
                    Toggle(T("review.field.hastime"), isOn: $hasTime).tint(Style.toggleOn)
                    if hasTime { MinutesPicker(title: T("review.field.time"), minutes: $minutes) }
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
                        Button(T("common.delete"), role: .destructive) {
                            store.update { data in data.events.removeAll { $0.id == event.id } }
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle(isNew ? T("event.new") : T("today.stamp.event"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save"), action: save).disabled(title.isEmpty)
                }
            }
        }
    }

    private func save() {
        var saved = event
        saved.title = title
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
        store.update { data in
            if let index = data.events.firstIndex(where: { $0.id == saved.id }) {
                data.events[index] = saved
            } else {
                data.events.append(saved)
            }
        }
        dismiss()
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

/// Nächte im ganzen Jahr und je Monat, mit Prozent.
struct YearShareSheet: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State var year: Int

    var body: some View {
        NavigationStack {
            List {
                if let calculator = store.calculator {
                    let total = calculator.coveredShare(in: .year(year))
                    Section {
                        Stepper(value: $year, in: 2000...2100) {
                            Text(verbatim: "\(year)").font(Style.number(.title2, weight: .semibold)).foregroundStyle(Style.ink)
                        }
                        if total.total > 0 {
                            ShareHouses(share: total, names: store.houseNames, isFullWidth: false).padding(.vertical, 6)
                            Text(T("share.percent", Fmt.percent(total.percentMe), Fmt.percent(total.percentOther), store.name(.other)))
                                .font(Style.text(.body)).foregroundStyle(Style.ink)
                        }
                    } footer: {
                        Text(T("share.note"))
                    }
                    if total.total > 0 {
                        Section {
                            ForEach(1...12, id: \.self) { month in row(calculator, month: month) }
                        } header: {
                            Text(T("share.header", T("bar.me"), store.name(.other)))
                        }
                    }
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

    @ViewBuilder
    private func row(_ calculator: PlanCalculator, month: Int) -> some View {
        let share = calculator.coveredShare(in: .month(year, month))
        HStack {
            Text(Fmt.monthShort(CivilDay(year, month, 1)))
                .font(Style.text(.body))
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(share.total > 0 ? "\(share.me) / \(share.other)" : "–")
                .font(Style.number(.body))
        }
        .foregroundStyle(Style.ink)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Fmt.monthYear(CivilDay(year, month, 1)) + ": "
                            + T("bar.me") + " " + TN("count.nights", share.me) + ", "
                            + store.name(.other) + " " + TN("count.nights", share.other))
    }
}
