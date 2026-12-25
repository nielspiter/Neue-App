import SwiftUI
import PhotoCore

/// Titel und Untersatz auf „Heute“. Am Wechseltag vor der Uhrzeit nennt der Titel, wohin es geht; dazu passt
/// das Licht, das bis dahin im vorigen Zuhause brennt.
struct TodaySentence: Equatable {
    var title: String
    /// Farbig hervorgehobener Teil des Titels.
    var highlight: String
    var role: ParentRole
    var detail: String

    @MainActor
    init(store: DataStore, calculator: PlanCalculator) {
        self.init(calculator: calculator, today: store.today, nowMinutes: store.nowMinutes, kids: store.childNames,
                  other: store.name(.other))
    }

    init(calculator: PlanCalculator, today: CivilDay, nowMinutes: Int, kids: [String], other: String) {
        func place(_ role: ParentRole) -> String { role == .me ? T("at.you") : T("at.other", other) }
        func toward(_ role: ParentRole) -> String { role == .me ? T("to.you") : T("to.other", other) }
        let who = kids.isEmpty ? T("today.kids") : Fmt.list(kids)
        let form = kids.count == 1 ? "one" : "many"

        guard today >= calculator.firstDay else {
            role = calculator.caretaker(on: calculator.firstDay)
            highlight = ""
            title = Fmt.sentence(T("today.starts", Fmt.dayShort(calculator.firstDay)))
            detail = T("today.starts.first", place(role))
            return
        }
        let next = calculator.nextChangeover(after: today, nowMinutes: nowMinutes)
        if let next, next.day == today {
            role = next.to
            highlight = toward(next.to)
            title = Fmt.capitalized(T("today.handover.today", Fmt.time(next.minutes), highlight))
            detail = Fmt.capitalized(T("today.until.\(form)", who, place(next.from)))
            return
        }
        role = calculator.caretaker(on: today)
        highlight = place(role)
        title = Fmt.capitalized(T("today.hero.\(form)", who, highlight))
        if let next {
            if today.days(until: next.day) == 1 {
                detail = T("today.next.tomorrow", role == .me ? T("today.here") : highlight, Fmt.time(next.minutes), toward(next.to))
            } else {
                detail = T("today.next.day", Fmt.dayShort(next.day), Fmt.time(next.minutes), toward(next.to))
            }
        } else {
            detail = T("today.next.none")
        }
    }
}

/// Heute: ein Satz, darunter die Straße der Woche mit dem Licht für heute Nacht. Dann, was zur nächsten Übergabe mitgeht,
/// der Foto-Knopf und was offen ist. Kein fester Fuß: Bei normaler Schrift gibt die Straße so viel Höhe ab, dass alles bis
/// dahin ganz auf den Bildschirm passt und nichts angeschnitten hinter der Menüleiste steht.
/// Die Verteilung der Nächte steht unter „Plan“, nicht hier (keine tägliche Gerechtigkeitsfrage).
struct TodayView: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    let onScan: () -> Void
    let onOpenTab: (String) -> Void
    @State private var showDay: CivilDay?
    @State private var editEvent: FamilyEvent?
    @State private var editPack = false
    @State private var showWizard = false
    @State private var showOpen = false
    /// Sichtbare Höhe und Höhe des Inhalts ohne die Straße.
    @State private var room: CGFloat = 0
    @State private var rest: CGFloat = 0

    private var today: CivilDay { store.today }

    var body: some View {
        Group {
            if let calculator = store.calculator { withPlan(calculator) } else { noPlan }
        }
        .pageBackground()
        .statusBarCover()
        .sheet(item: $showDay) { DaySheet(day: $0) }
        .sheet(item: $editEvent) { EventEditor(event: $0, isNew: false) }
        .sheet(isPresented: $editPack) { PackListSheet() }
        .sheet(isPresented: $showWizard) { PlanWizard(onDone: {}) }
        .sheet(isPresented: $showOpen) {
            OpenItemsSheet { target in
                showOpen = false
                onOpenTab(target)
            }
        }
    }

    // MARK: Mit Plan

    private func withPlan(_ calculator: PlanCalculator) -> some View {
        let large = typeSize.isAccessibilitySize
        let streetHeight = StreetLook.weekHeight(room: room, rest: rest)
        return ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                VStack(alignment: .leading, spacing: 0) {
                    hero(calculator)
                        .padding(.horizontal, Style.gutter)
                        .padding(.top, 12)
                        .padding(.bottom, large ? 20 : 24)
                    WeekStreet(calculator: calculator, today: today, nowMinutes: store.nowMinutes, names: store.houseNames,
                               height: streetHeight) { showDay = $0 }
                    VStack(alignment: .leading, spacing: 0) {
                        // Bei großer Schrift steht der Knopf direkt unter den Tagen, damit er auf dem ersten Bild zu sehen ist.
                        if large { photoButton.padding(.top, 16) }
                        packing(calculator)
                        if !large { photoButton.padding(.top, 14) }
                        openItems
                    }
                    .padding(.horizontal, Style.gutter)
                    .padding(.bottom, 20)
                }
                .background {
                    GeometryReader { proxy in
                        Color.clear.preference(key: TodayRest.self, value: proxy.size.height - (large ? 0 : streetHeight))
                    }
                }
                events.padding(.horizontal, Style.gutter)
            }
        }
        .background {
            GeometryReader { proxy in Color.clear.preference(key: TodayRoom.self, value: proxy.size.height) }
        }
        .onPreferenceChange(TodayRest.self) { rest = $0 }
        .onPreferenceChange(TodayRoom.self) { room = $0 }
    }

    /// Die Haupthandlung: schwarz und breit wie „Beleg fotografieren“ unter „Ausgaben“.
    private var photoButton: some View {
        Button(action: onScan) { Label(T("today.photo"), systemImage: "camera") }.buttonStyle(.smallInk)
    }

    private func hero(_ calculator: PlanCalculator) -> some View {
        let words = TodaySentence(store: store, calculator: calculator)
        return VStack(alignment: .leading, spacing: 4) {
            Text(Fmt.capitalized(Fmt.dayLong(today)))
                .font(Style.text(.subheadline, weight: .semibold))
                .foregroundStyle(Style.mute)
            ScreenTitle(words.title, highlight: words.highlight, color: Style.homeText(words.role))
            Text(words.detail)
                .font(Style.text(.body))
                .foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            if calculator.plan(on: today).isNest {
                Text(T("today.nest"))
                    .font(Style.text(.subheadline))
                    .foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Mitgabe

    /// Was zur nächsten Übergabe mitgeht und wo sie ist. Wann sie ist, sagt schon der Satz oben.
    @ViewBuilder
    private func packing(_ calculator: PlanCalculator) -> some View {
        if let next = calculator.nextChangeover(after: today, nowMinutes: store.nowMinutes) {
            let items = store.packItems
            let done = !items.isEmpty && items.allSatisfy { $0.isChecked(for: next.day) }
            VStack(alignment: .leading, spacing: 0) {
                packHeader(title: done ? T("today.packed") : packTitle(next.day), place: calculator.plan(on: next.day).handoverPlace,
                           canEdit: !items.isEmpty)
                ForEach(items) { packRow($0, day: next.day) }
                if items.isEmpty { AddRow(text: T("today.pack.add")) { editPack = true }.rowRule() }
            }
            .padding(.top, 18)
        }
    }

    /// „Für morgen einpacken“
    private func packTitle(_ day: CivilDay) -> String {
        switch today.days(until: day) {
        case 0: return T("today.pack.today")
        case 1: return T("today.pack.tomorrow")
        case 2..<7: return T("today.pack.day", Fmt.weekday(day))
        default: return T("today.pack.day", Fmt.dayShort(day))
        }
    }

    /// Überschrift mit Ort, rechts „Ändern“ wie unter „Plan“.
    private func packHeader(title: String, place: String, canEdit: Bool) -> some View {
        let stacked = typeSize >= .xxxLarge
        let layout = stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0)) : AnyLayout(HStackLayout(spacing: 12))
        return layout {
            VStack(alignment: .leading, spacing: 0) {
                SectionTitle(title)
                if !place.isEmpty {
                    Text(T("today.place", place))
                        .font(Style.text(.subheadline))
                        .foregroundStyle(Style.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if canEdit {
                TextButton(T("common.edit")) { editPack = true }.accessibilityLabel(T("today.pack.edit"))
            }
        }
        .padding(.bottom, 4)
    }

    /// Abgehakt gilt nur für diese eine Übergabe.
    private func packRow(_ item: PackItem, day: CivilDay) -> some View {
        let checked = item.isChecked(for: day)
        return Button { toggle(item, day: day) } label: {
            HStack(spacing: 14) {
                CheckMark(isOn: checked)
                Text(item.title)
                    .font(Style.text(.body))
                    .foregroundStyle(checked ? Style.mute : Style.ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.vertical, 6)
            .frame(minHeight: Style.rowHeight)
            .rowRule()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(checked ? .isSelected : [])
    }

    private func toggle(_ item: PackItem, day: CivilDay) {
        Haptics.tick()
        store.update { data in
            var list = data.packList ?? []
            guard let index = list.firstIndex(where: { $0.id == item.id }) else { return }
            list[index].checkedFor = list[index].isChecked(for: day) ? nil : day
            data.packList = list
        }
    }

    // MARK: Noch offen

    /// Höchstens eine Zeile ohne Überschrift, wie unter „Plan“; bei mehr steht „3 offen“ und führt zur Liste.
    @ViewBuilder
    private var openItems: some View {
        let items = OpenItem.all(store)
        if let first = items.first {
            Group {
                if items.count == 1 {
                    // Der Grund eines Tauschwunschs steht im Tagesblatt, die Zeile nennt nur Person und Tag.
                    ArrowRow(text: first.text, detail: first.day == nil ? first.detail : nil, mark: first.mark) {
                        // Eine Anfrage öffnet gleich ihren Tag, dort steht die Antwort.
                        if let day = first.day { showDay = day } else { onOpenTab(first.tab) }
                    }
                } else {
                    ArrowRow(text: TN("today.open.count", items.count), detail: first.text) { showOpen = true }
                }
            }
            .padding(.top, 6)
        }
    }

    /// Termine der nächsten sieben Tage.
    @ViewBuilder
    private var events: some View {
        let list = store.upcomingEvents.filter { $0.day <= today.adding(days: 7) }
        if !list.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                SectionTitle(T("plan.events")).padding(.bottom, 4)
                ForEach(list.prefix(3)) { event in
                    ArrowRow(text: event.title, detail: EventText.line(event, store: store)) { editEvent = event }
                        .rowRule()
                }
            }
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
    }

    // MARK: Ohne Plan

    /// Gestrichelte Häuser ohne Licht: noch weiß niemand, wo die Kinder heute schlafen.
    private var noPlan: some View {
        FooterPage {
            VStack(alignment: .leading, spacing: 8) {
                ScreenTitle(T("today.noplan.title"))
                Text(T("today.noplan.text"))
                    .font(Style.text(.body))
                    .foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Style.gutter)
            .padding(.top, 12)
            EmptyHouses(height: typeSize.isAccessibilitySize ? 150 : 230)
                .padding(.top, typeSize.isAccessibilitySize ? 24 : 48)
            VStack(alignment: .leading, spacing: 8) {
                Text(T("today.noplan.hint"))
                    .font(Style.text(.body))
                    .foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
                TextButton(T("today.photo"), action: onScan)
            }
            .padding(.horizontal, Style.gutter)
            .padding(.top, 18)
        } footer: {
            Button(T("today.noplan.button")) { showWizard = true }.buttonStyle(.ink)
        }
    }
}

/// Höhe von „Heute“ ohne die Straße.
private struct TodayRest: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

/// Sichtbare Höhe von „Heute“ über der Menüleiste.
private struct TodayRoom: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

/// Was auf eine Antwort oder Angabe von mir wartet.
struct OpenItem: Identifiable {
    let id: String
    let text: String
    var detail: String?
    var mark: HouseMark?
    /// Reiter, in dem man es erledigt.
    let tab: String
    /// Tag, in dessen Blatt man antwortet.
    var day: CivilDay?

    @MainActor
    static func all(_ store: DataStore) -> [OpenItem] {
        var result: [OpenItem] = []
        for swap in store.pendingSwaps {
            result.append(OpenItem(id: swap.id.uuidString, text: SwapText.wish(swap, other: store.name(.other)),
                                   detail: swap.note.isEmpty ? nil : swap.note,
                                   mark: HouseMark(swap.newCaretaker, isPlanned: true), tab: "plan",
                                   day: swap.range.start))
        }
        if store.childNames.isEmpty {
            result.append(OpenItem(id: "names", text: T("today.children.add"), tab: "children"))
        }
        for expense in store.openExpenses.sorted(by: { $0.day > $1.day }) where expense.balanceCents < 0 {
            let title = expense.title.isEmpty ? T("category.\(expense.category.rawValue)") : expense.title
            result.append(OpenItem(id: expense.id.uuidString, text: title,
                                   detail: T("today.open.expense.mine", Money2.format(-expense.balanceCents)),
                                   mark: HouseMark(expense.paidBy), tab: "expenses"))
        }
        return result
    }
}

/// Alle offenen Punkte.
struct OpenItemsSheet: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let onOpenTab: (String) -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(OpenItem.all(store)) { item in
                        ArrowRow(text: item.text, detail: item.detail, mark: item.mark) { onOpenTab(item.tab) }
                            .rowRule()
                    }
                }
                .padding(.horizontal, Style.gutter)
                .padding(.vertical, 8)
            }
            .pageBackground()
            .navigationTitle(T("today.open.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { dismiss() } }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

/// Angaben zu einem Termin in einer Zeile.
enum EventText {
    /// „Do., 18. März, 19:00, du gehst hin“
    @MainActor
    static func line(_ event: FamilyEvent, store: DataStore) -> String {
        var parts = [Fmt.dayShort(event.day)]
        if let start = event.startMinutes { parts.append(Fmt.time(start)) }
        let kids = store.data.childNames(of: event)
        if !kids.isEmpty { parts.append(Fmt.list(kids)) }
        if let who = attending(event, other: store.name(.other)) { parts.append(who) }
        return parts.joined(separator: ", ")
    }

    /// „du gehst hin“ / „Jana geht hin“ / „ihr geht beide hin“
    static func attending(_ event: FamilyEvent, other: String) -> String? {
        switch event.attending {
        case []: return nil
        case [.me]: return T("event.go.me")
        case [.other]: return T("event.go.other", other)
        default: return T("event.go.both")
        }
    }
}

/// Mitgabe-Liste bearbeiten (Rucksack, Turnbeutel …).
struct PackListSheet: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var items: [PackItem] = []
    @State private var newTitle = ""
    @State private var loaded = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    ForEach($items) { $item in
                        TextField(T("pack.item"), text: $item.title)
                    }
                    .onDelete { items.remove(atOffsets: $0) }
                    HStack {
                        TextField(T("pack.new"), text: $newTitle)
                            .onSubmit(add)
                        Button(T("pack.add"), action: add)
                            .disabled(newTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                } footer: {
                    Text(T("pack.footer"))
                }
            }
            .navigationTitle(T("pack.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        add()
                        let cleaned = items.filter { !$0.title.trimmingCharacters(in: .whitespaces).isEmpty }
                        store.update { $0.packList = cleaned }
                        dismiss()
                    }
                }
            }
            .onAppear {
                guard !loaded else { return }
                loaded = true
                items = store.packItems
            }
        }
    }

    private func add() {
        let title = newTitle.trimmingCharacters(in: .whitespaces)
        guard !title.isEmpty else { return }
        items.append(PackItem(title: title))
        newTitle = ""
    }
}

extension CivilDay: Identifiable {
    var id: Int { ordinal }
}

/// Notiz zu einer Übergabe: pünktlich, verspätet, ausgefallen. Sachlich, nur für die eigene Übersicht. Eine Notiz je Tag:
/// Gibt es schon eine, wird sie geändert oder gelöscht.
struct HandoverNoteSheet: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let day: CivilDay
    @State private var existing: HandoverNote?
    @State private var outcome: HandoverOutcome = .onTime
    @State private var minutesLate = 15
    @State private var text = ""
    @State private var loaded = false

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker(T("note.outcome"), selection: $outcome) {
                        ForEach(HandoverOutcome.allCases, id: \.self) { value in
                            Text(T("outcome.\(value.rawValue)")).tag(value)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                    if outcome == .late {
                        Stepper(T("note.minutes", "\(minutesLate)"), value: $minutesLate, in: 5...240, step: 5)
                    }
                    TextField(T("note.text"), text: $text, axis: .vertical)
                } header: {
                    Text(Fmt.day(day))
                } footer: {
                    Text(T("note.footer"))
                }
                if let existing {
                    Section {
                        Button(T("common.delete"), role: .destructive) {
                            store.update { data in data.handoverNotes.removeAll { $0.id == existing.id } }
                            dismiss()
                        }
                    }
                }
            }
            .navigationTitle(T("note.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button(T("common.save"), action: save) }
            }
            .onAppear(perform: load)
        }
    }

    private func load() {
        guard !loaded else { return }
        loaded = true
        guard let note = store.data.handoverNotes.last(where: { $0.day == day }) else { return }
        existing = note
        outcome = note.outcome
        if note.minutesLate > 0 { minutesLate = min(max(note.minutesLate, 5), 240) }
        text = note.text
    }

    private func save() {
        var note = existing ?? HandoverNote(day: day, outcome: outcome)
        note.outcome = outcome
        note.minutesLate = outcome == .late ? minutesLate : 0
        note.text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        store.update { data in
            data.handoverNotes.removeAll { $0.day == day }
            data.handoverNotes.append(note)
        }
        dismiss()
    }
}
