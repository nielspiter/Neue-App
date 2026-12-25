import SwiftUI
import PhotoCore

/// Heute: ein Satz („Leo und Mia sind bei dir.“) unter dem Himmel des Zuhauses, in dem die Kinder gerade sind, darunter die
/// Häuserzeile der nächsten Wochen mit dem hellen Fenster. Antippen eines Tages ändert den Satz. Dann, was zur nächsten
/// Übergabe mitgeht, und „Noch offen“. Unten der Foto-Knopf.
/// Die Verteilung der Tage steht unter „Plan“, nicht hier (keine tägliche Gerechtigkeitsfrage).
struct TodayView: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onScan: () -> Void
    let onOpenTab: (String) -> Void
    @State private var noteFor: CivilDay?
    @State private var editEvent: FamilyEvent?
    @State private var editPack = false
    /// In der Häuserzeile gewählter Tag; nil = heute.
    @State private var picked: CivilDay?

    private var today: CivilDay { store.today }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let calculator = store.calculator {
                        hero(calculator)
                            .padding(.horizontal, Style.gutter)
                            .padding(.top, 14)
                            .padding(.bottom, 24)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .sky(sky)
                        TodayStreet(calculator: calculator,
                                    start: LitNight.streetStart(calculator, today: today, nowMinutes: store.nowMinutes),
                                    today: today,
                                    lit: LitNight.day(calculator, today: today, nowMinutes: store.nowMinutes),
                                    otherName: store.name(.other), sky: sky, selected: selection(calculator))
                        nextChangeover(calculator)
                            .padding(.horizontal, Style.gutter)
                            .padding(.top, 24)
                    } else {
                        noPlan
                    }
                    openItems
                        .padding(.horizontal, Style.gutter)
                        .padding(.top, 26)
                    if typeSize.isAccessibilitySize {
                        photoButton
                            .padding(.horizontal, Style.gutter)
                            .padding(.top, 20)
                    }
                }
                .padding(.bottom, 26)
            }
            if !typeSize.isAccessibilitySize {
                BottomBar { photoButton }
            }
        }
        .animation(reduceMotion ? nil : .easeInOut(duration: 0.25), value: picked)
        .timecardBackground()
        .statusBarCover(sky)
        .sheet(item: $noteFor) { HandoverNoteSheet(day: $0) }
        .sheet(item: $editEvent) { EventEditor(event: $0, isNew: false) }
        .sheet(isPresented: $editPack) { PackListSheet() }
    }

    /// Himmelsfarbe: das Zuhause, in dem die Kinder am gezeigten Tag sind.
    private var sky: Color {
        guard let calculator = store.calculator else { return Style.homeTint(.me) }
        return Style.homeTint(shownRole(calculator))
    }

    private func shownRole(_ calculator: PlanCalculator) -> ParentRole {
        let day = shownDay(calculator)
        return day == today ? calculator.caretaker(on: day, minutes: store.nowMinutes) : calculator.caretaker(on: day)
    }

    private var photoButton: some View {
        Button(action: onScan) { Label(T("today.photo"), systemImage: "camera") }
            .buttonStyle(BlockButtonStyle.ink)
    }

    // MARK: Satz

    /// Heute, oder der erste Tag des Plans, wenn er noch bevorsteht.
    private func firstShown(_ calculator: PlanCalculator) -> CivilDay { max(today, calculator.firstDay) }

    /// Gewählter Tag; nach Mitternacht gilt ein Tag, der hinter der Häuserzeile liegt, nicht mehr.
    private func shownDay(_ calculator: PlanCalculator) -> CivilDay {
        guard let picked, picked >= LitNight.streetStart(calculator, today: today, nowMinutes: store.nowMinutes) else {
            return firstShown(calculator)
        }
        return picked
    }

    private func selection(_ calculator: PlanCalculator) -> Binding<CivilDay> {
        Binding(get: { shownDay(calculator) }, set: { picked = $0 == firstShown(calculator) ? nil : $0 })
    }

    private func place(_ role: ParentRole) -> String {
        role == .me ? T("at.you") : T("at.other", store.name(.other))
    }

    private var childNames: [String] { store.data.children.map(\.name).filter { !$0.isEmpty } }

    private func hero(_ calculator: PlanCalculator) -> some View {
        let day = shownDay(calculator)
        let isToday = day == today
        let role = shownRole(calculator)
        let whereText = place(role)
        return VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .center, spacing: 12) {
                Text(Self.capitalized(Fmt.dayLong(day)))
                    .font(Style.text(.subheadline, weight: .semibold))
                    .foregroundStyle(Style.ink.opacity(0.72))
                    .frame(maxWidth: .infinity, alignment: .leading)
                if picked != nil, !isToday {
                    Button(T("today.back")) { picked = nil }
                        .font(Style.text(.subheadline, weight: .semibold))
                        .foregroundStyle(Style.action)
                }
            }
            // Feste Höhe, damit der Satz beim Schieben nicht springt, wenn der Knopf dazukommt.
            .frame(minHeight: 28)
            Text(Highlight.text(sentence(whereText), highlight: whereText, color: Style.homeText(role)))
                .font(Style.hero)
                .foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            Text(detail(calculator, day: day))
                .font(Style.text(.body))
                .foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            if calculator.plan(on: day).isNest {
                Text(T("today.nest"))
                    .font(Style.text(.subheadline))
                    .foregroundStyle(Style.ink.opacity(0.72))
            }
        }
        // Darüber hinaus wüchse der Satz über den ersten Bildschirm hinaus und die Häuser wären nicht mehr zu sehen.
        .dynamicTypeSize(...DynamicTypeSize.accessibility3)
    }

    /// „Leo und Mia sind bei dir.“; ohne Namen „Die Kinder sind bei dir.“
    private func sentence(_ whereText: String) -> String {
        guard !childNames.isEmpty else { return Self.capitalized(T("today.hero.many", T("today.kids"), whereText)) }
        let list = ListFormatter()
        list.locale = LanguageSettings.locale
        let who = list.string(from: childNames) ?? childNames.joined(separator: ", ")
        return T(childNames.count == 1 ? "today.hero.one" : "today.hero.many", who, whereText)
    }

    static func capitalized(_ text: String) -> String { text.prefix(1).uppercased() + text.dropFirst() }

    /// Was unter dem Satz steht: der Beginn eines künftigen Plans, die Übergabe am gewählten Tag oder die nächste.
    private func detail(_ calculator: PlanCalculator, day: CivilDay) -> String {
        if today < calculator.firstDay { return T("today.starts", Fmt.day(calculator.firstDay)) }
        if day != today, let change = calculator.changeovers(in: DayRange(day, day)).first {
            return T("today.day.change", Fmt.time(change.minutes), place(change.from))
        }
        let next = day == today ? calculator.nextChangeover(after: day, nowMinutes: store.nowMinutes)
            : calculator.nextChangeover(after: day)
        return next.map(untilText) ?? T("today.next.none")
    }

    /// „bis Mittwoch 16:30, dann bei Jana“
    private func untilText(_ next: Changeover) -> String {
        let distance = today.days(until: next.day)
        let when: String
        if distance == 0 {
            when = T("today.until.today")
        } else if distance < 7 {
            when = Fmt.weekday(next.day)
        } else {
            when = Fmt.dayShort(next.day)
        }
        return T("today.until", when, Fmt.time(next.minutes), place(next.to))
    }

    // MARK: Nächste Übergabe

    /// Was zur nächsten Übergabe mitgeht, wo sie ist und die Notiz zur letzten. Wann sie ist, sagt schon der Satz oben.
    @ViewBuilder
    private func nextChangeover(_ calculator: PlanCalculator) -> some View {
        if let next = calculator.nextChangeover(after: today, nowMinutes: store.nowMinutes) {
            let place = calculator.plan(on: next.day).handoverPlace
            let layout = typeSize >= .xxxLarge ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2))
                : AnyLayout(HStackLayout(alignment: .firstTextBaseline, spacing: 12))
            VStack(alignment: .leading, spacing: 0) {
                layout {
                    SectionTitle(T("today.handover.title"))
                    if typeSize < .xxxLarge { Spacer(minLength: 0) }
                    if !place.isEmpty {
                        Text(place)
                            .font(Style.text(.subheadline))
                            .foregroundStyle(Style.mute)
                            .multilineTextAlignment(typeSize >= .xxxLarge ? .leading : .trailing)
                    }
                }
                .padding(.bottom, 4)
                packList(for: next.day)
                noteRow(calculator)
            }
        }
    }

    /// Notiz zur letzten Übergabe: eintragen oder die vorhandene ändern.
    @ViewBuilder
    private func noteRow(_ calculator: PlanCalculator) -> some View {
        let recent = calculator.changeovers(in: DayRange(today.adding(days: -14), today))
        if let last = recent.last(where: { $0.day < today || $0.minutes <= store.nowMinutes }) {
            let note = store.data.handoverNotes.last { $0.day == last.day }
            ArrowRow(text: note.map { T("today.note.done", Fmt.dayShort(last.day), Fmt.outcome($0)) }
                     ?? T("today.note.add", Fmt.dayShort(last.day))) { noteFor = last.day }
                .rowRule()
        }
    }

    /// Mitgabe zum Abhaken; abgehakt gilt nur für diese Übergabe.
    @ViewBuilder
    private func packList(for day: CivilDay) -> some View {
        let items = store.packItems
        VStack(alignment: .leading, spacing: 0) {
            ForEach(items) { item in
                let checked = item.isChecked(for: day)
                Button {
                    toggle(item, day: day)
                } label: {
                    HStack(spacing: 12) {
                        CheckMark(isOn: checked)
                        Text(item.title)
                            .font(Style.text(.body))
                            .foregroundStyle(checked ? Style.mute : Style.ink)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(.vertical, 6)
                    .frame(minHeight: 52)
                    .rowRule()
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(checked ? .isSelected : [])
            }
            HStack(spacing: 12) {
                if !items.isEmpty, items.allSatisfy({ $0.isChecked(for: day) }) {
                    // Der kleine schöne Moment: Es ist an alles gedacht.
                    Text(T("today.packed"))
                        .font(Style.text(.body, weight: .semibold))
                        .foregroundStyle(Style.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .transition(.opacity)
                }
                Spacer(minLength: 0)
                Button(items.isEmpty ? T("today.pack.add") : T("today.pack.edit")) { editPack = true }
                    .font(Style.text(.subheadline, weight: .semibold))
                    .foregroundStyle(Style.action)
                    .frame(minHeight: Style.tap)
            }
        }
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

    /// Ohne Plan: dieselbe Straße, noch ohne Licht.
    private var noPlan: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 8) {
                ScreenTitle(T("today.noplan.title"))
                Text(T("today.noplan.text")).font(Style.text(.body)).foregroundStyle(Style.ink)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Style.gutter)
            .padding(.top, 14)
            .padding(.bottom, 28)
            .frame(maxWidth: .infinity, alignment: .leading)
            .sky(sky)
            SampleStreet(lit: nil, sky: sky)
            Button(T("today.noplan.button")) { onOpenTab("plan") }
                .buttonStyle(LineButtonStyle())
                .padding(.horizontal, Style.gutter)
                .padding(.top, 24)
        }
    }

    // MARK: Noch offen

    @ViewBuilder
    private var openItems: some View {
        let swaps = store.pendingSwaps
        let expenses = store.openExpenses.sorted { $0.day > $1.day }
        let events = store.upcomingEvents.filter { $0.day <= today.adding(days: 14) }
        let namesMissing = store.calculator != nil && childNames.isEmpty
        if namesMissing || !swaps.isEmpty || !expenses.isEmpty || !events.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                SectionTitle(T("today.open.title"))
                    .padding(.bottom, 4)
                if namesMissing {
                    ArrowRow(text: T("today.children.add")) { onOpenTab("children") }
                        .rowRule()
                }
                ForEach(events) { event in
                    ArrowRow(text: event.title, detail: PlanScreen.eventDetail(event)) { editEvent = event }
                        .rowRule()
                }
                ForEach(swaps) { swap in
                    ArrowRow(text: swap.requestedBy == .other
                             ? T("today.open.swap.other", store.name(.other), Fmt.days(swap.range))
                             : T("today.open.swap.mine", Fmt.days(swap.range)),
                             detail: T("today.stamp.swap")) { onOpenTab("plan") }
                        .rowRule()
                }
                ForEach(expenses.prefix(3)) { expense in
                    ArrowRow(text: expenseText(expense), detail: T("today.stamp.expense")) { onOpenTab("expenses") }
                        .rowRule()
                }
            }
        }
    }

    /// „Brille Mia · Jana trägt 48,00 €“ bzw. „… · dein Anteil 12,00 €“: was diese Ausgabe für mich bedeutet.
    private func expenseText(_ expense: Expense) -> String {
        let title = expense.title.isEmpty ? T("category.\(expense.category.rawValue)") : expense.title
        let cents = expense.balanceCents
        if cents > 0 { return T("today.open.expense.theirs", title, store.name(.other), Money2.format(cents)) }
        if cents < 0 { return T("today.open.expense.mine", title, Money2.format(-cents)) }
        return T("today.open.expense.none", title, Money2.format(expense.amountCents))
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
