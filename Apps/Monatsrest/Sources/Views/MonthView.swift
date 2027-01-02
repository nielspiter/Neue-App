import SwiftUI
import PhotoCore

/// Start „Monat“: die große Zahl, was pro Tag noch geht, und die Restlinie. Darunter, was bald abgebucht wird und was zuletzt war,
/// oder, wenn ein Tag der Linie gewählt ist, was an ihm war.
struct MonthView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.mrActions) private var actions
    @Environment(\.dynamicTypeSize) private var typeSize
    @AppStorage(MRPrivacy.hideKey) private var hideAmounts = false
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue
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
    /// In der neuen Gestaltung auf dem kleinen iPhone niedriger: So stehen die Listen schon im ersten Bild.
    private func chartHeight(_ ramp: MonthRamp) -> CGFloat {
        // Über der Treppe steht noch eine Zeile; zusammen so hoch wie die Linie allein.
        if hasStairs(ramp) { return isTight ? 84 : 152 }
        return large ? 112 : isTight ? 96 : 176
    }
    private var listTop: CGFloat { isTight ? 14 : 24 }
    private var isTight: Bool { isBold && MRGrid.isSmall }

    /// Neue Gestaltung mit Treppe. Bei sehr großer Schrift, am letzten Tag, bei null und im Minus bleibt die bisherige Linie.
    /// „So gerechnet“ tauscht das Bild nicht aus, es fügt nur die Rechnung ein.
    private func hasStairs(_ ramp: MonthRamp) -> Bool {
        isBold && !large && StairGeometry.fits(ramp)
    }

    private var isBold: Bool { LookVariant.shown(lookRaw) == .bold }

    /// Betrag zu einem gewählten Tag, genau die Höhe, auf der die Kugel steht.
    private func value(_ index: Int, _ ramp: MonthRamp) -> Decimal? {
        hasStairs(ramp) ? StairGeometry.value(index, ramp) : ramp.value(index)
    }

    var body: some View {
        let month = store.currentMonth
        let summary = store.summary(month)
        let ramp = store.ramp(month)
        let comings: [Int: [FixedDue]] = summary.income > 0 ? upcoming(ramp, month) : [:]
        let index: Int? = summary.income > 0 ? selected(ramp) : nil
        let story = index.flatMap { DayStory.make($0, of: ramp, in: month, entries: store.entries, fixed: store.fixed) }
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                header(month).padding(.horizontal, MRGrid.margin)
                Group {
                    if summary.income > 0 { rest(summary, ramp, month, index, story, comings) } else if isBold {
                        MonthStartView(summary: summary, month: month, currency: store.currency) { askIncome = true }
                    } else { spentOnly(summary, month) }
                }
                .padding(.top, 12)
                // In der neuen Gestaltung sagt Schritt 3 schon, dass noch nichts gebucht ist.
                if !(isBold && summary.income <= 0 && store.isEmpty) {
                    below(month, ramp, index, story, comings).padding(.horizontal, MRGrid.margin)
                }
            }
            .padding(.top, MRGrid.top)
            .padding(.bottom, 16)
            .rowSpace()
        }
        .endsAtWholeRow()
        .mrScreen()
        .onChange(of: Calendar.app.startOfDay(for: store.today)) { _, _ in picked = nil }
        // Neu gebucht, aber nicht an dem gewählten Tag: zurück zu heute, sonst wäre von der Buchung nichts zu sehen.
        .onChange(of: store.entries.count) { old, new in
            guard new > old, let index = picked else { return }
            #if DEBUG
            // Bildschirmfotos: Die Beispieldaten kommen erst nach dem gewählten Tag dazu.
            if UserDefaults.standard.object(forKey: "shotPick") != nil { return }
            #endif
            if !DayStory.stays(index, after: Array(store.entries.suffix(new - old)), on: ramp, in: month) { picked = nil }
        }
        .sheet(isPresented: $askIncome) {
            MonthValuesSheet(startDay: store.monthStartDay, income: store.monthlyIncome, focusIncome: true)
        }
    }

    private func selected(_ ramp: MonthRamp) -> Int? {
        if hasStairs(ramp) { return StairGeometry.shown(picked, ramp) }
        return picked.flatMap { ramp.value($0) == nil ? nil : $0 }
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

    private func rest(_ s: MonthSummary, _ ramp: MonthRamp, _ month: BudgetMonth, _ index: Int?, _ story: DayStory?,
                      _ comings: [Int: [FixedDue]]) -> some View {
        let value = index.flatMap { self.value($0, ramp) } ?? s.rest
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                caption(s, ramp, month, index)
                BigAmount(value, currency: store.currency)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(label(s, ramp, month, index, spoken: true) + ": " + value.balance(store.currency))
                if let index, let story {
                    dayLine(index, story, s, ramp, comings).mrSentenceLine().padding(.top, 2)
                } else if s.rest < 0 {
                    negative(s)
                } else {
                    perDay(s).padding(.top, large ? -3 : 2).padding(.bottom, large ? 6 : 0)
                }
                if showCalc && hasStairs(ramp) {
                    // Behält beim Ziehen seinen Platz, sonst rutscht die Treppe unter dem Finger weg.
                    shortCalculation(s, month).padding(.top, 8)
                        .opacity(index == nil ? 1 : 0)
                        .accessibilityHidden(index != nil)
                } else if showCalc && index == nil {
                    calculation(s, month).padding(.top, 8)
                }
            }
            .padding(.horizontal, MRGrid.margin)
            // Die Tippfläche von „Töpfe ansehen“ liegt über dem Rand der Linie.
            .zIndex(1)
            if hasStairs(ramp) {
                StairTitle(lastDay: month.lastDay)
                    .padding(.horizontal, MRGrid.margin)
                    .padding(.top, isTight ? 4 : 8)
            }
            // Die Linie läuft über die ganze Breite.
            chart(s, ramp, index, comings)
                .modifier(ChartHeight(base: chartHeight(ramp), grows: hasStairs(ramp)))
                .padding(.top, hasStairs(ramp) ? 2 : s.rest < 0 && index == nil ? 0 : isTight ? 4 : 8)
            axis(ramp, index, comings).padding(.top, isTight ? 4 : 6)
            if s.rest < 0 {
                Text(T("month.negative")).mr(.link).foregroundStyle(MR.sub).mrWrap()
                    .padding(.horizontal, MRGrid.margin)
                    .padding(.top, 12)
            }
        }
    }

    @ViewBuilder
    private func chart(_ s: MonthSummary, _ ramp: MonthRamp, _ index: Int?, _ comings: [Int: [FixedDue]]) -> some View {
        let zero: String = Decimal(0).shown(store.currency)
        if hasStairs(ramp) {
            StairRampView(ramp: ramp, picked: $picked, marks: Set(comings.keys), startText: s.rest.shown(store.currency), zeroText: zero,
                          valueText: { dayText($0, ramp, comings) })
        } else {
            RampView(ramp: ramp, picked: $picked, marks: Set(comings.keys), zeroText: zero,
                     valueText: { dayText($0, ramp, comings) })
        }
    }

    @ViewBuilder
    private func axis(_ ramp: MonthRamp, _ index: Int?, _ comings: [Int: [FixedDue]]) -> some View {
        if hasStairs(ramp) {
            StairAxis(ramp: ramp, picked: index, zeroText: Decimal(0).shown(store.currency), marks: Set(comings.keys))
        } else {
            RampAxis(ramp: ramp, picked: index)
        }
    }

    private func label(_ s: MonthSummary, _ ramp: MonthRamp, _ month: BudgetMonth, _ index: Int?, spoken: Bool = false) -> String {
        if let index, let day = ramp.day(index) {
            return T(index > ramp.todayIndex ? planKey(ramp) : "month.restOn", spoken ? day.dayAndMonthName : day.dayShort)
        }
        if s.rest < 0 { return T("month.minus") }
        return T("month.until", spoken ? month.lastDay.dayAndMonthName : month.lastDay.dayShort)
    }

    /// Eine Stufe zeigt den Rest am Morgen ihres Tages, ein offener Punkt den an seinem Ende.
    private func planKey(_ ramp: MonthRamp) -> String { hasStairs(ramp) ? "month.planMorning" : "month.planOn" }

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
            picked = nil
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
    private func dayLine(_ index: Int, _ story: DayStory, _ s: MonthSummary, _ ramp: MonthRamp, _ comings: [Int: [FixedDue]]) -> some View {
        let text = story.isAhead
            ? comings[index - ramp.todayIndex - 1].map(comingText) ?? T("month.atPerDay", s.perDay.shown(store.currency))
            : story.headline { $0.shown(store.currency) }
        return Text(text).mr(.text).foregroundStyle(MR.ink).mrWrap()
    }

    /// „Handyvertrag 15,00 €, schon abgezogen“
    private func comingText(_ dues: [FixedDue]) -> String {
        dues.map { $0.cost.name + " " + $0.amount.shown(store.currency) }.joined(separator: ", ") + ", " + T("month.deducted")
    }

    /// Was noch abgebucht wird, nach offenem Punkt der Linie; Punkt 0 ist heute.
    private func upcoming(_ ramp: MonthRamp, _ month: BudgetMonth) -> [Int: [FixedDue]] {
        let days: Int = ramp.stepsAhead
        let calendar = Calendar.app
        return Dictionary(grouping: store.fixedDues(month).filter { !$0.booked }) { due in
            (ramp.days.firstIndex { calendar.isDate($0, inSameDayAs: due.due) } ?? -1) - ramp.todayIndex
        }
        .filter { $0.key >= 0 && $0.key < days }
    }

    /// Im Minus: wie lange noch, was bis null fehlt, und der nächste Schritt.
    private func negative(_ s: MonthSummary) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(Self.minusText(s, store.currency))
                .mr(.text).foregroundStyle(MR.ink).mrWrap().padding(.top, 6)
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

    /// Unter „So gerechnet“ über der Treppe: dieselben drei Posten nebeneinander, damit Treppe und Liste kaum tiefer rutschen.
    /// Passen die Beträge nicht nebeneinander, stehen sie untereinander.
    private func shortCalculation(_ s: MonthSummary, _ month: BudgetMonth) -> some View {
        let hasOpen: Bool = store.fixedDues(month).contains { !$0.booked }
        return ViewThatFits(in: .horizontal) {
            VStack(alignment: .leading, spacing: 8) {
                MRRule()
                HStack(alignment: .top, spacing: 12) {
                    part(T("calc.income"), s.income.shown(store.currency))
                    part(T(hasOpen ? "calc.fixedAll" : "calc.fixed"), (-s.fixed).balance(store.currency))
                    part(T("calc.spent"), (-s.spent).balance(store.currency))
                }
                MRRule()
            }
            calculation(s, month)
        }
    }

    private func part(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(value).mr(.amount).foregroundStyle(MR.ink).lineLimit(1).fixedSize()
            // Für die Frage, ob es passt, zählt nur der Betrag; der Name darf umbrechen.
            Text(title).mr(.note).foregroundStyle(MR.sub).mrWrap()
                .frame(idealWidth: 0, maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(title)
        .accessibilityValue(value)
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
        guard let day = ramp.day(index), let value = self.value(index, ramp) else { return "" }
        let amount = value.balance(store.currency)
        guard index > ramp.todayIndex else { return day.dayAndMonthName + ": " + amount }
        return [T(planKey(ramp), day.dayAndMonthName) + ": " + amount, comings[index - ramp.todayIndex - 1].map(comingText)]
            .compactMap { $0 }.joined(separator: ", ")
    }

    // MARK: Ein gewählter Tag

    /// Ist ein Tag gewählt, steht hier, was an ihm war. „Demnächst“ und „Zuletzt“ behalten darunter unsichtbar ihren Platz: Die Seite wird
    /// nicht kürzer, und unter dem Finger springt nichts.
    private func below(_ month: BudgetMonth, _ ramp: MonthRamp, _ index: Int?, _ story: DayStory?, _ comings: [Int: [FixedDue]]) -> some View {
        ZStack(alignment: .topLeading) {
            lists(month, marked: markedIDs(ramp, comings))
                .opacity(index == nil ? 1 : 0)
                .allowsHitTesting(index == nil)
                .accessibilityHidden(index != nil)
            if let index, let story, let day = ramp.day(index) { dayList(day, index, story, ramp, month, comings).padding(.top, 24) }
        }
    }

    /// Abbuchungen mit einem Punkt auf der Linie. Auf der Treppe liegt heute die Kugel, dort hat der Tag keinen eigenen.
    private func markedIDs(_ ramp: MonthRamp, _ comings: [Int: [FixedDue]]) -> Set<String> {
        let first: Int = hasStairs(ramp) ? 1 : 0
        let shown: [Int: [FixedDue]] = comings.filter { $0.key >= first }
        return Set(shown.values.joined().map(\.id))
    }

    /// Bis heute die Buchungen des Tages, danach seine offenen Fixkosten; darunter in Worten, was fest dazugehört.
    private func dayList(_ day: Date, _ index: Int, _ story: DayStory, _ ramp: MonthRamp, _ month: BudgetMonth, _ comings: [Int: [FixedDue]]) -> some View {
        let dues = story.isAhead ? comings[index - ramp.todayIndex - 1] ?? [] : []
        let entries = story.isAhead ? [] : store.entries(at: index, of: ramp, in: month)
        return VStack(alignment: .leading, spacing: 0) {
            MRSectionHead(title: day.day(store.today)).padding(.bottom, 4)
            ForEach(dues) { due in dueRow(due, detail: due.cost.category.title) }
            ForEach(entries) { entry in
                entryRow(entry, detail: Calendar.app.isDate(entry.date, inSameDayAs: day) ? entry.category.title : entry.date.near(store.today))
            }
            ForEach(story.notes, id: \.self) { Text(T($0)).mr(.link).foregroundStyle(MR.sub).mrWrap().padding(.top, 4) }
        }
    }

    // MARK: Demnächst und Zuletzt

    private static let nextCount = 3

    /// `marked` sind die Abbuchungen, für die auf der Linie ein gefüllter Punkt sitzt.
    private func lists(_ month: BudgetMonth, marked: Set<String>) -> some View {
        let today = Calendar.app.startOfDay(for: store.today)
        let next = Array(store.fixedDues(month).filter { !$0.booked && $0.due >= today }.prefix(Self.nextCount))
        let last = Array(store.entries(in: month).filter { $0.source != .fixed }.prefix(4))
        return VStack(alignment: .leading, spacing: 0) {
            if !next.isEmpty { coming(next, marked: marked).padding(.top, listTop) }
            recent(last).padding(.top, next.isEmpty ? listTop : min(listTop, 16))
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
            ForEach(list) { due in dueRow(due, detail: due.due.near(store.today), marked: marked.contains(due.id)).rowEdge() }
        }
    }

    /// In der neuen Gestaltung mit Minus wie in „Zuletzt“.
    private func dueRow(_ due: FixedDue, detail: String, marked: Bool = false) -> some View {
        let amount: String = isBold ? due.amount.signedShown(store.currency, income: false) : due.amount.shown(store.currency)
        return Button { actions.show(.fixed) } label: {
            BookingRow(title: due.cost.name, detail: detail, amount: amount, marked: marked)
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
            ForEach(list) { entry in entryRow(entry, detail: entry.date.near(store.today)).rowEdge() }
        }
    }
}
