import SwiftUI
import PhotoCore

/// Termin eingeben auf vier Wegen, mit Sofort-Ergebnis („23+4 · 24. SSW · Termin 14. April 2027“).
/// Gleiches Formular beim Start und im Profil.
struct DueDateForm: View {
    @Binding var result: Date?
    @State private var way: DueInput.Way
    @State private var due: Date
    @State private var period: Date
    @State private var cycle = 28
    @State private var week: Int
    @State private var day: Int
    @State private var transfer: Date
    @State private var embryoDay = 5
    /// Erst nach einer Eingabe gibt es ein Ergebnis: Die App schlägt nie von sich aus eine Woche vor.
    @State private var touched: Bool

    init(result: Binding<Date?>, current: Date?) {
        _result = result
        let calendar = CalendarDay.calendar
        let today = calendar.startOfDay(for: .now)
        let known = current.map { Pregnancy.progress(due: $0) }
        let shot = UserDefaults.standard.string(forKey: "shotDueWay").flatMap(DueInput.Way.init(rawValue:))
        _way = State(initialValue: shot ?? .dueDate)
        _due = State(initialValue: current ?? calendar.date(byAdding: .day, value: 200, to: today) ?? today)
        _period = State(initialValue: calendar.date(byAdding: .day, value: -35, to: today) ?? today)
        _week = State(initialValue: known?.week ?? 8)
        _day = State(initialValue: known?.day ?? 0)
        _transfer = State(initialValue: calendar.date(byAdding: .day, value: -14, to: today) ?? today)
        _touched = State(initialValue: current != nil || shot != nil)
    }

    private var input: DueInput {
        switch way {
        case .dueDate: return .dueDate(due)
        case .lastPeriod: return .lastPeriod(period, cycle: cycle)
        case .week: return .week(week, day)
        case .transfer: return .transfer(transfer, embryoDay: embryoDay)
        }
    }

    private var computed: Date? { touched ? input.due() : nil }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            PassGroup {
                ForEach(DueInput.Way.allCases) { item in
                    Button { choose(item) } label: {
                        HStack {
                            Text(T("due.way.\(item.rawValue)")).font(Pass.body(17)).foregroundStyle(Pass.ink)
                                .multilineTextAlignment(.leading)
                            Spacer(minLength: 8)
                            Image(systemName: "checkmark").font(.system(size: 16, weight: .semibold)).foregroundStyle(Pass.ink)
                                .opacity(way == item ? 1 : 0)
                        }
                        .frame(minHeight: 50)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(way == item ? .isSelected : [])
                    if item != DueInput.Way.allCases.last { PassRule() }
                }
            }
            PassGroup { fields.padding(.vertical, 10) }
            answer
        }
        .onChange(of: computed, initial: true) { _, date in
            result = date.flatMap { DueInput.isPlausible(due: $0) ? $0 : nil }
        }
    }

    @ViewBuilder
    private var fields: some View {
        switch way {
        case .dueDate:
            DatePicker(T("due.field.due"), selection: tracked($due), in: range(-20, 280), displayedComponents: .date).environment(\.calendar, CalendarDay.calendar)
            confirm
        case .lastPeriod:
            DatePicker(T("due.field.period"), selection: tracked($period), in: range(-300, 0), displayedComponents: .date).environment(\.calendar, CalendarDay.calendar)
            Stepper(T("due.field.cycle", cycle), value: tracked($cycle), in: 21...45)
            confirm
        case .week:
            Stepper(T("due.field.week", week), value: tracked($week), in: 1...42)
            Stepper(T("due.field.day", day), value: tracked($day), in: 0...6)
            Text(T("due.week.hint", week, week + 1)).font(Pass.caption).foregroundStyle(Pass.mute)
            confirm
        case .transfer:
            DatePicker(T("due.field.transfer"), selection: tracked($transfer), in: range(-285, 0), displayedComponents: .date).environment(\.calendar, CalendarDay.calendar)
            Stepper(T("due.field.embryo", embryoDay), value: tracked($embryoDay), in: 2...6)
            confirm
        }
    }

    /// Passt der vorgeschlagene Wert zufällig schon, reicht ein Tipp.
    @ViewBuilder
    private var confirm: some View {
        if !touched {
            Button(T("due.use")) { touched = true }.buttonStyle(PassLinkStyle())
        }
    }

    @ViewBuilder
    private var answer: some View {
        if let computed {
            if DueInput.isPlausible(due: computed) {
                let progress = Pregnancy.progress(due: computed)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(progress.week)+\(progress.day)").font(Pass.number(56)).foregroundStyle(Pass.ink)
                    Text(T("due.result.ssw", progress.week + 1)).font(Pass.body(16, bold: true)).foregroundStyle(Pass.ink)
                    Text(T("due.result.date", computed.formatted(Date.FormatStyle(date: .long, time: .omitted, locale: AppLanguage.locale).gregorian)))
                        .font(Pass.body(16)).foregroundStyle(Pass.mute)
                }
                .accessibilityElement(children: .combine)
            } else {
                Text(T("due.implausible")).font(Pass.body(16)).foregroundStyle(Pass.ink)
            }
        }
    }

    /// Der Wechsel des Weges allein ist noch keine Eingabe.
    private func choose(_ item: DueInput.Way) {
        guard item != way else { return }
        way = item
        touched = false
    }

    private func tracked<Value>(_ binding: Binding<Value>) -> Binding<Value> {
        Binding(get: { binding.wrappedValue }, set: { binding.wrappedValue = $0; touched = true })
    }

    private func range(_ from: Int, _ to: Int) -> ClosedRange<Date> {
        let calendar = CalendarDay.calendar
        let today = calendar.startOfDay(for: .now)
        let start = calendar.date(byAdding: .day, value: from, to: today) ?? today
        let end = calendar.date(byAdding: .day, value: to, to: .now) ?? .now
        return start...max(start, end)
    }
}

/// Zweite Seite beim Start. Überspringen ist erlaubt; ein schon eingetragener Termin bleibt dann, wie er ist.
struct DueDateSetupPage: View {
    let onDone: () -> Void
    @State private var result: Date?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(T("home.nodue.title")).font(Pass.head(30, relativeTo: .largeTitle)).foregroundStyle(Pass.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("due.sub")).font(Pass.body(16)).foregroundStyle(Pass.mute)
                }
                DueDateForm(result: $result, current: Pregnancy.storedDue)
            }
            .padding(20)
        }
        .background(Pass.background.ignoresSafeArea())
        .coversStatusBar()
        .safeAreaInset(edge: .bottom) {
            VStack(spacing: 4) {
                Button(T("due.save")) {
                    if let result { PregnancyPhase.start(due: result) }
                    onDone()
                }
                .buttonStyle(PassButtonStyle())
                .disabled(result == nil)
                Button(T("due.later"), action: onDone).buttonStyle(PassLinkStyle())
            }
            .padding(.horizontal, 20).padding(.top, 10)
            .background(Pass.background)
        }
    }
}

/// Termin ändern (Profil, Heute, Woche).
struct DueDateSheet: View {
    @Environment(\.dismiss) private var dismiss
    @State private var result: Date?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    DueDateForm(result: $result, current: Pregnancy.storedDue)
                    Text(T("profile.due.footer")).font(Pass.caption).foregroundStyle(Pass.mute)
                }
                .padding(20)
            }
                .passBackground()
                // Ein geänderter Termin geht nicht durch Wegwischen verloren.
                .interactiveDismissDisabled(result != nil)
                .navigationTitle(T("home.editdue"))
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button(T("common.cancel")) { dismiss() } }
                    ToolbarItem(placement: .confirmationAction) {
                        Button(T("common.save")) {
                            if let result { PregnancyPhase.start(due: result) }
                            dismiss()
                        }
                        .disabled(result == nil)
                    }
                }
        }
    }
}
