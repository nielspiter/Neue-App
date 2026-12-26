import SwiftUI
import PhotoCore

/// Start „Monat“: die große Zahl, was pro Tag noch geht, und die Restlinie. Darunter, was bald abgebucht wird und was zuletzt war,
/// oder, wenn ein Tag der Linie gewählt ist, was an ihm war.
struct MonthView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.mrActions) private var actions
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(MRPrivacy.hideKey) private var hideAmounts = false
    @State private var showCalc = false
    /// Tag der Linie unter dem Finger; `nil` = heute.
    @State private var picked: Int?
    @State private var askIncome = false

    init() {
        #if DEBUG
        // Bildschirmfotos: Rechnung aufgeklappt, anderer Tag gewählt.
        let values = UserDefaults.standard
        _showCalc = State(initialValue: values.bool(forKey: "shotCalc"))
        _picked = State(initialValue: values.object(forKey: "shotPick") == nil ? nil : values.integer(forKey: "shotPick"))
        #endif
    }

    private var large: Bool { typeSize.isAccessibilitySize }
    private var chartHeight: CGFloat { large ? 112 : 176 }

    var body: some View {
        let month = store.currentMonth
        let summary = store.summary(month)
        let ramp = store.ramp(month)
        let comings: [Int: [FixedDue]] = summary.income > 0 ? upcoming(ramp, month) : [:]
        let index: Int? = summary.income > 0 ? picked.flatMap { ramp.value($0) == nil ? nil : $0 } : nil
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header(month).padding(.horizontal, MRGrid.margin)
                Group {
                    if summary.income > 0 { rest(summary, ramp, month, index, comings) } else { spentOnly(summary, month) }
                }
                .padding(.top, 12)
                below(month, ramp, index, comings).padding(.horizontal, MRGrid.margin)
            }
            .padding(.top, MRGrid.top)
            .padding(.bottom, 16)
        }
        .mrScreen()
        .onChange(of: Calendar.current.startOfDay(for: store.today)) { _, _ in picked = nil }
        // Neu gebucht, aber nicht an dem gewählten Tag: zurück zu heute, sonst wäre von der Buchung nichts zu sehen.
        .onChange(of: store.entries.count) { old, new in
            guard new > old, let index = picked else { return }
            #if DEBUG
            // Bildschirmfotos: Die Beispieldaten kommen erst nach dem gewählten Tag dazu.
            if UserDefaults.standard.object(forKey: "shotPick") != nil { return }
            #endif
            if !store.entries.suffix(new - old).allSatisfy({ ramp.slot(of: $0.date) == index }) { picked = nil }
        }
        .sheet(isPresented: $askIncome) {
            MonthValuesSheet(startDay: store.monthStartDay, income: store.monthlyIncome, focusIncome: true)
        }
    }

    // MARK: Kopf

    /// „Dezember“, bei eigenem Monatsbeginn „25. Nov. – 24. Dez.“.
    private func header(_ month: BudgetMonth) -> some View {
        MRHead {
            MRTitle(store.monthStartDay == 1 ? month.start.monthName.capitalizedFirst : month.rangeText, icons: 2)
        } icons: {
            MRHeadButton(glyph: hideAmounts ? .eyeOff : .eye, label: T(hideAmounts ? "privacy.show" : "privacy.hide"), id: "hide") { hideAmounts.toggle() }
            MRHeadButton(glyph: .person, label: T("profile.title"), id: "profile") { actions.profile() }
        }
    }

    // MARK: Was übrig ist

    private func rest(_ s: MonthSummary, _ ramp: MonthRamp, _ month: BudgetMonth, _ index: Int?, _ comings: [Int: [FixedDue]]) -> some View {
        let value = index.flatMap { ramp.value($0) } ?? s.rest
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                caption(s, ramp, month, index)
                BigAmount(value, currency: store.currency)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(label(s, ramp, month, index, spoken: true) + ": " + value.balance(store.currency))
                if let index {
                    dayLine(index, s, ramp, month, comings).mrSentenceLine().padding(.top, 2)
                } else if s.rest < 0 {
                    negative(s)
                } else {
                    perDay(s).padding(.top, large ? -3 : 2).padding(.bottom, large ? 6 : 0)
                }
                if showCalc && index == nil { calculation(s, month).padding(.top, 8) }
            }
            .padding(.horizontal, MRGrid.margin)
            // Die Tippfläche von „Töpfe ansehen“ liegt über dem Rand der Linie.
            .zIndex(1)
            // Die Linie läuft über die ganze Breite.
            RampView(ramp: ramp, picked: $picked, marks: Set(comings.keys), zeroText: Decimal(0).shown(store.currency),
                     valueText: { dayText($0, ramp, comings) })
                .frame(height: chartHeight)
                .padding(.top, s.rest < 0 && index == nil ? 0 : 8)
            RampAxis(ramp: ramp, picked: index).padding(.top, 6)
            if s.rest < 0 {
                Text(T("month.negative")).mr(.link).foregroundStyle(MR.sub).mrWrap()
                    .padding(.horizontal, MRGrid.margin)
                    .padding(.top, 12)
            }
        }
    }

    private func label(_ s: MonthSummary, _ ramp: MonthRamp, _ month: BudgetMonth, _ index: Int?, spoken: Bool = false) -> String {
        if let index, let day = ramp.day(index) {
            return T(index > ramp.todayIndex ? "month.planOn" : "month.restOn", spoken ? day.dayAndMonthName : day.dayShort)
        }
        if s.rest < 0 { return T("month.minus") }
        return T("month.until", spoken ? month.lastDay.dayAndMonthName : month.lastDay.dayShort)
    }

    /// „Übrig bis 31. Dez.“ und rechts „So gerechnet“, bei einem anderen Tag „Zurück zu heute“; bei großer Schrift darunter.
    private func caption(_ s: MonthSummary, _ ramp: MonthRamp, _ month: BudgetMonth, _ index: Int?) -> some View {
        let text = Text(label(s, ramp, month, index)).mr(.text).foregroundStyle(MR.sub).accessibilityHidden(true)
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 0) {
                text.lineLimit(1).fixedSize()
                Spacer(minLength: 8)
                if index == nil { how } else { back }
            }
            VStack(alignment: .leading, spacing: 0) {
                text.mrWrap()
                if index == nil { how } else { back }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var how: some View {
        Button {
            showCalc.toggle()
        } label: {
            MRValue(text: T("month.how"), type: .link, turned: showCalc).lineLimit(1).fixedSize().mrTap(12, 8)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(T("month.how"))
        .accessibilityValue(T(showCalc ? "a11y.expanded" : "a11y.collapsed"))
        .accessibilityHint(T("month.calc.hint"))
        .accessibilityIdentifier("how")
    }

    private var back: some View {
        Button {
            picked = nil
            Haptics.tick()
        } label: { MRInlineLink(T("month.back")) }
            .buttonStyle(.plain)
            .accessibilityIdentifier("backToToday")
    }

    /// „109,29 € pro Tag, noch 8 Tage“; am letzten Tag wird die große Zahl nicht wiederholt.
    private func perDay(_ s: MonthSummary) -> some View {
        let words = MRType.text.font(typeSize)
        let line: Text
        let spoken: String
        if s.daysLeft == 1 {
            spoken = T("month.lastDay")
            line = Text(spoken).font(words).foregroundStyle(MR.ink)
        } else {
            let shown = s.perDay.shown(store.currency), rest = " " + T("month.perDayDays", s.daysLeft)
            let amount = MRPrivacy.hidden ? MRInline.mask(words: .text, amount: .perDay, typeSize)
                : Text(shown).font(MRType.perDay.font(typeSize)).tracking(-0.25)
            spoken = shown + rest
            line = amount.foregroundStyle(MR.ac) + Text(verbatim: rest).font(words).foregroundStyle(MR.ink)
        }
        return line.lineSpacing(large ? 5 : 0).mrWrap().accessibilityLabel(spoken).mrSentenceLine()
    }

    /// Unter dem Stand eines gewählten Tages: was an ihm war. Bei einem kommenden, was noch abgebucht wird, sonst womit gerechnet ist.
    private func dayLine(_ index: Int, _ s: MonthSummary, _ ramp: MonthRamp, _ month: BudgetMonth, _ comings: [Int: [FixedDue]]) -> some View {
        let text: String
        if index > ramp.todayIndex {
            text = comings[index - ramp.todayIndex - 1].map(comingText) ?? T("month.atPerDay", s.perDay.shown(store.currency))
        } else {
            let before = index == 0 ? ramp.start : ramp.rest[index - 1]
            let change = ramp.rest[index] - before
            // Heben sich Ausgaben und Einnahmen auf, war trotzdem etwas.
            text = change == 0 && store.entries(at: index, of: ramp, in: month).isEmpty ? T("month.dayNothing")
                : T(change < 0 ? "month.daySpent" : "month.dayEarned", abs(change).shown(store.currency))
        }
        return Text(text).mr(.text).foregroundStyle(MR.ink).mrWrap()
    }

    /// „Handyvertrag 15,00 €, schon abgezogen“
    private func comingText(_ dues: [FixedDue]) -> String {
        dues.map { $0.cost.name + " " + $0.amount.shown(store.currency) }.joined(separator: ", ") + ", " + T("month.deducted")
    }

    /// Was noch abgebucht wird, nach offenem Punkt der Linie; Punkt 0 ist heute.
    private func upcoming(_ ramp: MonthRamp, _ month: BudgetMonth) -> [Int: [FixedDue]] {
        let calendar = Calendar.current
        return Dictionary(grouping: store.fixedDues(month).filter { !$0.booked }) { due in
            (ramp.days.firstIndex { calendar.isDate($0, inSameDayAs: due.due) } ?? -1) - ramp.todayIndex
        }
        .filter { $0.key >= 0 && $0.key < ramp.stepsAhead }
    }

    /// Im Minus: wie lange noch, was bis null fehlt, und der nächste Schritt.
    private func negative(_ s: MonthSummary) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(Self.minusText(s, store.currency)).mr(.text).foregroundStyle(MR.ink).mrWrap().padding(.top, 6)
            Button { actions.show(.pots) } label: { MRLink(T("month.showPots"), type: .link) }
                .buttonStyle(.plain)
                .accessibilityIdentifier("showPots")
                .padding(.top, -6)
                .padding(.bottom, -8)
        }
    }

    /// „Noch 8 Tage. Für null fehlen 285,68 €.“
    static func minusText(_ s: MonthSummary, _ currency: String) -> String {
        let missing = (-s.rest).shown(currency)
        return s.daysLeft == 1 ? T("month.minusLast", missing) : T("month.minusDays", s.daysLeft, missing)
    }

    private func calculation(_ s: MonthSummary, _ month: BudgetMonth) -> some View {
        let hasOpen = store.fixedDues(month).contains { !$0.booked }
        return VStack(spacing: 0) {
            sum(T("calc.income"), s.income.shown(store.currency))
            sum(T(hasOpen ? "calc.fixedAll" : "calc.fixed"), (-s.fixed).balance(store.currency))
            sum(T("calc.spent"), (-s.spent).balance(store.currency))
        }
    }

    private func sum(_ title: String, _ value: String) -> some View {
        VStack(spacing: 0) {
            MRRule()
            MRRow(padding: 9, largePadding: 9) {
                Text(title).mr(.link).foregroundStyle(MR.sub).mrWrap()
            } value: {
                Text(value).mr(.amount).foregroundStyle(MR.ink).lineLimit(1).fixedSize()
            }
        }
        .accessibilityElement(children: .combine)
    }

    /// Ohne Einkommen gibt es keinen Rest: ehrlich nur, was ausgegeben wurde, und der Weg zum Eintragen.
    private func spentOnly(_ s: MonthSummary, _ month: BudgetMonth) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                Text(T("calc.spent")).mr(.text).foregroundStyle(MR.sub)
                BigAmount(s.spent + s.fixed, currency: store.currency)
                Text(T("month.noIncome")).mr(.text).foregroundStyle(MR.ink).mrWrap()
                    .frame(maxWidth: large ? CGFloat.infinity : 330, alignment: .leading)
                    .padding(.top, 4)
            }
            .padding(.horizontal, MRGrid.margin)
            RampPlan().frame(height: large ? 112 : MRGrid.isSmall ? 110 : 176).padding(.top, 16)
            RampAxis(first: month.start.dayShort, today: "", last: month.lastDay.dayShort) { _ in 0 }.padding(.top, 6)
            Button { askIncome = true } label: { Text(T("month.addIncome")) }
                .buttonStyle(MRButtonStyle())
                .accessibilityIdentifier("addIncome")
                .padding(.horizontal, MRGrid.margin)
                .padding(.top, 16)
        }
    }

    private func dayText(_ index: Int, _ ramp: MonthRamp, _ comings: [Int: [FixedDue]]) -> String {
        guard let day = ramp.day(index), let value = ramp.value(index) else { return "" }
        let amount = value.balance(store.currency)
        guard index > ramp.todayIndex else { return day.dayAndMonthName + ": " + amount }
        return [T("month.planOn", day.dayAndMonthName) + ": " + amount, comings[index - ramp.todayIndex - 1].map(comingText)]
            .compactMap { $0 }.joined(separator: ", ")
    }

    // MARK: Ein gewählter Tag

    /// Ist ein Tag gewählt, steht hier, was an ihm war. „Demnächst“ und „Zuletzt“ behalten darunter unsichtbar ihren Platz: Die Seite wird
    /// nicht kürzer, und unter dem Finger springt nichts.
    private func below(_ month: BudgetMonth, _ ramp: MonthRamp, _ index: Int?, _ comings: [Int: [FixedDue]]) -> some View {
        ZStack(alignment: .topLeading) {
            lists(month, marked: Set(comings.values.joined().map(\.id)))
                .opacity(index == nil ? 1 : 0)
                .allowsHitTesting(index == nil)
                .accessibilityHidden(index != nil)
            if let index, let day = ramp.day(index) { dayList(day, index, ramp, month, comings).padding(.top, 24) }
        }
    }

    /// Bis heute die Buchungen des Tages, danach seine offenen Fixkosten.
    private func dayList(_ day: Date, _ index: Int, _ ramp: MonthRamp, _ month: BudgetMonth, _ comings: [Int: [FixedDue]]) -> some View {
        let isAhead = index > ramp.todayIndex
        let dues = isAhead ? comings[index - ramp.todayIndex - 1] ?? [] : []
        let entries = isAhead ? [] : store.entries(at: index, of: ramp, in: month)
        return VStack(alignment: .leading, spacing: 0) {
            MRSectionHead(title: day.day(store.today)).padding(.bottom, 4)
            if dues.isEmpty && entries.isEmpty {
                let none = isAhead ? "month.dayNoDue" : store.hasFixed(on: day, in: month) ? "month.dayFixed" : "month.dayNone"
                Text(T(none)).mr(.link).foregroundStyle(MR.sub).mrWrap().padding(.top, 4)
            }
            ForEach(dues) { due in dueRow(due, detail: due.cost.category.title) }
            ForEach(entries) { entry in
                entryRow(entry, detail: Calendar.current.isDate(entry.date, inSameDayAs: day) ? entry.category.title : entry.date.near(store.today))
            }
        }
    }

    // MARK: Demnächst und Zuletzt

    /// `marked` sind die Abbuchungen, für die auf der Linie ein gefüllter Punkt sitzt.
    private func lists(_ month: BudgetMonth, marked: Set<String>) -> some View {
        let today = Calendar.current.startOfDay(for: store.today)
        let next = Array(store.fixedDues(month).filter { !$0.booked && $0.due >= today }.prefix(3))
        let last = Array(store.entries(in: month).filter { $0.source != .fixed }.prefix(4))
        return VStack(alignment: .leading, spacing: 0) {
            if !next.isEmpty { coming(next, marked: marked).padding(.top, 24) }
            recent(last).padding(.top, next.isEmpty ? 24 : 16)
        }
    }

    /// „schon abgezogen“ steht nur da, wo oben ein Rest steht: Ohne Einnahmen gibt es nichts, wovon abgezogen wird.
    private func coming(_ list: [FixedDue], marked: Set<String>) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            MRSectionHead(title: T("month.fixedComing"), note: store.summary().income > 0 ? T("month.deducted") : nil) {
                Button { actions.show(.fixed) } label: { MRInlineLink(T("month.all")) }
                    .buttonStyle(.plain)
                    .accessibilityLabel(T("month.all.fixed"))
            }
            .padding(.bottom, 4)
            ForEach(list) { due in dueRow(due, detail: due.due.near(store.today), marked: marked.contains(due.id)) }
        }
    }

    private func dueRow(_ due: FixedDue, detail: String, marked: Bool = false) -> some View {
        Button { actions.show(.fixed) } label: {
            BookingRow(title: due.cost.name, detail: detail, amount: due.amount.shown(store.currency), marked: marked)
        }
        .buttonStyle(.plain)
    }

    private func entryRow(_ entry: Entry, detail: String) -> some View {
        Button { actions.edit(entry) } label: {
            BookingRow(title: store.title(of: entry), detail: detail,
                       amount: entry.amount.signedShown(store.currency, income: entry.isIncome), income: entry.isIncome)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func recent(_ list: [Entry]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            if list.isEmpty {
                MRSectionHead(title: T("month.recent"))
                Text(T("month.recentNone")).mr(.link).foregroundStyle(MR.sub).mrWrap().padding(.top, 8)
            } else {
                MRSectionHead(title: T("month.recent")) {
                    Button { actions.show(.bookings) } label: { MRInlineLink(T("month.all")) }
                        .buttonStyle(.plain)
                        .accessibilityLabel(T("month.all.bookings"))
                }
                .padding(.bottom, 4)
            }
            ForEach(list) { entry in entryRow(entry, detail: entry.date.near(store.today)) }
        }
    }
}
