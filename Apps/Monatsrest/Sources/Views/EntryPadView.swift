import SwiftUI
import PhotoCore

/// „Ausgabe tippen“: der Betrag, die Kurve antwortet auf jede Ziffer, darunter was danach pro Tag bleibt. Ein Tipp auf die
/// Kategorie speichert. Danach zeigt der Hauptbereich „… gebucht · Rückgängig“.
struct EntryPadView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var income: Bool
    @State private var text = ""
    @State private var note = ""
    /// Notiz statt Kurve, mit Buchstaben-Tastatur.
    @State private var writesNote = false
    @State private var date = MRClock.now
    @State private var pickingDate = false
    /// Kategorie ohne Betrag angetippt: Der Hinweis steht kurz in Rot.
    @State private var missingAmount = false
    @FocusState private var noteFocused: Bool
    let onSaved: (Entry) -> Void

    init(income: Bool = false, onSaved: @escaping (Entry) -> Void) {
        _income = State(initialValue: income)
        self.onSaved = onSaved
        #if DEBUG
        // Bildschirmfotos: Seite mit getipptem Betrag oder Notiz.
        let values = UserDefaults.standard
        if let shot = values.string(forKey: "shotAmount") { _text = State(initialValue: shot) }
        if let shot = values.string(forKey: "shotNote") { _note = State(initialValue: shot.replacingOccurrences(of: "_", with: " ")) }
        #endif
    }

    private var separator: String { MRLanguage.locale.decimalSeparator ?? "," }
    private var amount: Decimal? { Decimal.parse(text) }
    private var ready: Bool { (amount ?? 0) > 0 }
    private var large: Bool { typeSize.isAccessibilitySize }
    /// Anzeige des Betrags; leer = „0“.
    private var display: String { text.isEmpty ? "0" : text }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if large {
                ScrollView { top }.scrollBounceBehavior(.basedOnSize)
                categoryRow.padding(.bottom, 33)
            } else {
                top
                categoryRow
                Spacer(minLength: 6).layoutPriority(-1)
            }
            if !writesNote { keypad }
        }
        .mrScreen()
        #if DEBUG
        .task {
            // Bildschirmfotos: Notiz öffnen, sobald die Seite steht, wie beim Antippen.
            guard UserDefaults.standard.string(forKey: "shotNote") != nil else { return }
            try? await Task.sleep(nanoseconds: 1_200_000_000)
            writesNote = true
        }
        #endif
        .sheet(isPresented: $pickingDate) {
            DayPicker(title: T("pad.date"), date: $date, through: store.today)
        }
        .onChange(of: noteFocused) { _, focused in if !focused { writesNote = false } }
    }

    private var top: some View {
        let now = store.summary()
        let then = store.summary(adding: amount ?? 0, income: income, on: date)
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                MRHead {
                    MRTwin(first: T("pad.expense"), second: T("pad.income"), onSecond: $income)
                } icons: {
                    MRHeadButton(glyph: .close, label: T("common.cancel"), id: "cancel") { dismiss() }
                }
                amountLine.padding(.top, 12)
            }
            .padding(.horizontal, MRGrid.margin)
            if writesNote {
                noteLine.padding(.horizontal, MRGrid.margin).padding(.top, 16)
            } else if now.income > 0 {
                if !large {
                    SpendCurveView(preview: SpendPreview(before: now, after: then), height: MRGrid.isSmall ? 106 : 172,
                                   lastDay: store.currentMonth.lastDay, currency: store.currency)
                        .padding(.top, 4)
                }
                AfterLine(now: now, then: then, isEmpty: !ready, currency: store.currency)
                    .padding(.horizontal, MRGrid.margin)
                    .padding(.top, 8)
            }
            VStack(alignment: .leading, spacing: 0) {
                if !writesNote { MRRule().padding(.top, 12) }
                question.padding(.top, writesNote ? 16 : 12)
            }
            .padding(.horizontal, MRGrid.margin)
        }
        .padding(.top, MRGrid.top)
    }

    // MARK: Betrag und Tag

    private var amountLine: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                Text(T("edit.amount")).mr(.text).foregroundStyle(MR.sub).accessibilityHidden(true)
                Spacer(minLength: 0)
                dayMenu
            }
            BigAmount(text: display, currency: store.currency, cursor: !writesNote)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("pad.amount", MRCurrency.symbol(store.currency)))
                .accessibilityValue(display)
        }
    }

    private var dayMenu: some View {
        Menu {
            Button(T("day.today")) { date = store.today }
            Button(T("day.yesterday")) { date = Calendar.current.date(byAdding: .day, value: -1, to: store.today) ?? store.today }
            Button(T("pad.pick")) { pickingDate = true }
        } label: {
            MRValue(text: date.near(store.today)).lineLimit(1).fixedSize().mrTap(11, 8)
        }
        .accessibilityLabel(T("pad.date") + ": " + date.near(store.today))
    }

    // MARK: Wofür und Notiz

    /// „Wofür?  Tippen speichert“, rechts die Notiz; bei großer Schrift darunter.
    private var question: some View {
        let hint = Text(T(ready ? "pad.tapToSave" : "pad.amountFirst")).mr(.note).foregroundStyle(missingAmount ? MR.over : MR.sub)
        return MRRow(padding: 0, largePadding: 0) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(T("pad.what")).mr(.strong).foregroundStyle(MR.ink).lineLimit(1).fixedSize()
                hint
            }
        } value: {
            if !writesNote {
                Button {
                    writesNote = true
                } label: {
                    if note.trimmed.isEmpty {
                        MRInlineLink(T("edit.note"))
                    } else {
                        Text(note).mr(.link).foregroundStyle(MR.ink).lineLimit(1).frame(maxWidth: 150, alignment: .trailing)
                            .fixedSize(horizontal: false, vertical: true).mrTap(12, 8)
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(note.trimmed.isEmpty ? T("edit.note") : T("edit.note") + ": " + note)
                .accessibilityIdentifier("note")
            }
        }
    }

    private var noteLine: some View {
        VStack(spacing: 0) {
            MRRule()
            MRRow(padding: 15) {
                Text(T("edit.note")).mr(.text).foregroundStyle(MR.ink).fixedSize()
            } value: {
                TextField(T("edit.note"), text: $note)
                    .font(MRType.text.font(typeSize))
                    .foregroundStyle(MR.ink)
                    .multilineTextAlignment(large ? .leading : .trailing)
                    .focused($noteFocused)
                    .submitLabel(.done)
                    .task { noteFocused = true }
                    .frame(maxWidth: large ? CGFloat.infinity : MRGrid.inner * 0.66)
                    .frame(height: MRType.text.metrics(typeSize).line)
            }
            MRRule()
        }
    }

    // MARK: Kategorie

    /// Zuletzt benutzte zuerst, dann Töpfe, dann die übrigen Kategorien.
    private var categories: [Category] {
        if income { return [.income, .other] }
        let pots = store.pots.map(\.category)
        return (store.recentCategories + pots + Category.spending).uniqued()
    }

    /// Eine rollende Reihe; die letzte sichtbare ist angeschnitten und zeigt so, dass es weitergeht. Keine ist vorausgewählt.
    private var categoryRow: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(categories, id: \.self) { tile($0) }
            }
            .padding(.horizontal, MRGrid.margin)
        }
        .frame(height: large ? 76 : 56)
        .padding(.top, 8)
    }

    private func tile(_ category: Category) -> some View {
        let shape = RoundedRectangle(cornerRadius: 14, style: .circular)
        return Button { save(category) } label: {
            VStack(alignment: .leading, spacing: 0) {
                Text(category.title).mr(.text).foregroundStyle(MR.ink)
                if !large, !income, let pot = store.pot(for: category) {
                    Text(T("pad.left", store.remaining(pot).balance(store.currency))).mr(.note).foregroundStyle(MR.sub)
                }
            }
            .lineLimit(1)
            .fixedSize()
            .padding(.horizontal, 13)
            .frame(minWidth: 44)
            .frame(height: large ? 76 : 56)
            // Ohne Betrag nur ein Rand: Der Rest im Topf ist gerade vor dem Kauf die nützlichste Auskunft und bleibt voll lesbar.
            .background(ready ? MR.surf : MR.bg, in: shape)
            .overlay { shape.strokeBorder(ready ? Color.clear : MR.line, lineWidth: 1) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityHint(T(ready ? "pad.saveHint" : "pad.amountFirst"))
    }

    private func save(_ category: Category) {
        guard let value = amount, value > 0 else {
            Haptics.warning()
            missingAmount = true
            UIAccessibility.post(notification: .announcement, argument: T("pad.amountFirst"))
            Task { @MainActor in
                try? await Task.sleep(nanoseconds: 1_500_000_000)
                missingAmount = false
            }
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
        return VStack(spacing: 0) {
            ForEach(keys, id: \.self) { row in
                HStack(spacing: 0) {
                    ForEach(row, id: \.self) { keyButton($0) }
                }
            }
        }
        .padding(.horizontal, MRGrid.margin)
        .padding(.top, 9)
        .padding(.bottom, MRGrid.isSmall ? 6 : 0)
        .background(MR.surf.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) { MRRule() }
    }

    private func keyButton(_ key: String) -> some View {
        Button { press(key) } label: {
            Group {
                if key == "⌫" { MRIcon(glyph: .backspace, size: 26) } else { Text(key).mr(.digit) }
            }
            .foregroundStyle(MR.ink)
            .frame(maxWidth: .infinity)
            .frame(height: MRGrid.isSmall || large ? 46 : 54)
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
        MRSheetPage(fits: true) {
            MRCloseHead(title: title) { dismiss() }
            Group {
                if let through {
                    DatePicker(title, selection: $date, in: ...through, displayedComponents: .date)
                } else {
                    DatePicker(title, selection: $date, displayedComponents: .date)
                }
            }
            .datePickerStyle(.graphical)
            .labelsHidden()
            .tint(MR.ac)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        } foot: {
            MRFoot(line: false) {
                Button { dismiss() } label: { Text(T("common.done")) }.buttonStyle(MRButtonStyle())
            }
        }
    }
}
