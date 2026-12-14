import SwiftUI
import PhotoCore

/// Start: bei wem die Kinder heute sind (groß), nächste Übergabe, Pendel-Leiste, Anteils-Waage, offene Punkte.
struct TodayView: View {
    @Environment(CoreServices.self) private var core
    @Environment(DataStore.self) private var store
    let onScan: () -> Void
    let onOpenTab: (String) -> Void
    @State private var noteFor: CivilDay?

    private var today: CivilDay { .today }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    if let calculator = store.calculator {
                        hero(calculator)
                        nextChangeover(calculator)
                        VStack(alignment: .leading, spacing: 8) {
                            FieldLabel(T("today.bar"))
                            PendelBar(calculator: calculator, start: today)
                        }
                        VStack(alignment: .leading, spacing: 8) {
                            FieldLabel(T("today.scale", Fmt.monthYear(today)))
                            ShareScale(share: calculator.share(year: today.year, month: today.month), names: store.names)
                        }
                    } else {
                        noPlan
                    }
                    openItems
                    Button(action: onScan) {
                        Label(T("today.photo"), systemImage: "doc.text.viewfinder")
                    }
                    .buttonStyle(BlockButtonStyle())
                    Text(T("today.photo.note"))
                        .font(Style.text(.footnote))
                        .foregroundStyle(Style.mute)
                }
                .padding(16)
            }
            .timecardBackground()
            .navigationTitle(T("tab.today"))
            .sheet(item: $noteFor) { day in
                HandoverNoteSheet(day: day)
            }
        }
    }

    // MARK: Teile

    private func hero(_ calculator: PlanCalculator) -> some View {
        let role = calculator.caretaker(on: today)
        let names = store.data.children.map(\.name)
        let who = names.isEmpty ? T("today.kids") : ListFormatter.localizedString(byJoining: names)
        return VStack(alignment: .leading, spacing: 6) {
            Text(Fmt.day(today))
                .font(Style.number(.subheadline, weight: .regular))
                .foregroundStyle(Style.onHome.opacity(0.9))
            Text(T("today.with", who))
                .font(Style.text(.title3, weight: .semibold))
                .foregroundStyle(Style.onHome)
            Text(T("at.\(role.rawValue)", store.name(role)))
                .font(Style.hero)
                .foregroundStyle(Style.onHome)
                .minimumScaleFactor(0.7)
            if calculator.plan.isNest {
                Text(T("today.nest"))
                    .font(Style.text(.footnote, weight: .semibold))
                    .foregroundStyle(Style.onHome)
            }
        }
        .padding(18)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Style.home(role), in: RoundedRectangle(cornerRadius: Style.radius))
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private func nextChangeover(_ calculator: PlanCalculator) -> some View {
        let now = Calendar.current.dateComponents([.hour, .minute], from: Date())
        let minutes = (now.hour ?? 0) * 60 + (now.minute ?? 0)
        if let next = calculator.nextChangeover(after: today, nowMinutes: minutes) {
            VStack(alignment: .leading, spacing: 6) {
                FieldLabel(T("today.next"))
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    Text(Fmt.time(next.minutes))
                        .font(Style.number(.title, weight: .bold))
                        .foregroundStyle(Style.ink)
                    Text(Fmt.dayShort(next.day))
                        .font(Style.text(.title3, weight: .semibold))
                        .foregroundStyle(Style.ink)
                }
                Text(T("today.next.detail", store.name(next.from), store.name(next.to)))
                    .font(Style.text(.body))
                    .foregroundStyle(Style.ink)
                if !calculator.plan.handoverPlace.isEmpty {
                    Label(calculator.plan.handoverPlace, systemImage: "mappin")
                        .font(Style.text(.subheadline))
                        .foregroundStyle(Style.mute)
                }
                if let last = calculator.changeovers(in: DayRange(today.adding(days: -14), today)).last,
                   !store.data.handoverNotes.contains(where: { $0.day == last.day }) {
                    Button(T("today.note.add", Fmt.dayShort(last.day))) { noteFor = last.day }
                        .font(Style.text(.subheadline, weight: .semibold))
                        .frame(minHeight: 44)
                }
            }
            .ticket()
        }
    }

    private var noPlan: some View {
        VStack(alignment: .leading, spacing: 10) {
            FieldLabel(T("today.noplan.label"))
            Text(T("today.noplan.title")).font(Style.head(.title2)).foregroundStyle(Style.ink)
            Text(T("today.noplan.text")).font(Style.text(.body)).foregroundStyle(Style.mute)
            Button(T("today.noplan.button")) { onOpenTab("plan") }
                .buttonStyle(BlockButtonStyle())
        }
        .ticket()
    }

    @ViewBuilder
    private var openItems: some View {
        let swaps = store.pendingSwaps.filter { $0.day >= today }
        let expenses = core.purchases.hasAccess ? store.openExpenses : []
        let events = store.data.events.filter { $0.day >= today && $0.day <= today.adding(days: 14) }
            .sorted { $0.day < $1.day }
        if !swaps.isEmpty || !expenses.isEmpty || !events.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                FieldLabel(T("today.open"))
                ForEach(swaps) { swap in
                    Button { onOpenTab("plan") } label: {
                        openRow(symbol: "arrow.left.arrow.right",
                                text: T("today.open.swap", Fmt.dayShort(swap.day), T("at.\(swap.newCaretaker.rawValue)", store.name(swap.newCaretaker))),
                                stamp: T("swap.pending"))
                    }
                    .buttonStyle(.plain)
                }
                if !expenses.isEmpty {
                    Button { onOpenTab("expenses") } label: {
                        openRow(symbol: "eurosign",
                                text: T("today.open.expenses", "\(expenses.count)", Fmt.balance(store.balance, names: store.names)),
                                stamp: T("status.open"))
                    }
                    .buttonStyle(.plain)
                }
                ForEach(events) { event in
                    openRow(symbol: "calendar",
                            text: "\(Fmt.dayShort(event.day))\(event.startMinutes.map { " · " + Fmt.time($0) } ?? "") · \(event.title)",
                            stamp: nil)
                }
            }
            .ticket(punched: false)
        }
    }

    private func openRow(symbol: String, text: String, stamp: String?) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Image(systemName: symbol)
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Style.ink)
                .frame(width: 20)
                .accessibilityHidden(true)
            Text(text)
                .font(Style.text(.body))
                .foregroundStyle(Style.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            if let stamp { Stamp(text: stamp, color: Style.warning) }
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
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
