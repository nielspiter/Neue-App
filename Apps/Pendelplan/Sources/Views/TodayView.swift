import SwiftUI
import PhotoCore

/// Titel und Untersatz auf „Heute“. Am Wechseltag vor der Uhrzeit nennt der Titel, wohin es geht, also dieselbe Nacht wie das
/// Licht; wo die Kinder bis dahin sind, sagt der Satz darunter.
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
                detail = T("today.next.tomorrow", Fmt.time(next.minutes), toward(next.to))
            } else {
                detail = T("today.next.day", Fmt.dayShort(next.day), Fmt.time(next.minutes), toward(next.to))
            }
        } else {
            detail = T("today.next.none")
        }
    }
}

/// Heute: ein Satz, darunter dieser und der nächste Aufenthalt mit dem Licht für heute Nacht, dann, was zur nächsten Übergabe
/// mitgeht. Der Foto-Knopf steht fest über der Menüleiste; was offen ist und die nächsten Termine rollen darunter.
/// Die Verteilung der Nächte steht unter „Plan“, nicht hier (keine tägliche Gerechtigkeitsfrage).
struct TodayView: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let onScan: () -> Void
    let onOpenTab: (String) -> Void
    @State private var showDay: CivilDay?
    @State private var editEvent: FamilyEvent?
    @State private var editPack = false
    @State private var showWizard = false
    /// Neue Gestaltung ohne Plan: der angetippte Rhythmus.
    @State private var startModel: PlanModel?
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
    @State private var showOpen = false
    /// Die eben hier beantwortete Anfrage: Bis „Fertig“ steht an ihrer Stelle der Weg zur Nachricht.
    @State private var answered: UUID?
    @State private var message: ShareItems?
    /// Sichtbare Höhe über dem Foto-Knopf.
    @State private var room: CGFloat = 0

    private var today: CivilDay { store.today }
    private var request: TodayRequest? { TodayRequest.pick(store.data.swaps, pending: store.pendingSwaps, answered: answered) }

    var body: some View {
        Group {
            if let calculator = store.calculator {
                withPlan(calculator)
            } else if LookVariant.shown(lookRaw) == .bold {
                RhythmStart(names: store.houseNames, onPick: { startModel = $0 }, onOther: { showWizard = true }, onScan: onScan)
            } else {
                noPlan
            }
        }
        .pageBackground()
        .statusBarCover()
        .sheet(item: $showDay) { DaySheet(day: $0) }
        .sheet(item: $editEvent) { EventEditor(event: $0, isNew: false) }
        .sheet(isPresented: $editPack) { PackListSheet() }
        .sheet(isPresented: $showWizard) { PlanWizard(onDone: {}) }
        .sheet(item: $startModel) { PlanWizard(startModel: $0, onDone: {}) }
        .sheet(isPresented: $showOpen) {
            OpenItemsSheet(hidden: request?.openID) { target in
                showOpen = false
                onOpenTab(target)
            }
        }
        .sheet(item: $message) { ShareSheet(items: $0.items) }
        .onChange(of: store.today) { answered = nil }
    }

    // MARK: Mit Plan

    private func withPlan(_ calculator: PlanCalculator) -> some View {
        let large = typeSize.isAccessibilitySize
        let request = self.request
        let look: StreetLook = large ? .large : .today(room: room, hasRequest: request != nil)
        let isLow = look == .low
        let packItems: Int = store.packItems.count
        let isSmall = !large && StreetLook.hasSmallTitle(room: room, hasRequest: request != nil)
        return FooterPage(isPinned: true) {
            // Bei großer Schrift, mit einer Anfrage oder wenig Höhe bliebe sonst eine Zeile halb unter dem Knopf stehen.
            FoldColumn(isActive: large || isSmall || request != nil) {
                hero(calculator, isSmall: isSmall)
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 12)
                    .padding(.bottom, isLow ? 8 : large || isSmall ? 12 : 30)
                street(calculator, look: look, isLow: isLow)
                    .takesSlack()
                    .stretches(isLow ? StreetLook.lowStretch : 0)
                Group {
                    // Überall dieselbe Reihenfolge. Nur eine lange Packliste schöbe auf niedrigen Bildschirmen die Anfrage aus dem
                    // ersten Bild: Dann steht sie davor.
                    if isLow, packItems > PackItem.lowLimit, let request { requestRows(request) }
                    packing(calculator, isLow: isLow)
                    if !isLow || packItems <= PackItem.lowLimit, let request { requestRows(request) }
                    openItems(hidden: request?.openID)
                    events
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Style.gutter)
            }
        } footer: {
            Button(action: onScan) { Label(T("today.photo"), systemImage: "camera") }.buttonStyle(.ink)
        }
        .background {
            GeometryReader { proxy in Color.clear.preference(key: TodayRoom.self, value: proxy.size.height) }
        }
        // Knopf samt Rand ist 78 pt hoch.
        .onPreferenceChange(TodayRoom.self) { room = $0 - Style.buttonHeight - 24 }
    }

    @ViewBuilder
    private func street(_ calculator: PlanCalculator, look: StreetLook, isLow: Bool) -> some View {
        if isLow {
            StretchingStayStreet(calculator: calculator, today: today, names: store.houseNames, look: look,
                                 most: StreetLook.lowStretch) { showDay = $0 }
        } else {
            StayStreet(calculator: calculator, today: today, names: store.houseNames, look: look) { showDay = $0 }
        }
    }

    private func hero(_ calculator: PlanCalculator, isSmall: Bool) -> some View {
        let words = TodaySentence(store: store, calculator: calculator)
        return VStack(alignment: .leading, spacing: isSmall ? 2 : 4) {
            ScreenTitle(words.title, highlight: words.highlight, color: Style.homeText(words.role), isSmall: isSmall)
            Text(words.detail)
                .font(Style.text(.body))
                .foregroundStyle(Style.ink)
                .fixedSize(horizontal: false, vertical: true)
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

    /// Was zur nächsten Übergabe mitgeht, jede Zeile für sich. Wann sie ist, sagt der Satz oben; wo sie ist, steht im Tagesblatt.
    @ViewBuilder
    private func packing(_ calculator: PlanCalculator, isLow: Bool) -> some View {
        if let next = calculator.nextChangeover(after: today, nowMinutes: store.nowMinutes) {
            let items: [PackItem] = PackItem.openFirst(store.packItems, for: next.day)
            let large = typeSize.isAccessibilitySize
            let done = !items.isEmpty && items.allSatisfy { $0.isChecked(for: next.day) }
            Group {
                packHeader(done ? T("today.packed") : packTitle(next.day), canEdit: !items.isEmpty && !large)
                    .padding(.top, large || isLow ? 0 : 6)
                ForEach(items) { packRow($0, day: next.day, height: isLow ? Style.tap : Style.rowHeight) }
                if items.isEmpty {
                    AddRow(text: T("today.pack.add")) { editPack = true }.rowRule()
                } else if large {
                    TextButton(T("common.edit")) { editPack = true }.accessibilityLabel(T("today.pack.edit"))
                }
            }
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

    /// Überschrift, rechts „Ändern“; bei großer Schrift steht es unter der Liste.
    private func packHeader(_ title: String, canEdit: Bool) -> some View {
        HStack(spacing: 12) {
            SectionTitle(title).frame(maxWidth: .infinity, alignment: .leading)
            if canEdit {
                TextButton(T("common.edit")) { editPack = true }.accessibilityLabel(T("today.pack.edit"))
            }
        }
        .frame(minHeight: Style.tap)
    }

    /// Offene Sachen stehen oben. Abgehakt gilt nur für diese eine Übergabe.
    private func packRow(_ item: PackItem, day: CivilDay, height: CGFloat) -> some View {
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
            .frame(minHeight: height)
            .rowRule()
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(checked ? .isSelected : [])
    }

    private func toggle(_ item: PackItem, day: CivilDay) {
        Haptics.tick()
        // Die Zeile rückt zu den offenen oder den erledigten Sachen.
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.25)) {
            store.update { data in
                var list = data.packList ?? []
                guard let index = list.firstIndex(where: { $0.id == item.id }) else { return }
                list[index].checkedFor = list[index].isChecked(for: day) ? nil : day
                data.packList = list
            }
        }
    }

    // MARK: Anfrage

    /// Eine Anfrage an mich: wer die Kinder wann möchte, was dafür zurückkommt, und gleich die Antwort. Beide Knöpfe sind ruhig, der
    /// eine Hauptknopf der Seite bleibt der für das Foto. Jeder Teil ist eine eigene Zeile der Spalte.
    @ViewBuilder
    private func requestRows(_ request: TodayRequest) -> some View {
        let other = store.name(.other)
        switch request {
        case .open(let swap):
            let wish = SwapText.wish(swap, other: other)
            // Der Grund steht im Tagesblatt, das die Zeile öffnet.
            ArrowRow(text: wish, detail: SwapText.back(swap, other: other), mark: HouseMark(swap.newCaretaker, isPlanned: true)) {
                showDay = swap.range.start
            }
            .padding(.top, 10)
            ButtonPair {
                Button(T("swap.me.no")) { answer(swap, .declined) }.buttonStyle(.smallSoft).accessibilityHint(wish)
            } second: {
                Button(T("swap.me.yes")) { answer(swap, .accepted) }.buttonStyle(.smallSoft).accessibilityHint(wish)
            }
            .padding(.top, 4)
        case .answered(let swap):
            VStack(alignment: .leading, spacing: 0) {
                HStack(spacing: 12) {
                    SectionTitle(SwapText.outcome(swap.response)).frame(maxWidth: .infinity, alignment: .leading)
                    TextButton(T("common.done")) { answered = nil }
                }
                .frame(minHeight: Style.tap)
                Text(T("swap.told.other", other))
                    .font(Style.text(.subheadline))
                    .foregroundStyle(Style.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 10)
            Button { message = ShareItems(items: [SwapText.reply(swap)]) } label: {
                Label(T("swap.send.answer"), systemImage: "square.and.arrow.up")
            }
            .buttonStyle(.smallSoft)
            .padding(.top, 10)
        }
    }

    /// Antwort speichern, mit „Rückgängig“ am unteren Rand.
    private func answer(_ swap: SwapRequest, _ response: SwapResponse) {
        Haptics.success()
        let today = store.today
        store.remove(SwapText.outcome(response)) { $0.answerSwap(swap.id, response, on: today) }
        answered = swap.id
    }

    // MARK: Noch offen

    /// Höchstens eine Zeile ohne Überschrift, wie unter „Plan“; bei mehr steht „3 offen“ und führt zur Liste. `hidden`: die Anfrage, die
    /// schon mit ihren Knöpfen darüber steht.
    @ViewBuilder
    private func openItems(hidden: UUID?) -> some View {
        let items = OpenItem.all(store, hidden: hidden)
        if let first = items.first {
            Group {
                if items.count == 1 {
                    // Der Grund eines Tauschwunschs steht im Tagesblatt, die Zeile nennt nur Person und Tage.
                    ArrowRow(text: first.text, detail: first.day == nil ? first.detail : first.back, mark: first.mark) {
                        // Eine Anfrage öffnet gleich ihren Tag, dort steht die Antwort.
                        if let day = first.day { showDay = day } else { onOpenTab(first.tab) }
                    }
                } else {
                    ArrowRow(text: TN("today.open.count", items.count), detail: first.text) { showOpen = true }
                }
            }
            .padding(.top, 18)
        }
    }

    /// Termine der nächsten sieben Tage.
    @ViewBuilder
    private var events: some View {
        let list = store.upcomingEvents.filter { $0.day <= today.adding(days: 7) }
        if !list.isEmpty {
            VStack(alignment: .leading, spacing: 0) {
                SectionTitle(T("plan.events")).padding(.bottom, 4)
                ForEach(list) { event in
                    ArrowRow(text: event.title, detail: EventText.line(event, store: store)) { editEvent = event }
                        .rowRule()
                }
            }
            .padding(.top, 24)
            .padding(.bottom, 8)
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

/// Sichtbare Höhe von „Heute“ über der Menüleiste.
private struct TodayRoom: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = max(value, nextValue()) }
}

/// Die Tauschanfrage, die auf „Heute“ mit ihren Knöpfen steht: die eben beantwortete, sonst die nächste offene an mich. Eigene Anfragen
/// beantwortet der andere Elternteil; sie bleiben eine Zeile unter „Noch offen“.
enum TodayRequest: Equatable {
    case open(SwapRequest)
    case answered(SwapRequest)

    /// `pending` ist nach Tag sortiert. Nach „Rückgängig“ ist die beantwortete Anfrage wieder offen.
    static func pick(_ swaps: [SwapRequest], pending: [SwapRequest], answered: UUID?) -> TodayRequest? {
        if let answered, let swap = swaps.first(where: { $0.id == answered }), swap.response != .pending { return .answered(swap) }
        return pending.first { $0.requestedBy == .other }.map { TodayRequest.open($0) }
    }

    var openID: UUID? {
        if case .open(let swap) = self { return swap.id }
        return nil
    }
}

/// Was auf eine Antwort oder Angabe von mir wartet.
struct OpenItem: Identifiable {
    let id: String
    let text: String
    var detail: String?
    /// Bei einer Anfrage: der Tag, der dafür zurückkommt.
    var back: String?
    var mark: HouseMark?
    /// Reiter, in dem man es erledigt.
    let tab: String
    /// Tag, in dessen Blatt man antwortet.
    var day: CivilDay?

    @MainActor
    static func all(_ store: DataStore, hidden: UUID? = nil) -> [OpenItem] {
        var result: [OpenItem] = []
        for swap in store.pendingSwaps where swap.id != hidden {
            result.append(OpenItem(id: swap.id.uuidString, text: SwapText.wish(swap, other: store.name(.other)),
                                   detail: SwapText.summary(swap, other: store.name(.other)),
                                   back: SwapText.back(swap, other: store.name(.other)),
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
    /// Steht schon mit Knöpfen auf „Heute“.
    var hidden: UUID?
    let onOpenTab: (String) -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(OpenItem.all(store, hidden: hidden)) { item in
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
        var parts = [Fmt.daysBrief(event.range)]
        if let start = event.startMinutes { parts.append(Fmt.time(start)) }
        if event.isSeries { parts.append(event.repeatWeeks == 1 ? T("event.repeat.weekly") : T("event.repeat.biweekly")) }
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
            .interactiveDismissDisabled(loaded && (items != store.packItems || !newTitle.isEmpty))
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

extension PackItem {
    /// So viele Zeilen passen auf niedrigen Bildschirmen über eine Anfrage.
    static let lowLimit = 2

    /// Was noch fehlt zuerst, sonst in der eigenen Reihenfolge. Nur für die Anzeige, gespeichert bleibt die Liste, wie sie ist.
    static func openFirst(_ items: [PackItem], for day: CivilDay) -> [PackItem] {
        let open: [PackItem] = items.filter { !$0.isChecked(for: day) }
        let done: [PackItem] = items.filter { $0.isChecked(for: day) }
        return open + done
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
                            let id = existing.id
                            store.remove(T("undo.note")) { data in data.handoverNotes.removeAll { $0.id == id } }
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
            .interactiveDismissDisabled(hasInput)
            .onAppear(perform: load)
        }
    }

    private var hasInput: Bool {
        guard loaded else { return false }
        let late: Int = existing.map { min(max($0.minutesLate, 5), 240) } ?? 15
        return outcome != (existing?.outcome ?? .onTime) || text != (existing?.text ?? "")
            || (outcome == .late && existing?.outcome == .late && minutesLate != late)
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
