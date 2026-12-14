import SwiftUI
import PhotoCore

/// „Ausgabe tippen“ – Platz 1 Variante 2 „Betrag in Kästchen, Topf speichert“ (`entwuerfe/bilder/tippen-2.jpg`).
/// Drei Tipps: ＋, Betrag, Topf antippen = gespeichert. Datum (heute) und Notiz sind freiwillig.
struct EntryPadView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var income: Bool
    @State private var text = ""
    @State private var note = ""
    @State private var date = Date()
    @State private var pickingDate = false
    @FocusState private var noteFocused: Bool
    let onSaved: (Entry) -> Void

    init(income: Bool = false, onSaved: @escaping (Entry) -> Void) {
        _income = State(initialValue: income)
        self.onSaved = onSaved
    }

    private var separator: String { MRLanguage.locale.decimalSeparator ?? "," }
    private var amount: Decimal? { Decimal.parse(text) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            topBar
                .padding(.horizontal, 16)
                .padding(.top, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    VStack(alignment: .leading, spacing: 8) {
                        MRField(T("pad.amount", MRCurrency.symbol(store.currency)))
                        HStack(alignment: .center, spacing: 6) {
                            DigitBoxes(text: display, large: true, slots: 4)
                            Text(MRCurrency.symbol(store.currency)).mr(.figure).foregroundStyle(MR.ink)
                        }
                    }
                    noteLine
                    potList
                }
                .padding(.horizontal, 16)
                .padding(.top, 14)
                .padding(.bottom, 12)
            }
            if !noteFocused { keypad }
        }
        .mrScreen()
        .sheet(isPresented: $pickingDate) {
            NavigationStack {
                DatePicker(T("pad.date"), selection: $date, in: ...Date(), displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .tint(MR.ac)
                    .padding()
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { pickingDate = false } }
                    }
            }
            .presentationDetents([.medium, .large])
        }
    }

    /// Anzeige in den Kästchen; leer = „0“.
    private var display: String { text.isEmpty ? "0" : text }

    // MARK: Kopf

    private var topBar: some View {
        HStack(spacing: 14) {
            Button { dismiss() } label: { MRIcon(glyph: .close, size: 22).foregroundStyle(MR.ink) }
                .buttonStyle(.plain)
                .frame(minWidth: 44, minHeight: 44)
                .accessibilityLabel(T("common.close"))
            Spacer(minLength: 0)
            modeButton(T("pad.expense"), active: !income) { income = false }
            modeButton(T("pad.income"), active: income) { income = true }
            Spacer(minLength: 0)
            Menu {
                Button(T("pad.today")) { date = Date() }
                Button(T("pad.yesterday")) { date = Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date() }
                Button(T("pad.pick")) { pickingDate = true }
            } label: {
                HStack(spacing: 3) {
                    Text(dateLabel).mr(.note)
                    MRIcon(glyph: .chevronDown, size: 12)
                }
                .foregroundStyle(MR.sub)
                .frame(minHeight: 44)
            }
        }
    }

    private var dateLabel: String {
        let cal = Calendar.current
        if cal.isDateInToday(date) { return T("pad.today") }
        if cal.isDateInYesterday(date) { return T("pad.yesterday") }
        return date.dayMonth
    }

    private func modeButton(_ title: String, active: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            VStack(spacing: 4) {
                Text(title).mr(active ? .bodyBold : .body)
                Rectangle().fill(active ? MR.ac : Color.clear).frame(height: 3)
            }
            .foregroundStyle(active ? MR.ink : MR.sub)
            .fixedSize()
            .frame(minHeight: 44)
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(active ? [.isSelected] : [])
    }

    // MARK: Wofür?

    private var noteLine: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(T("pad.what")).mr(.note).foregroundStyle(MR.sub)
            TextField(T("pad.what.placeholder"), text: $note)
                .font(MR.font(.body))
                .foregroundStyle(MR.ink)
                .focused($noteFocused)
                .submitLabel(.done)
                .overlay(alignment: .bottom) { MRRule().offset(y: 4) }
            Spacer(minLength: 4)
            if !income {
                let after = store.perDayAfter(amount ?? 0)
                (Text(T("pad.after") + " ") + Text(after.money(store.currency)).bold())
                    .mr(.note)
                    .foregroundStyle(MR.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
    }

    // MARK: Töpfe

    /// Zuletzt benutzte zuerst, dann Töpfe, dann die übrigen Kategorien.
    private var categories: [Category] {
        if income { return [.income, .other] }
        let pots = store.pots.map(\.category)
        return (store.recentCategories + pots + Category.spending).uniqued()
    }

    private var potList: some View {
        let list = categories
        let suggested = list.first
        return VStack(alignment: .leading, spacing: 6) {
            HStack {
                MRField(income ? T("pad.saveIncome") : T("pad.tapPot"))
                Spacer()
                Text(T("pad.recentTop")).mr(.note).foregroundStyle(MR.sub)
            }
            VStack(spacing: 0) {
                ForEach(Array(list.enumerated()), id: \.element) { index, category in
                    if index > 0 { MRRule() }
                    potRow(category, highlighted: category == suggested && !note.trimmed.isEmpty)
                }
            }
            .mrFrame()
        }
    }

    private func potRow(_ category: Category, highlighted: Bool) -> some View {
        Button { save(category) } label: {
            HStack(spacing: 8) {
                Text(category.title).mr(highlighted ? .bodyBold : .body).foregroundStyle(MR.ink)
                    .lineLimit(2)
                if highlighted {
                    Text(T("pad.fits", note.trimmed)).mr(.stamp).foregroundStyle(MR.sub).lineLimit(1)
                }
                Spacer(minLength: 6)
                if let pot = store.pot(for: category) {
                    Text(T("pad.left", store.remaining(pot).money(store.currency)))
                        .mr(.moneySmall).foregroundStyle(MR.sub).lineLimit(1)
                }
                MRIcon(glyph: .chevronRight, size: 14).foregroundStyle(MR.ink)
            }
            .padding(.horizontal, 12)
            .frame(minHeight: 48)
            .background(highlighted ? MR.tint : Color.clear)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("pad.saveHint"))
    }

    private func save(_ category: Category) {
        guard let value = amount, value > 0 else {
            Haptics.warning()
            return
        }
        // Uhrzeit von jetzt, Tag wie gewählt.
        let cal = Calendar.current
        let time = cal.dateComponents([.hour, .minute], from: Date())
        let when = cal.date(bySettingHour: time.hour ?? 12, minute: time.minute ?? 0, second: 0, of: date) ?? date
        let entry = Entry(amount: value, isIncome: income, category: category, date: when, note: note.trimmed, source: .hand)
        store.add(entry)
        Haptics.success()
        onSaved(entry)
    }

    // MARK: Zifferntastatur

    private var keypad: some View {
        let keys: [[String]] = [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], [separator, "0", "⌫"]]
        return VStack(spacing: 0) {
            MRRule(strong: true)
            ForEach(keys, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(Array(row.enumerated()), id: \.offset) { index, key in
                        if index > 0 { Rectangle().fill(MR.hair).frame(width: 1) }
                        Button { press(key) } label: {
                            Group {
                                if key == "⌫" {
                                    MRIcon(glyph: .backspace, size: 24)
                                } else {
                                    Text(key).mr(.digit)
                                }
                            }
                            .foregroundStyle(MR.ink)
                            .frame(maxWidth: .infinity, minHeight: 54)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(key == "⌫" ? T("pad.delete") : key)
                    }
                }
                .fixedSize(horizontal: false, vertical: true)
                MRRule()
            }
        }
        .background(MR.bg)
    }

    private func press(_ key: String) {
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
