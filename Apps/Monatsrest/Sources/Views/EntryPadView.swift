import SwiftUI
import PhotoCore

/// „Ausgabe tippen“: oben der Betrag, darunter Notiz,
/// Datum und die Vorschau „danach … pro Tag“, dann die Kategorien (ein Tipp speichert), unten die Zifferntastatur.
/// Nach dem Speichern zeigt der Hauptbereich „… gebucht · Rückgängig“.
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
    }

    private var separator: String { MRLanguage.locale.decimalSeparator ?? "," }
    private var amount: Decimal? { Decimal.parse(text) }

    /// Kleines iPhone: enger, damit die Kategorien über der Tastatur zu sehen sind; erst ein Tipp darauf bucht.
    @State private var isSmall = false

    var body: some View {
        GeometryReader { geo in
            page.onAppear { isSmall = geo.size.height < 700 }
        }
    }

    private var page: some View {
        VStack(alignment: .leading, spacing: 0) {
            topBar
                .padding(.horizontal, 24)
                .padding(.top, isSmall ? 2 : 8)
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    amountLine
                        .padding(.top, isSmall ? 4 : 18)
                    noteLine
                        .padding(.top, isSmall ? 0 : 18)
                    dateLine
                    if !isSmall || amount != nil { afterLine }
                    potList
                        .padding(.top, isSmall ? 6 : 22)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 16)
            }
            if !noteFocused { keypad }
        }
        .mrScreen()
        .sheet(isPresented: $pickingDate) {
            DayPicker(title: T("pad.date"), date: $date, through: store.today)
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

    /// „Heute, 14. Dezember“ / „Gestern, 13. Dezember“ / „10. Dezember“.
    private var dateLabel: String {
        let cal = Calendar.current
        let day = date.formatted(.dateTime.day().month(.wide).locale(MRLanguage.locale))
        if cal.isDate(date, inSameDayAs: store.today) { return T("pad.todayDate", day) }
        if let before = cal.date(byAdding: .day, value: -1, to: store.today), cal.isDate(date, inSameDayAs: before) {
            return T("pad.yesterdayDate", day)
        }
        return day
    }

    // MARK: Betrag

    private var amountLine: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(T(missingAmount ? "pad.missingAmount" : "edit.amount")).mr(.bodyLarge)
                .foregroundStyle(missingAmount ? MR.over : MR.sub)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(display)
                    .mr(.hero)
                    .foregroundStyle(MR.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
                Rectangle()
                    .fill(MR.ac)
                    .frame(width: 1, height: 60)
                    .alignmentGuide(.firstTextBaseline) { d in d[.bottom] - 4 }
                Text(MRCurrency.symbol(store.currency)).mr(.unitLarge).foregroundStyle(MR.sub)
                    .padding(.leading, 4)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("pad.amount", MRCurrency.symbol(store.currency)))
        .accessibilityValue(display)
    }

    // MARK: Notiz, Datum, Vorschau

    private var noteLine: some View {
        VStack(spacing: 0) {
            TextField(T("pad.what.placeholder2"), text: $note)
                .font(MR.font(.bodyLarge))
                .foregroundStyle(MR.ink)
                .focused($noteFocused)
                .submitLabel(.done)
                .padding(.vertical, 14)
            MRRule(color: MR.line)
        }
    }

    private var dateLine: some View {
        HStack(spacing: 8) {
            Text(T("pad.date")).mr(.body).foregroundStyle(MR.sub)
            Spacer(minLength: 8)
            Menu {
                Button(T("pad.today")) { date = store.today }
                Button(T("pad.yesterday")) { date = Calendar.current.date(byAdding: .day, value: -1, to: store.today) ?? store.today }
                Button(T("pad.pick")) { pickingDate = true }
            } label: {
                HStack(spacing: 4) {
                    Text(dateLabel).mr(.body).multilineTextAlignment(.trailing)
                    MRIcon(glyph: .chevronDown, size: 12)
                }
                .foregroundStyle(MR.ac)
                .frame(minHeight: 44)
            }
        }
        .padding(.vertical, 4)
    }

    /// Vorschau „danach 46,78 € pro Tag“ (nur bei Ausgaben).
    @ViewBuilder
    private var afterLine: some View {
        if !income, store.summary().income > 0 {
            let after = store.perDayAfter(amount ?? 0)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(T("pad.after")).mr(.note).foregroundStyle(MR.sub)
                Spacer(minLength: 6)
                Text(after.money(store.currency)).mr(.moneyStrong).foregroundStyle(MR.ink)
                    .lineLimit(1)
            }
            .accessibilityElement(children: .combine)
        }
    }

    // MARK: Kategorie

    /// Zuletzt benutzte zuerst, dann Töpfe, dann die übrigen Kategorien.
    private var categories: [Category] {
        if income { return [.income, .other] }
        let pots = store.pots.map(\.category)
        return (store.recentCategories + pots + Category.spending).uniqued()
    }

    private var potList: some View {
        let list = categories
        let suggested = list.first
        return VStack(alignment: .leading, spacing: 0) {
            MRSectionHead(title: T("pad.chooseCategory"))
            Text(income ? T("pad.saveIncome") : T("pad.tapPot")).mr(.note).foregroundStyle(MR.sub)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
            FlowLayout(spacing: 9) {
                ForEach(list, id: \.self) { category in
                    potTile(category, highlighted: category == suggested)
                }
            }
            .padding(.top, 14)
            if !income, let suggested {
                Text(T("pad.lastUsed", suggested.title)).mr(.note).foregroundStyle(MR.sub)
                    .padding(.top, 12)
            }
        }
    }

    private func potTile(_ category: Category, highlighted: Bool) -> some View {
        Button { save(category) } label: {
            VStack(alignment: .leading, spacing: 2) {
                Text(category.title).mr(highlighted ? .bodyBold : .body)
                    .foregroundStyle(highlighted ? MR.ac : MR.ink)
                    .lineLimit(1)
                if let pot = store.pot(for: category), !income {
                    Text(T("pad.left", store.remaining(pot).money(store.currency)))
                        .mr(.caption).foregroundStyle(MR.sub).lineLimit(1)
                }
            }
            .padding(.horizontal, 15)
            .padding(.vertical, 11)
            .frame(minHeight: 48, alignment: .leading)
            .background(highlighted ? MR.tint : MR.surf, in: RoundedRectangle(cornerRadius: MR.radius, style: .continuous))
            .contentShape(RoundedRectangle(cornerRadius: MR.radius, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityHint(T("pad.saveHint"))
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

    private var keypad: some View {
        let keys: [[String]] = [["1", "2", "3"], ["4", "5", "6"], ["7", "8", "9"], [separator, "0", "⌫"]]
        return VStack(spacing: 2) {
            ForEach(keys, id: \.self) { row in
                HStack(spacing: 2) {
                    ForEach(row, id: \.self) { key in
                        keyButton(key)
                    }
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 8)
        .background(MR.surf.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { MRRule() }
    }

    private func keyButton(_ key: String) -> some View {
        Button { press(key) } label: {
            Group {
                if key == "⌫" {
                    MRIcon(glyph: .backspace, size: 26)
                } else {
                    Text(key).mr(.digit).dynamicTypeSize(...DynamicTypeSize.accessibility1)
                }
            }
            .foregroundStyle(MR.ink)
            .frame(maxWidth: .infinity, minHeight: isSmall ? 44 : 54)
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
