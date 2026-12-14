import SwiftUI
import PhotoCore

/// „Ausgabe tippen“ – Platz 1 v2 „Große Zahl, Topf-Tipp speichert“ (`entwuerfe/bilder/tippen-2.jpg`).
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
                .padding(.horizontal, 20)
                .padding(.top, 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    amountLine
                    noteLine
                    potList
                }
                .padding(.horizontal, 20)
                .padding(.top, 18)
                .padding(.bottom, 12)
            }
            if !noteFocused { keypad }
        }
        .mrScreen()
        .sheet(isPresented: $pickingDate) {
            NavigationStack {
                DatePicker(T("pad.date"), selection: $date, in: ...Date(), displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .tint(MR.ink)
                    .padding()
                    .toolbar {
                        ToolbarItem(placement: .confirmationAction) { Button(T("common.done")) { pickingDate = false } }
                    }
            }
            .presentationDetents([.medium, .large])
        }
    }

    /// Anzeige des Betrags; leer = „0“.
    private var display: String { text.isEmpty ? "0" : text }

    // MARK: Kopf

    private var topBar: some View {
        HStack(spacing: 8) {
            Button { dismiss() } label: { MRRoundIcon(glyph: .close) }
                .buttonStyle(.plain)
                .accessibilityLabel(T("common.close"))
            Spacer(minLength: 0)
            MRSegment(options: [(value: false, title: T("pad.expense")), (value: true, title: T("pad.income"))], selection: $income)
            Spacer(minLength: 0)
            Menu {
                Button(T("pad.today")) { date = Date() }
                Button(T("pad.yesterday")) { date = Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date() }
                Button(T("pad.pick")) { pickingDate = true }
            } label: {
                HStack(spacing: 3) {
                    Text(dateLabel).mr(.pill)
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

    // MARK: Betrag

    private var amountLine: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Text(display)
                .mr(.hero)
                .foregroundStyle(MR.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Rectangle()
                .fill(MR.ac)
                .frame(width: 2, height: 64)
                .alignmentGuide(.firstTextBaseline) { d in d[.bottom] - 4 }
            Text(MRCurrency.symbol(store.currency)).mr(.unitLarge).foregroundStyle(MR.sub)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("pad.amount", MRCurrency.symbol(store.currency)))
        .accessibilityValue(display)
    }

    // MARK: Wofür?

    private var noteLine: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(T("pad.what")).mr(.pill).foregroundStyle(MR.mute)
            TextField(T("pad.what.placeholder"), text: $note)
                .font(MR.font(.pill))
                .foregroundStyle(MR.ink)
                .focused($noteFocused)
                .submitLabel(.done)
            Spacer(minLength: 4)
            if !income {
                let after = store.perDayAfter(amount ?? 0)
                (Text(T("pad.after") + " ").font(MR.font(.pill)).foregroundStyle(MR.sub)
                    + Text(after.money(store.currency)).font(MR.font(.moneyStrong)).foregroundStyle(MR.ink))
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
        return VStack(alignment: .leading, spacing: 10) {
            Text(income ? T("pad.saveIncome") : T("pad.tapPot")).mr(.note).foregroundStyle(MR.sub)
                .accessibilityAddTraits(.isHeader)
            FlowLayout(spacing: 8) {
                ForEach(list, id: \.self) { category in
                    potTile(category, highlighted: category == suggested && !note.trimmed.isEmpty)
                }
            }
        }
    }

    private func potTile(_ category: Category, highlighted: Bool) -> some View {
        Button { save(category) } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(category.title).mr(.bodyStrong).foregroundStyle(MR.ink)
                    .lineLimit(1)
                if highlighted {
                    Text(T("pad.fits", note.trimmed)).mr(.note).foregroundStyle(MR.sub).lineLimit(1)
                } else if let pot = store.pot(for: category) {
                    Text(T("pad.left", store.remaining(pot).money(store.currency)))
                        .mr(.note).foregroundStyle(MR.sub).lineLimit(1)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(minWidth: 104, minHeight: 56, alignment: .leading)
            .mrOutline(radius: 16, color: highlighted ? MR.ink : MR.line, width: highlighted ? 1.25 : 1)
            .contentShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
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
        return VStack(spacing: 6) {
            ForEach(keys, id: \.self) { row in
                HStack(spacing: 6) {
                    ForEach(row, id: \.self) { key in
                        keyButton(key)
                    }
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.top, 8)
        .padding(.bottom, 8)
        .background(MR.bg)
    }

    private func keyButton(_ key: String) -> some View {
        let plain = key == "⌫" || key == separator
        return Button { press(key) } label: {
            Group {
                if key == "⌫" {
                    MRIcon(glyph: .backspace, size: 24)
                } else {
                    Text(key).mr(.digit)
                }
            }
            .foregroundStyle(MR.ink)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(plain ? Color.clear : MR.surf, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(key == "⌫" ? T("pad.delete") : key)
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
