import SwiftUI
import PhotoCore

/// Heute: ein Satz („Leo und Mia sind bei dir.“), darunter das Zeitband über die volle Breite. Schiebt man das Band,
/// nennt der Satz den vordersten Tag. Dann die nächste Übergabe mit Mitgabe und „Noch offen“. Unten der Foto-Knopf.
/// Die Verteilung der Tage steht unter „Plan“, nicht hier (keine tägliche Gerechtigkeitsfrage).
struct TodayView: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    let onScan: () -> Void
    let onOpenTab: (String) -> Void
    @State private var noteFor: CivilDay?
    @State private var editEvent: FamilyEvent?
    @State private var editPack = false
    /// Vom Band gewählter Tag; nil = heute.
    @State private var picked: CivilDay?

    private var today: CivilDay { store.today }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let calculator = store.calculator {
                        hero(calculator)
                            .padding(.horizontal, Style.gutter)
                        TodayBand(calculator: calculator, start: bandStart(calculator), today: today, nowMinutes: store.nowMinutes,
                                  otherName: store.name(.other), selected: selection(calculator))
                            .padding(.top, 22)
                        nextChangeover(calculator)
                            .padding(.horizontal, Style.gutter)
                            .padding(.top, 20)
                    } else {
                        noPlan
                            .padding(.horizontal, Style.gutter)
                    }
                    openItems
                        .padding(.horizontal, Style.gutter)
                        .padding(.top, 22)
                    if typeSize.isAccessibilitySize {
                        photoButton
                            .padding(.horizontal, Style.gutter)
                            .padding(.top, 20)
                    }
                }
                .padding(.top, 12)
                .padding(.bottom, 16)
            }
            if !typeSize.isAccessibilitySize {
                BottomBar { photoButton }
            }
        }
        .timecardBackground()
        .statusBarCover()
        .sheet(item: $noteFor) { HandoverNoteSheet(day: $0) }
        .sheet(item: $editEvent) { EventEditor(event: $0, isNew: false) }
        .sheet(isPresented: $editPack) { PackListSheet() }
    }

    private var photoButton: some View {
        Button(action: onScan) { Label(T("today.photo"), systemImage: "camera") }
            .buttonStyle(BlockButtonStyle.ink)
    }

    // MARK: Satz und Band

    private func bandStart(_ calculator: PlanCalculator) -> CivilDay { max(today, calculator.firstDay) }

    /// Gewählter Tag. Liegt er nach Mitternacht hinter uns, gilt wieder der Anfang des Bandes.
    private func shownDay(_ calculator: PlanCalculator) -> CivilDay { max(picked ?? today, bandStart(calculator)) }

    private func selection(_ calculator: PlanCalculator) -> Binding<CivilDay> {
        Binding(get: { shownDay(calculator) }, set: { picked = $0 == bandStart(calculator) ? nil : $0 })
    }

    private func place(_ role: ParentRole) -> String {
        role == .me ? T("at.you") : T("at.other", store.name(.other))
    }

    private var childNames: [String] { store.data.children.map(\.name).filter { !$0.isEmpty } }

    private func hero(_ calculator: PlanCalculator) -> some View {
        let day = shownDay(calculator)
        let isToday = day == today
        let role = isToday ? calculator.caretaker(on: day, minutes: store.nowMinutes) : calculator.caretaker(on: day)
        let whereText = place(role)
        return VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .center, spacing: 12) {
                Text(Self.capitalized(Fmt.dayLong(day)))
                    .font(Style.text(.subheadline, weight: .semibold))
                    .foregroundStyle(Style.mute)
                    .frame(maxWidth: .infinity, alignment: .leading)
                if picked != nil, !isToday {
                    Button(T("today.back")) { withAnimation { picked = nil } }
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
                .foregroundStyle(Style.mute)
                .fixedSize(horizontal: false, vertical: true)
            if calculator.plan(on: day).isNest {
                Text(T("today.nest"))
                    .font(Style.text(.subheadline))
                    .foregroundStyle(Style.mute)
            }
        }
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

    @ViewBuilder
    private func nextChangeover(_ calculator: PlanCalculator) -> some View {
        if let next = calculator.nextChangeover(after: today, nowMinutes: store.nowMinutes) {
            let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 0))
                : AnyLayout(HStackLayout(spacing: 0))
            VStack(alignment: .leading, spacing: 0) {
                layout {
                    dayTag(next.day)
                    changeoverText(next, plan: calculator.plan(on: next.day))
                }
                .fixedSize(horizontal: false, vertical: true)
                noteRow(calculator)
            }
            .background(Style.card, in: RoundedRectangle(cornerRadius: Style.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Style.radius, style: .continuous).stroke(Style.line, lineWidth: Style.lineWidth))
        }
    }

    /// Wochentag, Tag und Monat der Übergabe.
    @ViewBuilder
    private func dayTag(_ day: CivilDay) -> some View {
        if typeSize.isAccessibilitySize {
            Text(Self.capitalized(Fmt.dayShort(day)))
                .font(Style.head(.title3))
                .foregroundStyle(Style.ink)
                .padding([.horizontal, .top], 14)
        } else {
            VStack(spacing: 2) {
                Text(Fmt.weekdayShort(day)).font(Style.text(.footnote))
                Text("\(day.day)").font(Style.bigNumber(30)).foregroundStyle(Style.ink)
                Text(Fmt.monthShort(day)).font(Style.text(.footnote))
            }
            .foregroundStyle(Style.mute)
            .lineLimit(1)
            .minimumScaleFactor(0.7)
            .padding(.vertical, 14)
            .frame(width: 72)
            .frame(maxHeight: .infinity, alignment: .top)
            .overlay(alignment: .trailing) { DashedRule(vertical: true) }
            .accessibilityElement(children: .combine)
        }
    }

    private func changeoverText(_ next: Changeover, plan: CarePlan) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(Fmt.time(next.minutes) + " " + (next.to == .me ? T("today.handover.toYou")
                                                 : T("today.handover.to", store.name(next.to))))
                .font(Style.number(size: 22, relativeTo: .title2))
                .foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
            if !plan.handoverPlace.isEmpty {
                Text(plan.handoverPlace)
                    .font(Style.text(.body))
                    .foregroundStyle(Style.mute)
            }
            packList(for: next.day)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    /// Notiz zur letzten Übergabe: eintragen oder die vorhandene ändern.
    @ViewBuilder
    private func noteRow(_ calculator: PlanCalculator) -> some View {
        let recent = calculator.changeovers(in: DayRange(today.adding(days: -14), today))
        if let last = recent.last(where: { $0.day < today || $0.minutes <= store.nowMinutes }) {
            let note = store.data.handoverNotes.last { $0.day == last.day }
            DashedRule()
            ArrowRow(text: note.map { T("today.note.done", Fmt.dayShort(last.day), Fmt.outcome($0)) }
                     ?? T("today.note.add", Fmt.dayShort(last.day))) { noteFor = last.day }
                .padding(.horizontal, 14)
        }
    }

    /// Mitgabe zum Abhaken; abgehakt gilt nur für diese Übergabe.
    @ViewBuilder
    private func packList(for day: CivilDay) -> some View {
        let items = store.packItems
        VStack(alignment: .leading, spacing: 0) {
            if !items.isEmpty {
                FieldLabel(T("today.pack.title"))
                    .padding(.top, 6)
            }
            ForEach(items) { item in
                let checked = item.isChecked(for: day)
                Button {
                    toggle(item, day: day)
                } label: {
                    HStack(spacing: 10) {
                        Image(systemName: checked ? "checkmark.square.fill" : "square")
                            .font(.system(size: 20, weight: .regular))
                            .foregroundStyle(Style.ink)
                            .accessibilityHidden(true)
                        Text(item.title)
                            .font(Style.text(.body))
                            .foregroundStyle(Style.ink)
                            .strikethrough(checked, color: Style.mute)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(minHeight: Style.tap)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(checked ? .isSelected : [])
            }
            Button(items.isEmpty ? T("today.pack.add") : T("today.pack.edit")) { editPack = true }
                .font(Style.text(.subheadline, weight: .semibold))
                .foregroundStyle(Style.action)
                .frame(minHeight: Style.tap)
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

    private var noPlan: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(T("today.noplan.title")).font(Style.head(.title2)).foregroundStyle(Style.ink)
            Text(T("today.noplan.text")).font(Style.text(.body)).foregroundStyle(Style.mute)
            Button(T("today.noplan.button")) { onOpenTab("plan") }
                .buttonStyle(BlockButtonStyle.ink)
                .padding(.top, 4)
        }
        .ticket()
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
                FieldLabel(T("today.open.title"))
                    .padding(.bottom, 6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .rowRule(Style.line)
                if namesMissing {
                    ArrowRow(text: T("today.children.add")) { onOpenTab("children") }
                        .rowRule()
                }
                ForEach(events) { event in
                    openRow(T("today.stamp.event"),
                            "\(Fmt.dayShort(event.day))\(event.startMinutes.map { " · " + Fmt.time($0) } ?? "") · \(event.title)") {
                        editEvent = event
                    }
                }
                ForEach(swaps) { swap in
                    openRow(T("today.stamp.swap"), swap.requestedBy == .other
                            ? T("today.open.swap.other", store.name(.other), Fmt.days(swap.range))
                            : T("today.open.swap.mine", Fmt.days(swap.range))) { onOpenTab("plan") }
                }
                ForEach(expenses.prefix(3)) { expense in
                    openRow(T("today.stamp.expense"), expenseText(expense)) { onOpenTab("expenses") }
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

    private func openRow(_ stamp: String, _ text: String, action: @escaping () -> Void) -> some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(spacing: 10))
        return Button(action: action) {
            HStack(spacing: 10) {
                layout {
                    Stamp(text: stamp, color: Style.ink)
                    Text(text)
                        .font(Style.text(.body))
                        .foregroundStyle(Style.ink)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Style.mute)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, 8)
            .frame(minHeight: 48)
            .rowRule()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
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
