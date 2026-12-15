import SwiftUI
import PhotoCore

/// Plan: Übersicht, Monatsansicht, Tausch und Ausnahmen, Ferien und Feiertage, Kalenderdatei.
struct PlanScreen: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    @State private var month: CivilDay = CivilDay.today.firstOfMonth
    @State private var showWizard = false
    @State private var showSwap = false
    @State private var showHoliday = false
    @State private var shareFile: SharedFile?
    @State private var showPlus = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if let calculator = store.calculator {
                        summary(calculator.plan)
                        MonthGrid(month: $month, calculator: calculator, state: store.data.state, names: store.names)
                        swaps
                        holidays
                        Button {
                            let changes = calculator.changeovers(in: DayRange(CivilDay.today, CivilDay.today.adding(days: 365)))
                            let text = CalendarExport.ics(changeovers: changes, names: store.names, place: calculator.plan.handoverPlace)
                            shareFile = CalendarExport.writeFile(text).map(SharedFile.init(url:))
                        } label: {
                            Label(T("plan.ics"), systemImage: "calendar.badge.plus")
                        }
                        .buttonStyle(LineButtonStyle())
                        Text(T("plan.ics.note")).font(Style.text(.footnote)).foregroundStyle(Style.mute)
                    } else {
                        VStack(alignment: .leading, spacing: 10) {
                            Text(T("plan.empty")).font(Style.head(.title3)).foregroundStyle(Style.ink)
                            Button(T("plan.create")) { showWizard = true }.buttonStyle(BlockButtonStyle())
                        }
                        .ticket()
                    }
                }
                .padding(16)
            }
            .timecardBackground()
            .navigationTitle(T("tab.plan"))
            .sheet(isPresented: $showWizard) { PlanWizard(onDone: {}) }
            .sheet(isPresented: $showSwap) { SwapSheet() }
            .sheet(isPresented: $showHoliday) { OwnHolidaySheet() }
            .sheet(item: $shareFile) { file in ShareSheet(items: [file.url]) }
            .plusPage(isPresented: $showPlus)
        }
    }

    private func summary(_ plan: CarePlan) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            FieldLabel(T("plan.current"))
            Text(T("model.\(plan.model.rawValue)")).font(Style.head(.title2)).foregroundStyle(Style.ink)
            Text(T("plan.summary", Fmt.day(plan.start), Fmt.time(plan.handoverMinutes)))
                .font(Style.text(.subheadline)).foregroundStyle(Style.mute)
            if !plan.handoverPlace.isEmpty {
                Label(plan.handoverPlace, systemImage: "mappin").font(Style.text(.subheadline)).foregroundStyle(Style.mute)
            }
            Button(T("plan.change")) { showWizard = true }
                .font(Style.text(.body, weight: .semibold))
                .frame(minHeight: 44)
        }
        .ticket()
    }

    // MARK: Tausch und Ausnahmen

    private var swaps: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                FieldLabel(T("plan.swaps"))
                Spacer()
                Button { showSwap = true } label: { Label(T("plan.swap.add"), systemImage: "plus") }
                    .font(Style.text(.subheadline, weight: .semibold))
                    .frame(minHeight: 44)
            }
            let list = store.data.swaps.sorted { $0.day > $1.day }
            if list.isEmpty {
                Text(T("plan.swaps.empty")).font(Style.text(.footnote)).foregroundStyle(Style.mute)
            }
            ForEach(list) { swap in
                SwapRow(swap: swap)
            }
        }
        .ticket(punched: false)
    }

    // MARK: Ferien und Feiertage

    @ViewBuilder
    private var holidays: some View {
        VStack(alignment: .leading, spacing: 10) {
            FieldLabel(T("plan.holidays"))
            let year = month.year
            let state = store.data.state
            let feasts = PublicHolidays.list(year: year, state: state).filter { $0.day.month == month.month }
            Text(state.map { T("plan.holidays.state", $0.officialName) } ?? T("plan.holidays.nostate"))
                .font(Style.text(.footnote)).foregroundStyle(Style.mute)
            ForEach(feasts, id: \.self) { feast in
                HStack {
                    Text(Fmt.dayShort(feast.day)).font(Style.number(.subheadline, weight: .regular))
                    Text(T("holiday.\(feast.key)")).font(Style.text(.subheadline))
                }
                .foregroundStyle(Style.ink)
            }
            if feasts.isEmpty {
                Text(T("plan.holidays.none", Fmt.monthYear(month))).font(Style.text(.footnote)).foregroundStyle(Style.mute)
            }
            Divider()
            if core.purchases.hasAccess {
                schoolHolidays
            } else {
                Text(T("plan.holidays.plus", Brand.plusName)).font(Style.text(.footnote)).foregroundStyle(Style.mute)
                Button(T("plus.open")) { showPlus = true }
                    .font(Style.text(.subheadline, weight: .semibold))
                    .frame(minHeight: 44)
            }
        }
        .ticket(punched: false)
    }

    @ViewBuilder
    private var schoolHolidays: some View {
        let split = Binding(
            get: { store.data.holidaySplit.enabled },
            set: { value in store.update { $0.holidaySplit.enabled = value } }
        )
        let firstHalf = Binding(
            get: { store.data.holidaySplit.firstHalfInEvenYears },
            set: { value in store.update { $0.holidaySplit.firstHalfInEvenYears = value } }
        )
        Toggle(T("plan.split"), isOn: split)
            .font(Style.text(.body))
        if store.data.holidaySplit.enabled {
            ParentPicker(title: T("plan.split.even"), role: firstHalf)
            Text(T("plan.split.hint")).font(Style.text(.footnote)).foregroundStyle(Style.mute)
        }
        let file = store.holidayFile
        if let state = store.data.state, let file, !file.periods(for: state).isEmpty {
            ForEach(file.periods(for: state), id: \.self) { period in
                if let range = period.range {
                    Text("\(T("vacation.\(period.kind)")): \(Fmt.dayNumeric(range.start)) – \(Fmt.dayNumeric(range.end))")
                        .font(Style.text(.subheadline)).foregroundStyle(Style.ink)
                }
            }
            Text(T("plan.school.source", file.source, file.asOf)).font(Style.text(.caption)).foregroundStyle(Style.mute)
        } else {
            Text(T("plan.school.missing")).font(Style.text(.footnote)).foregroundStyle(Style.mute)
        }
        ForEach(store.data.ownHolidays, id: \.self) { range in
            HStack {
                Text(T("plan.own.range", Fmt.dayNumeric(range.start), Fmt.dayNumeric(range.end)))
                    .font(Style.text(.subheadline)).foregroundStyle(Style.ink)
                Spacer()
                Button(role: .destructive) {
                    store.update { $0.ownHolidays.removeAll { $0 == range } }
                } label: {
                    Image(systemName: "trash")
                }
                .frame(minWidth: 44, minHeight: 44)
                .accessibilityLabel(T("common.delete"))
            }
        }
        Button { showHoliday = true } label: { Label(T("plan.own.add"), systemImage: "plus") }
            .font(Style.text(.subheadline, weight: .semibold))
            .frame(minHeight: 44)
    }
}

/// Datei zum Teilen über das Teilen-Menü.
struct SharedFile: Identifiable {
    let url: URL
    var id: String { url.absoluteString }
}

/// Monatsansicht: jeder Tag in der Farbe des Zuhauses, Feiertage und Tausch markiert.
struct MonthGrid: View {
    @Binding var month: CivilDay
    let calculator: PlanCalculator
    let state: GermanState?
    let names: ParentNames

    var body: some View {
        let first = month.firstOfMonth
        let leading = first.isoWeekday - 1
        let count = CivilDay.daysIn(month: first.month, year: first.year)
        let feasts = Set(PublicHolidays.list(year: first.year, state: state).map(\.day))
        let swapDays = Set(calculator.swaps.filter(\.isEffective).map(\.day))
        let share = calculator.share(year: first.year, month: first.month)
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Button { month = first.previousMonth } label: { Image(systemName: "chevron.left") }
                    .frame(minWidth: 44, minHeight: 44)
                    .accessibilityLabel(T("plan.month.prev"))
                Spacer()
                Text(Fmt.monthYear(first)).font(Style.head(.title3)).foregroundStyle(Style.ink)
                Spacer()
                Button { month = first.nextMonth } label: { Image(systemName: "chevron.right") }
                    .frame(minWidth: 44, minHeight: 44)
                    .accessibilityLabel(T("plan.month.next"))
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 3), count: 7), spacing: 3) {
                ForEach(0..<7, id: \.self) { index in
                    Text(Fmt.weekdayShort(CivilDay(2024, 1, 1).adding(days: index)))
                        .font(Style.text(.caption2, weight: .semibold))
                        .foregroundStyle(Style.mute)
                }
                ForEach(0..<(leading + count), id: \.self) { index in
                    if index < leading {
                        Color.clear.frame(height: 40)
                    } else {
                        let day = first.adding(days: index - leading)
                        cell(day, feast: feasts.contains(day), swapped: swapDays.contains(day))
                    }
                }
            }
            ShareScale(share: share, names: names)
            HStack(spacing: 14) {
                legend(.me, text: T("at.me", names(.me)))
                legend(.other, text: T("at.other", names(.other)))
            }
            Text(T("plan.month.marks")).font(Style.text(.caption)).foregroundStyle(Style.mute)
        }
        .ticket(punched: false)
    }

    private func cell(_ day: CivilDay, feast: Bool, swapped: Bool) -> some View {
        let role = calculator.caretaker(on: day)
        let isToday = day == CivilDay.today
        return VStack(spacing: 1) {
            Text("\(day.day)")
                .font(Style.number(.footnote, weight: isToday ? .heavy : .semibold))
            HStack(spacing: 2) {
                if feast { Circle().frame(width: 4, height: 4) }
                if swapped { Image(systemName: "arrow.left.arrow.right").font(.system(size: 7, weight: .bold)) }
            }
            .frame(height: 7)
        }
        .foregroundStyle(role == .me ? Style.onHomeAAction : Style.onHome)
        .frame(maxWidth: .infinity, minHeight: 40)
        .background(cellFill(role), in: RoundedRectangle(cornerRadius: 2))
        .overlay(alignment: .bottom) {
            // Ohne Farbe unterscheidbar: Tage beim anderen Elternteil mit Strich unten.
            if role == .other {
                Rectangle().fill(Style.onHome).frame(height: 2).padding(.horizontal, 8).padding(.bottom, 3)
            }
        }
        .overlay(RoundedRectangle(cornerRadius: 2).stroke(isToday ? Style.ink : Color.clear, lineWidth: 2))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(Fmt.day(day)), \(T("at.\(role.rawValue)", names(role)))")
    }

    /// Tageszelle: Koralle dunkel (Schrift lesbar) bei mir, Kobalt mit Strich beim anderen Elternteil.
    private func cellFill(_ role: ParentRole) -> Color { role == .me ? Style.homeAAction : Style.homeB }

    private func legend(_ role: ParentRole, text: String) -> some View {
        HStack(spacing: 6) {
            Rectangle().fill(cellFill(role)).frame(width: 14, height: 10)
                .overlay(alignment: .bottom) {
                    if role == .other { Rectangle().fill(Style.onHome).frame(height: 2).padding(.horizontal, 3).padding(.bottom, 1) }
                }
            Text(text).font(Style.text(.footnote)).foregroundStyle(Style.ink)
        }
    }
}

/// Zeile eines Tausch- oder Änderungswunsches mit Antwort der Gegenseite.
struct SwapRow: View {
    @Environment(DataStore.self) private var store
    let swap: SwapRequest

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(Fmt.dayShort(swap.day)).font(Style.number(.subheadline))
                Text(T("swap.to", T("at.\(swap.newCaretaker.rawValue)", store.name(swap.newCaretaker)))).font(Style.text(.subheadline))
                Spacer()
                Stamp(text: T("swap.\(swap.response.rawValue)"), color: color)
            }
            .foregroundStyle(Style.ink)
            Text(T("swap.by", store.name(swap.requestedBy))
                 + (swap.respondedOn.map { " · " + T("report.answered", Fmt.day($0)) } ?? "")
                 + (swap.note.isEmpty ? "" : " · " + swap.note))
                .font(Style.text(.footnote)).foregroundStyle(Style.mute)
            if swap.response == .pending {
                HStack(spacing: 8) {
                    Button(T("swap.accept")) { answer(.accepted) }.buttonStyle(LineButtonStyle())
                    Button(T("swap.decline")) { answer(.declined) }.buttonStyle(LineButtonStyle())
                }
            }
        }
        .padding(.vertical, 4)
        .contextMenu {
            Button(role: .destructive) {
                store.update { $0.swaps.removeAll { $0.id == swap.id } }
            } label: { Label(T("common.delete"), systemImage: "trash") }
        }
    }

    private var color: Color {
        switch swap.response {
        case .pending: return Style.warning
        case .accepted: return Style.homeB
        case .declined: return Style.mute
        }
    }

    private func answer(_ response: SwapResponse) {
        store.update { data in
            guard let index = data.swaps.firstIndex(where: { $0.id == swap.id }) else { return }
            data.swaps[index].response = response
            data.swaps[index].respondedOn = .today
        }
    }
}

/// Neuer Tausch- oder Änderungswunsch.
struct SwapSheet: View {
    @Environment(DataStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var day: CivilDay = .today
    @State private var newCaretaker: ParentRole = .other
    @State private var requestedBy: ParentRole = .me
    @State private var response: SwapResponse = .pending
    @State private var note = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    DayPicker(title: T("swap.day"), day: $day)
                    ParentPicker(title: T("swap.new"), role: $newCaretaker)
                    ParentPicker(title: T("swap.requested"), role: $requestedBy)
                    Picker(T("swap.answer"), selection: $response) {
                        ForEach(SwapResponse.allCases, id: \.self) { value in
                            Text(T("swap.\(value.rawValue)")).tag(value)
                        }
                    }
                    TextField(T("swap.note"), text: $note, axis: .vertical)
                } footer: {
                    Text(T("swap.footer"))
                }
            }
            .navigationTitle(T("plan.swap.add"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button(T("common.save")) {
                        let swap = SwapRequest(day: day, newCaretaker: newCaretaker, requestedBy: requestedBy, note: note,
                                               response: response, respondedOn: response == .pending ? nil : .today)
                        store.update { $0.swaps.append(swap) }
                        dismiss()
                    }
                }
            }
        }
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
