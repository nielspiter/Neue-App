import SwiftUI
import PhotoCore

/// „Ausgabe tippen“: der Betrag, die Kurve antwortet auf jede Ziffer, darunter wofür und wann und was danach pro Tag bleibt. Fest über der Zifferntastatur liegt
/// die Reihe der Kategorien; ein Tipp darauf speichert. Danach zeigt der Hauptbereich „… gebucht · Rückgängig“.
struct EntryPadView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var income: Bool
    @State private var text = ""
    @State private var note = ""
    @State private var date = CoreClock.now
    @State private var pickingDate = false
    /// Kategorie ohne Betrag angetippt: sagen, was fehlt.
    @State private var missingAmount = false
    @FocusState private var noteFocused: Bool
    let onSaved: (Entry) -> Void

    init(income: Bool = false, onSaved: @escaping (Entry) -> Void) {
        _income = State(initialValue: income)
        self.onSaved = onSaved
        #if DEBUG
        // Bildschirmfotos: Seite mit getipptem Betrag.
        if let shot = UserDefaults.standard.string(forKey: "shotAmount") { _text = State(initialValue: shot) }
        #endif
    }

    private var separator: String { MRLanguage.locale.decimalSeparator ?? "," }
    private var amount: Decimal? { Decimal.parse(text) }

    @Environment(\.dynamicTypeSize) private var typeSize
    private var large: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        GeometryReader { geo in
            page(isSmall: geo.size.height < 700)
        }
        .mrScreen()
        .sheet(isPresented: $pickingDate) {
            DayPicker(title: T("pad.date"), date: $date, through: store.today)
        }
    }

    private func page(isSmall: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            topBar
                .padding(.horizontal, 24)
                .padding(.top, isSmall ? 2 : 8)
            GeometryReader { geo in
                ScrollView {
                    entry(isSmall: isSmall)
                        .padding(.vertical, 8)
                        .frame(maxWidth: .infinity, minHeight: geo.size.height, alignment: .leading)
                }
                .scrollBounceBehavior(.basedOnSize)
            }
            categoryRow
            if !noteFocused { keypad(rowHeight: isSmall || large ? 44 : 54) }
        }
    }

    /// Betrag, darunter die Restkurve über die ganze Breite, dann wofür und wann.
    private func entry(isSmall: Bool) -> some View {
        let now = store.summary()
        let then = store.summary(adding: amount ?? 0, income: income, on: date)
        return VStack(alignment: .leading, spacing: 0) {
            Spacer(minLength: 0)
            amountLine(isSmall: isSmall).padding(.horizontal, 24)
            if large {
                Spacer(minLength: 6)
            } else if now.income > 0 {
                SpendCurveView(preview: SpendPreview(before: now, after: then), height: isSmall ? 56 : 88, today: store.today)
                    .padding(.top, isSmall ? 2 : 10)
                    .padding(.bottom, isSmall ? 2 : 10)
            } else {
                Spacer(minLength: 6).frame(maxHeight: 40)
            }
            detailLine.padding(.horizontal, 24)
            if now.income > 0 { AfterLine(rest: then, currency: store.currency).padding(.horizontal, 24).padding(.top, 8) }
        }
    }

    /// Anzeige des Betrags; leer = „0“.
    private var display: String { text.isEmpty ? "0" : text }

    // MARK: Kopf

    private var topBar: some View {
        let cancel = Button { dismiss() } label: { MRLink(T("common.cancel"), color: MR.sub) }.buttonStyle(.plain)
        let kinds = MRSegment(options: [(value: false, title: T("pad.expense")), (value: true, title: T("pad.income"))], selection: $income)
        return ViewThatFits(in: .horizontal) {
            HStack(spacing: 8) {
                cancel
                Spacer(minLength: 8)
                kinds
            }
            VStack(alignment: .leading, spacing: 4) {
                cancel
                kinds
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// „Heute“, „Gestern“ oder „10. Dezember“.
    private var dateLabel: String {
        let cal = Calendar.current
        if cal.isDate(date, inSameDayAs: store.today) { return T("day.today") }
        if let before = cal.date(byAdding: .day, value: -1, to: store.today), cal.isDate(date, inSameDayAs: before) { return T("day.yesterday") }
        return date.dayAndMonthName
    }

    // MARK: Betrag

    private func amountLine(isSmall: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            // Auf dem kleinen iPhone braucht die Kurve den Platz; VoiceOver nennt den Betrag immer beim Namen.
            if !large && !isSmall { Text(T("edit.amount")).mr(.bodyLarge).foregroundStyle(MR.sub) }
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(display)
                    .mr(large ? .big : .hero)
                    .foregroundStyle(MR.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                Rectangle()
                    .fill(MR.ac)
                    .frame(width: 1, height: large ? 50 : 60)
                    .alignmentGuide(.firstTextBaseline) { d in d[.bottom] - 4 }
                Text(MRCurrency.symbol(store.currency)).mr(.unitLarge).foregroundStyle(MR.sub)
                    .padding(.leading, 4)
            }
            // Der Betrag ist schon bei normaler Schrift riesig; größer würde er die Kategorien verdrängen.
            .dynamicTypeSize(...DynamicTypeSize.large)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("pad.amount", MRCurrency.symbol(store.currency)))
        .accessibilityValue(display)
    }

    // MARK: Wofür, Tag, Vorschau

    private var detailLine: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                TextField(T("pad.what"), text: $note, prompt: MRPrompt(T("pad.what")))
                    .font(MR.font(.bodyLarge))
                    .foregroundStyle(MR.ink)
                    .focused($noteFocused)
                    .submitLabel(.done)
                    .frame(minHeight: 48)
                dayMenu
            }
            MRRule(color: MR.line)
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private var dayMenu: some View {
        Menu {
            Button(T("day.today")) { date = store.today }
            Button(T("day.yesterday")) { date = Calendar.current.date(byAdding: .day, value: -1, to: store.today) ?? store.today }
            Button(T("pad.pick")) { pickingDate = true }
        } label: {
            HStack(spacing: 4) {
                Text(dateLabel).mr(.bodyLarge).lineLimit(1)
                MRIcon(glyph: .chevronDown, size: 12)
            }
            .foregroundStyle(MR.ac)
            .fixedSize()
            .frame(minWidth: 44, minHeight: 48, alignment: .trailing)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(T("pad.date") + ": " + dateLabel)
    }

    // MARK: Kategorie

    /// Zuletzt benutzte zuerst, dann Töpfe, dann die übrigen Kategorien.
    private var categories: [Category] {
        if income { return [.income, .other] }
        let pots = store.pots.map(\.category)
        return (store.recentCategories + pots + Category.spending).uniqued()
    }

    private var ready: Bool { (amount ?? 0) > 0 }

    /// Eine rollende Reihe fest über der Tastatur: immer ganz zu sehen, keine vorausgewählt.
    private var categoryRow: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(T(missingAmount ? "pad.missingAmount" : ready ? "pad.tapToSave" : "pad.amountFirst")).mr(.note)
                .foregroundStyle(missingAmount ? MR.over : MR.sub)
                .padding(.horizontal, 24)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(categories, id: \.self) { potTile($0) }
                }
                .padding(.horizontal, 24)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .padding(.top, 6)
        .padding(.bottom, 8)
    }

    private func potTile(_ category: Category) -> some View {
        let shape = RoundedRectangle(cornerRadius: MR.radiusSmall, style: .continuous)
        return Button { save(category) } label: {
            VStack(alignment: .leading, spacing: 1) {
                Text(category.title).mr(.body).foregroundStyle(MR.ink)
                if !large, !income, let pot = store.pot(for: category) {
                    Text(T("pad.left", store.remaining(pot).balance(store.currency))).mr(.caption).foregroundStyle(MR.sub)
                }
            }
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, 16)
            .frame(minWidth: 64, minHeight: 52)
            // Ohne Betrag nur ein Rand: Der Rest im Topf ist gerade vor dem Kauf die nützlichste Auskunft und bleibt voll lesbar.
            .background(ready ? MR.surf : MR.bg, in: shape)
            .overlay { shape.strokeBorder(ready ? Color.clear : MR.line, lineWidth: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T(ready ? "pad.saveHint" : "pad.missingAmount"))
    }

    private func save(_ category: Category) {
        guard let value = amount, value > 0 else {
            Haptics.warning()
            missingAmount = true
            UIAccessibility.post(notification: .announcement, argument: T("pad.missingAmount"))
            return
        }
        // Uhrzeit von jetzt, Tag wie gewählt.
        let cal = Calendar.current
        let time = cal.dateComponents([.hour, .minute], from: store.today)
        let when = cal.date(bySettingHour: time.hour ?? 12, minute: time.minute ?? 0, second: 0, of: date) ?? date
        let entry = Entry(amount: value, isIncome: income, category: category, date: when, note: note.trimmed, source: .hand)
        store.add(entry)
        Haptics.success()
        onSaved(entry)
    }

    // MARK: Zifferntastatur

    private func keypad(rowHeight: CGFloat) -> some View {
        let keys: [[String]] = [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], [separator, "0", "⌫"]]
        return VStack(spacing: 2) {
            ForEach(keys, id: \.self) { row in
                HStack(spacing: 2) {
                    ForEach(row, id: \.self) { key in
                        keyButton(key, height: rowHeight)
                    }
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 8)
        .padding(.bottom, 6)
        .background(MR.surf.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { MRRule() }
    }

    private func keyButton(_ key: String, height: CGFloat) -> some View {
        Button { press(key) } label: {
            Group {
                if key == "⌫" {
                    MRIcon(glyph: .backspace, size: 26)
                } else {
                    Text(key).mr(.digit).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                }
            }
            .foregroundStyle(MR.ink)
            .frame(maxWidth: .infinity, minHeight: height, maxHeight: height)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(key == "⌫" ? T("pad.delete") : key)
    }

    private func press(_ key: String) {
        missingAmount = false
        Haptics.tick()
        if key == "⌫" {
            if !text.isEmpty { text.removeLast() }
            return
        }
        if key == separator {
            if !text.contains(separator) { text = (text.isEmpty ? "0" : text) + separator }
            return
        }
        if let range = text.range(of: separator) {
            // Höchstens zwei Nachkommastellen.
            if text[range.upperBound...].count >= 2 { return }
        } else {
            if text.count >= 6 { return }
            if text == "0" { text = "" }
        }
        text += key
    }
}

/// „danach pro Tag 46,78 €“ oder ehrlich „danach im Minus −12,30 €“.
struct AfterLine: View {
    let rest: MonthSummary
    let currency: String

    private var isOver: Bool { rest.rest < 0 }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(T(isOver ? "pad.afterMinus" : "pad.after")).mr(.note).foregroundStyle(MR.sub)
            Spacer(minLength: 6)
            Text(isOver ? rest.rest.balancePlain(currency) : rest.perDay.money(currency)).mr(.moneyStrong)
                .foregroundStyle(isOver ? MR.over : MR.ac)
                .lineLimit(1)
                .fixedSize()
        }
        .frame(minHeight: 28)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .combine)
    }
}

/// Tag wählen (Kalenderblatt). Ein Tipp auf „Fertig“ schließt.
struct DayPicker: View {
    let title: String
    @Binding var date: Date
    /// Spätester Tag; `nil` = auch in der Zukunft.
    var through: Date?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(title).mr(.sectionHead).foregroundStyle(MR.ink).accessibilityAddTraits(.isHeader)
                Spacer(minLength: 8)
                Button { dismiss() } label: { MRLink(T("common.done"), type: .bodyStrong) }.buttonStyle(.plain)
            }
            Group {
                if let through {
                    DatePicker(title, selection: $date, in: ...through, displayedComponents: .date)
                } else {
                    DatePicker(title, selection: $date, displayedComponents: .date)
                }
            }
            .datePickerStyle(.graphical)
            .labelsHidden()
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 24)
        .padding(.top, 14)
        .tint(MR.ac)
        .mrScreen()
        .presentationDetents([.height(470), .large])
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}
