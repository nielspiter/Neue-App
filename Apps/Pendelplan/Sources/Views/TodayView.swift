import SwiftUI
import PhotoCore

/// Start (Entwurf heute-2 „Fahrkarte mit Kerben“, mit Astras Übernahmen aus Runde 2): Satz „Leo und Mia sind bei dir.“
/// groß, Pendel-Leiste mit beschrifteten Abschnitten, Übergabe als Fahrkarte mit „Mitgeben“, darunter „Noch offen“
/// (Ausgaben mit dem persönlichen Anteil statt nur „offen“), Foto-Knopf unten. Die Monatsverteilung steht unter „Plan“,
/// nicht auf Heute (keine tägliche Gerechtigkeitsfrage).
struct TodayView: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    let onScan: () -> Void
    let onOpenTab: (String) -> Void
    @State private var noteFor: CivilDay?
    @State private var editPack = false

    private var today: CivilDay { .today }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    if let calculator = store.calculator {
                        hero(calculator)
                        PendelBar(calculator: calculator, start: today, otherName: store.name(.other))
                            .padding(.top, 26)
                        nextChangeover(calculator)
                            .padding(.top, 22)
                    } else {
                        noPlan
                    }
                    openItems
                        .padding(.top, 18)
                    Text(T("today.photo.note"))
                        .font(Style.text(.footnote))
                        .foregroundStyle(Style.mute)
                        .padding(.top, 14)
                }
                .padding(.horizontal, Style.gutter)
                .padding(.top, 12)
                .padding(.bottom, 16)
            }
            .safeAreaInset(edge: .bottom) {
                Button(action: onScan) {
                    Label(T("today.photo"), systemImage: "camera")
                }
                .buttonStyle(BlockButtonStyle.ink)
                .padding(.horizontal, Style.gutter)
                .padding(.vertical, 10)
                .background(Style.background)
            }
            .timecardBackground()
            .toolbar(.hidden, for: .navigationBar)
            .sheet(item: $noteFor) { day in
                HandoverNoteSheet(day: day)
            }
            .sheet(isPresented: $editPack) {
                PackListSheet()
            }
        }
    }

    // MARK: Teile

    private func place(_ role: ParentRole) -> String {
        role == .me ? T("at.you") : T("at.other", store.name(.other))
    }

    private var childNames: [String] { store.data.children.map(\.name).filter { !$0.isEmpty } }

    private func hero(_ calculator: PlanCalculator) -> some View {
        let role = calculator.caretaker(on: today)
        let list = ListFormatter()
        list.locale = LanguageSettings.locale
        let who = childNames.isEmpty ? T("today.kids") : (list.string(from: childNames) ?? T("today.kids"))
        let where_ = place(role)
        let sentence = T(childNames.count == 1 ? "today.hero.one" : "today.hero.many", who, where_)
        let next = calculator.nextChangeover(after: today, nowMinutes: PendelBar.nowMinutes)
        return VStack(alignment: .leading, spacing: 6) {
            Text(Fmt.dayLong(today).uppercased())
                .font(Style.number(.footnote, weight: .bold))
                .tracking(1.4)
                .foregroundStyle(Style.mute)
            Text(Highlight.text(sentence, highlight: where_, color: Style.homeText(role)))
                .font(Style.hero)
                .foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if let next {
                Text(untilText(next))
                    .font(Style.text(.body))
                    .foregroundStyle(Style.mute)
            }
            if calculator.plan.isNest {
                Text(T("today.nest"))
                    .font(Style.text(.footnote, weight: .semibold))
                    .foregroundStyle(Style.ink)
            }
        }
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

    @ViewBuilder
    private func nextChangeover(_ calculator: PlanCalculator) -> some View {
        if let next = calculator.nextChangeover(after: today, nowMinutes: PendelBar.nowMinutes) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 0) {
                    // Abschnitt links: Tag wie auf einer Fahrkarte, schmal.
                    VStack(spacing: 2) {
                        Text(Fmt.weekdayShort(next.day).uppercased())
                            .font(Style.number(.footnote, weight: .regular))
                        Text("\(next.day.day)")
                            .font(Style.bigNumber(30))
                            .foregroundStyle(Style.ink)
                        Text(Fmt.monthShort(next.day).uppercased())
                            .font(Style.number(.footnote, weight: .regular))
                    }
                    .foregroundStyle(Style.mute)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.vertical, 12)
                    .frame(width: 72)
                    .frame(maxHeight: .infinity)
                    .overlay(alignment: .trailing) { DashedRule(vertical: true) }
                    .accessibilityElement(children: .combine)
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .firstTextBaseline, spacing: 8) {
                            Text(Fmt.time(next.minutes))
                                .font(Style.number(size: 26, relativeTo: .title2))
                                .foregroundStyle(Style.ink)
                            Text(next.to == .me ? T("today.handover.toYou") : T("today.handover.to", store.name(next.to)))
                                .font(Style.text(.body))
                                .foregroundStyle(Style.mute)
                        }
                        if !calculator.plan.handoverPlace.isEmpty {
                            Text(calculator.plan.handoverPlace)
                                .font(Style.text(.body))
                                .foregroundStyle(Style.ink)
                        }
                        packList(for: next.day)
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .fixedSize(horizontal: false, vertical: true)
                .background(Style.card, in: RoundedRectangle(cornerRadius: Style.radius))
                .overlay(RoundedRectangle(cornerRadius: Style.radius).stroke(Style.line, lineWidth: Style.lineWidth))
                if let last = calculator.changeovers(in: DayRange(today.adding(days: -14), today)).last,
                   !store.data.handoverNotes.contains(where: { $0.day == last.day }) {
                    Button(T("today.note.add", Fmt.dayShort(last.day))) { noteFor = last.day }
                        .font(Style.text(.subheadline, weight: .semibold))
                        .foregroundStyle(Style.ink)
                        .frame(minHeight: Style.tap)
                }
            }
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
                            .font(Style.text(.callout))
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
            FieldLabel(T("today.noplan.label"))
            Text(T("today.noplan.title")).font(Style.head(.title2)).foregroundStyle(Style.ink)
            Text(T("today.noplan.text")).font(Style.text(.body)).foregroundStyle(Style.mute)
            Button(T("today.noplan.button")) { onOpenTab("plan") }
                .buttonStyle(BlockButtonStyle.ink)
        }
        .ticket()
    }

    @ViewBuilder
    private var openItems: some View {
        let swaps = store.pendingSwaps.filter { $0.day >= today }.sorted { $0.day < $1.day }
        let expenses = core.purchases.hasAccess ? store.openExpenses.sorted { $0.day > $1.day } : []
        let events = store.data.events.filter { $0.day >= today && $0.day <= today.adding(days: 14) }
            .sorted { $0.day < $1.day }
        if !swaps.isEmpty || !expenses.isEmpty || !events.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                FieldLabel(T("today.open.title"))
                    .padding(.bottom, 6)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .rowRule(Style.line)
                ForEach(expenses.prefix(3)) { expense in
                    Button { onOpenTab("expenses") } label: {
                        openRow(stamp: T("today.stamp.expense"), text: expenseText(expense), showsChevron: true)
                    }
                    .buttonStyle(.plain)
                }
                ForEach(swaps) { swap in
                    Button { onOpenTab("plan") } label: {
                        openRow(stamp: T("today.stamp.swap"),
                                text: swap.requestedBy == .other
                                    ? T("today.open.swap.other", store.name(.other), Fmt.dayShort(swap.day))
                                    : T("today.open.swap.mine", Fmt.dayShort(swap.day)),
                                showsChevron: true)
                    }
                    .buttonStyle(.plain)
                }
                ForEach(events) { event in
                    openRow(stamp: T("today.stamp.event"),
                            text: "\(Fmt.dayShort(event.day))\(event.startMinutes.map { " · " + Fmt.time($0) } ?? "") · \(event.title)",
                            showsChevron: false)
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityLabel(T("today.open.title"))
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

    private func openRow(stamp: String, text: String, showsChevron: Bool) -> some View {
        HStack(spacing: 10) {
            Stamp(text: stamp, color: Style.warning)
            Text(text)
                .font(Style.text(.body))
                .foregroundStyle(Style.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            if showsChevron {
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Style.ink)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, 6)
        .frame(minHeight: 46)
        .rowRule()
        .contentShape(Rectangle())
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

/// Notiz zu einer Übergabe: pünktlich, verspätet, ausgefallen. Sachlich, nur für die eigene Übersicht.
struct HandoverNoteSheet: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let day: CivilDay
    @State private var outcome: HandoverOutcome = .onTime
    @State private var minutesLate = 15
    @State private var text = ""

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
            }
            .navigationTitle(T("note.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        store.update {
                            $0.handoverNotes.append(HandoverNote(day: day, outcome: outcome,
                                                                 minutesLate: outcome == .late ? minutesLate : 0, text: text))
                        }
                        dismiss()
                    }
                }
            }
        }
    }
}
