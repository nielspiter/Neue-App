import SwiftUI
import PhotoCore

/// „Ausgabe tippen“: der Betrag, die Kurve antwortet auf jede Ziffer, darunter was danach pro Tag bleibt. Sobald ein Betrag steht,
/// sagt die Zeile über den Kategorien „Antippen bucht 23,40 €“, und die Felder werden violett wie alles zum Antippen. Der Tipp
/// speichert sofort, das Feld zeigt kurz einen Haken. Danach zeigt der Hauptbereich „… gebucht · Rückgängig“.
struct EntryPadView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var income: Bool
    @State private var text = ""
    @State private var note = ""
    /// Notiz statt Kurve, mit Buchstaben-Tastatur.
    @State private var writesNote = false
    /// Die Tastatur der Notiz geht gerade auf: Verliert das Feld sie dabei noch einmal, bleibt die Zeile offen.
    @State private var opensNote = false
    @State private var date = MRClock.now
    @State private var pickingDate = false
    @State private var addsCategory = false
    @State private var asksDiscard = false
    /// Gerade angelegte Kategorie: Sie steht vorn, damit der nächste Tipp sie trifft.
    @State private var fresh: Category?
    /// Kategorie ohne Betrag angetippt: Der Hinweis steht kurz in Rot.
    @State private var missingAmount = false
    /// Gesetzt, sobald gebucht ist: Alles bleibt so stehen, bis die Seite zugeht.
    @State private var done: Done?
    @FocusState private var noteFocused: Bool
    let onSaved: (Entry) -> Void

    private struct Done {
        let category: Category
        let now: MonthSummary
        let then: MonthSummary
        let categories: [Category]
        /// Was im Topf nach dem Buchen bleibt; `nil` ohne Topf.
        let level: PotLevel?
    }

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
    /// Anzeige des Betrags mit Tausenderzeichen; leer = „0“.
    private var display: String { text.isEmpty ? "0" : AmountTyping().shown(text) }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            if large {
                // Betrag und Wirkung rollen, wenn es eng wird; wohin gebucht wird, bleibt immer zu sehen.
                ScrollView { top }.scrollBounceBehavior(.basedOnSize)
                MRRule().padding(.horizontal, MRGrid.margin)
                headline.padding(.horizontal, MRGrid.margin).padding(.top, 8)
                tiles.padding(.bottom, 24)
            } else {
                top
                tiles
                Spacer(minLength: 12).layoutPriority(-1)
            }
            if !writesNote { keypad }
        }
        .mrScreen()
        // Gebucht ist gebucht: Bis die Seite zu ist, zählt kein weiterer Tipp.
        .allowsHitTesting(done == nil)
        #if DEBUG
        .task { await shot() }
        #endif
        .sheet(isPresented: $pickingDate) {
            DayPicker(title: T("pad.date"), date: $date, through: store.today)
        }
        .sheet(isPresented: $addsCategory) { OwnCategoryView { fresh = $0 } }
        .mrAsksDiscard($asksDiscard) { dismiss() }
        .onChange(of: noteFocused) { _, focused in if !focused && !opensNote { writesNote = false } }
    }

    #if DEBUG
    /// Bildschirmfotos: Notiz öffnen oder gebucht zeigen, sobald die Seite steht, wie beim Antippen.
    private func shot() async {
        let values = UserDefaults.standard
        let twice = values.bool(forKey: "shotTwice")
        guard twice || values.string(forKey: "shotNote") != nil || values.bool(forKey: "shotSaved") else { return }
        try? await Task.sleep(nanoseconds: 1_200_000_000)
        if twice {
            // Nur im Test: zwei Finger lassen zwei Felder im selben Augenblick los.
            save(.groceries)
            save(.leisure)
            return
        }
        if values.bool(forKey: "shotSaved") { done = state(.groceries) } else { writesNote = true }
    }
    #endif

    /// Alle Zahlen und Felder, wie sie vor dem Buchen dastehen.
    private func state(_ category: Category) -> Done {
        Done(category: category, now: store.summary(), then: store.summary(adding: amount ?? 0, income: income, on: date), categories: categories,
             level: income || large ? nil : store.padLevel(category, booking: amount ?? 0, on: date))
    }

    private var top: some View {
        let now = done?.now ?? store.summary()
        let then = done?.then ?? store.summary(adding: amount ?? 0, income: income, on: date)
        return VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: 0) {
                MRHead {
                    MRTwin(first: T("pad.expense"), second: T("pad.income"), onSecond: $income)
                } icons: {
                    MRHeadButton(glyph: .close, label: T("common.cancel"), id: "cancel") {
                        if text.isEmpty && note.trimmed.isEmpty { dismiss() } else { asksDiscard = true }
                    }
                }
                amountLine.padding(.top, 12)
            }
            .padding(.horizontal, MRGrid.margin)
            if writesNote {
                noteLine.padding(.horizontal, MRGrid.margin).padding(.top, 16)
            } else if now.income > 0 {
                if !large {
                    SpendCurveView(preview: SpendPreview(before: now, after: then), height: curveHeight,
                                   lastDay: store.currentMonth.lastDay, currency: store.currency)
                        // Kleines iPhone: Unter den Ziffern ist Luft, sie gehört der Kurve.
                        .padding(.top, MRGrid.isSmall ? -10 : 4)
                }
                AfterLine(now: now, then: then, isEmpty: !ready, currency: store.currency, isShort: true)
                    .padding(.horizontal, MRGrid.margin)
                    .padding(.top, 8)
            }
            VStack(alignment: .leading, spacing: 0) {
                if large {
                    if !writesNote { noteButton.padding(.vertical, 8) }
                } else {
                    let space: CGFloat = MRGrid.isSmall ? 8 : 12
                    if !writesNote { MRRule().padding(.top, space) }
                    question.padding(.top, writesNote ? 16 : space)
                }
            }
            .padding(.horizontal, MRGrid.margin)
        }
        .padding(.top, MRGrid.top)
    }

    /// Eine Einnahme hat nur eine Reihe Felder: Der Platz der zweiten gehört dann der Kurve.
    private var curveHeight: CGFloat {
        if income { return MRGrid.isSmall ? 120 : 172 }
        return MRGrid.isSmall ? 80 : 112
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
            Button(T("day.yesterday")) { date = Calendar.app.date(byAdding: .day, value: -1, to: store.today) ?? store.today }
            Button(T("pad.pick")) { pickingDate = true }
        } label: {
            MRValue(text: date.near(store.today)).lineLimit(1).fixedSize().mrTap(11, 8)
        }
        .accessibilityLabel(T("pad.date") + ": " + date.near(store.today))
    }

    // MARK: Wofür und Notiz

    /// „Antippen bucht 23,40 €“, rechts die Notiz.
    private var question: some View {
        HStack(alignment: .firstTextBaseline, spacing: 0) {
            headline
            Spacer(minLength: 12)
            if !writesNote { noteButton }
        }
    }

    /// Ohne Betrag „Wofür?  erst Betrag eingeben“. Mit Betrag sagt die Zeile, was der Tipp auf ein Feld tut, danach, dass es geschehen ist.
    @ViewBuilder
    private var headline: some View {
        if let amount, amount > 0 {
            Text(T(done == nil ? "pad.tapToSave" : "undo.booked", amount.money(store.currency))).mr(large ? .noteStrong : .strong)
                .foregroundStyle(MR.ink).mrWrap()
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(T("pad.what")).mr(.strong).foregroundStyle(MR.ink).lineLimit(1).fixedSize()
                Text(T("pad.amountFirst")).mr(.note).foregroundStyle(missingAmount ? MR.over : MR.sub).mrWrap()
            }
        }
    }

    private var noteButton: some View {
        Button {
            writesNote = true
        } label: {
            if note.trimmed.isEmpty {
                MRInlineLink(T("edit.note"))
            } else {
                Text(note).mr(.link).foregroundStyle(MR.ink).lineLimit(1).frame(maxWidth: large ? CGFloat.infinity : 110, alignment: large ? .leading : .trailing)
                    .fixedSize(horizontal: false, vertical: true).mrTap(12, 8)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(note.trimmed.isEmpty ? T("edit.note") : T("edit.note") + ": " + note)
        .accessibilityIdentifier("note")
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
                    .onSubmit { writesNote = false }
                    .task { await openNoteKeyboard() }
                    .frame(maxWidth: large ? CGFloat.infinity : MRGrid.inner * 0.66)
                    .frame(height: MRType.text.metrics(typeSize).line)
            }
            // Ein Tipp irgendwo in die Zeile holt die Tastatur, falls sie einmal ausbleibt.
            .onTapGesture { noteFocused = true }
            MRRule()
        }
    }

    /// Erst wenn die Zifferntastatur weg ist und die Zeile steht: Vorher blieb die Tastatur aus (N3). Hat das Feld sie dann noch nicht,
    /// wird nachgefasst; bleibt sie ganz aus, steht die Zeile weiter da und ein Tipp holt sie.
    private func openNoteKeyboard() async {
        opensNote = true
        defer { opensNote = false }
        for _ in 0..<3 {
            await MRKeyboard.settle()
            if Task.isCancelled || !writesNote { return }
            if !noteFocused { noteFocused = true }
        }
    }

    // MARK: Kategorie

    private var categories: [Category] {
        if income { return [.income, .other] }
        guard let fresh, store.ownCategories.contains(fresh) else { return store.padCategories }
        return ([fresh] + store.padCategories).uniqued()
    }

    private static let gap: CGFloat = 8
    private var tileHeight: CGFloat { large ? 60 : MRGrid.isSmall ? 44 : 56 }

    /// Zwei Reihen gleich breiter Felder, alle ganz zu sehen; was nicht hineinpasst, steht hinter „Mehr“. Keines ist vorausgewählt.
    private var tiles: some View {
        let all = done?.categories ?? categories
        let columns = min(large ? 2 : 3, all.count)
        let (shown, more) = PadTiles.split(all, columns: columns)
        let width = PadTiles.width(columns: columns, inner: MRGrid.inner, gap: Self.gap)
        return LazyVGrid(columns: Array(repeating: GridItem(.fixed(width), spacing: Self.gap), count: columns), alignment: .leading, spacing: Self.gap) {
            ForEach(shown, id: \.self) { tile($0, width) }
            if !more.isEmpty { moreTile(more, width) }
        }
        .padding(.horizontal, MRGrid.margin)
        .padding(.top, Self.gap)
    }

    private func tile(_ category: Category, _ width: CGFloat) -> some View {
        let isDone = done?.category == category
        let level = isDone ? done?.level : income || large ? nil : store.padLevel(category, adding: amount ?? 0, on: date)
        return Button { save(category) } label: {
            face(category.title, detail: level.map { $0.rest(store.currency) }, isOver: level?.isOver ?? false, isDone: isDone, width)
        }
        .buttonStyle(.plain)
        .accessibilityHint(T(ready ? "pad.saveHint" : "pad.amountFirst"))
    }

    /// Die übrigen Kategorien als Liste, mit dem Rest im Topf wie auf den Feldern; ein Tipp darin bucht genauso.
    private func moreTile(_ more: [Category], _ width: CGFloat) -> some View {
        let hit = done.flatMap { more.contains($0.category) ? $0.category : nil }
        return Menu {
            ForEach(more, id: \.self) { category in
                Button { save(category) } label: {
                    Text(category.title)
                    if let level = store.padLevel(category, adding: amount ?? 0, on: date) { Text(level.rest(store.currency)) }
                }
            }
            Divider()
            Button(T("cat.own.add")) { addsCategory = true }
        } label: {
            face(hit?.title ?? T("pad.more"), detail: hit == nil ? nil : done?.level?.rest(store.currency), isOver: false, isDone: hit != nil, opens: hit == nil, width)
        }
        .buttonStyle(.plain)
        .accessibilityHint(T(ready ? "pad.saveHint" : "pad.amountFirst"))
        .accessibilityIdentifier("moreCategories")
    }

    /// Ein Feld: Name und Rest im Topf. Ohne Betrag nur ein Rand, denn der Rest ist gerade vor dem Kauf die nützlichste Auskunft; mit
    /// Betrag violett wie jeder Verweis; gebucht voll mit Haken und dem neuen Rest. „63,75 € zu viel“ steht in Rot, sobald der Betrag den
    /// Topf sprengt, im vollen Feld weiß.
    private func face(_ name: String, detail: String?, isOver: Bool, isDone: Bool, opens: Bool = false, _ width: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: 14, style: .circular)
        let color = isDone ? MR.onBtn : ready ? MR.ac : MR.ink
        return VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 4) {
                Text(name).mr(large ? .note : .link)
                    // Zwei Wörter dürfen umbrechen, wenn darunter nichts steht; ein langes Wort wird kleiner, nie getrennt.
                    .lineLimit(detail == nil && !isDone && !large && name.contains(" ") ? 2 : 1)
                    .minimumScaleFactor(0.55)
                if opens { MRIcon(glyph: .chevronDown, size: 16, large: 24, lineWidth: 1.9) }
            }
            if isDone, let detail {
                HStack(spacing: 0) {
                    MRIcon(glyph: .check, size: 16, lineWidth: 2.6).padding(.leading, -3)
                    Text(detail).mr(.note).lineLimit(1).minimumScaleFactor(0.45)
                }
            } else if isDone {
                MRIcon(glyph: .check, size: 18, large: 24, lineWidth: 2.4)
            } else if let detail {
                Text(detail).mr(.note).foregroundStyle(isOver ? MR.over : MR.sub).lineLimit(1)
                    // Kleiner wird nur, was fünfstellig zu viel ist: Ein Betrag wird nie abgeschnitten.
                    .minimumScaleFactor(isOver ? 0.5 : 0.7)
            }
        }
        .foregroundStyle(color)
        .multilineTextAlignment(.leading)
        .frame(width: width - 16, height: tileHeight, alignment: .leading)
        .padding(.horizontal, 8)
        .background(isDone ? MR.btn : ready ? MR.tint : MR.bg, in: shape)
        .overlay { shape.strokeBorder(ready ? Color.clear : MR.line, lineWidth: 1) }
        .contentShape(Rectangle())
    }

    private func save(_ category: Category) {
        // Der zweite von zwei fast gleichzeitigen Tipps kommt noch an, bevor die Seite gesperrt ist: Er bucht nichts.
        guard done == nil else { return }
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
        let cal = Calendar.app
        let time = cal.dateComponents([.hour, .minute], from: store.today)
        let when = cal.date(bySettingHour: time.hour ?? 12, minute: time.minute ?? 0, second: 0, of: date) ?? date
        let entry = Entry(amount: value, isIncome: income, category: category, date: when, note: note.trimmed, source: .hand)
        let before = state(category)
        // Gebucht wird sofort, nur das Schließen wartet einen Augenblick auf den Haken.
        store.add(entry)
        done = before
        Haptics.success()
        // Nur ein Haken ist auf einen Blick erfasst, der neue Rest will gelesen sein.
        let pause: UInt64 = before.level == nil ? 350_000_000 : 900_000_000
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: pause)
            onSaved(entry)
        }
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
            .frame(height: MRGrid.isSmall ? 44 : large ? 48 : 54)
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

/// Aufteilung der Kategorien auf zwei Reihen Felder, ohne Ansicht, damit sie prüfbar ist.
enum PadTiles {
    /// Passt alles, steht alles da; sonst gehört das letzte Feld „Mehr“ mit dem ganzen Rest.
    static func split(_ all: [Category], columns: Int) -> (shown: [Category], more: [Category]) {
        let places = columns * 2
        guard all.count > places else { return (all, []) }
        return (Array(all.prefix(places - 1)), Array(all.dropFirst(places - 1)))
    }

    static func width(columns: Int, inner: CGFloat, gap: CGFloat) -> CGFloat {
        (inner - CGFloat(columns - 1) * gap) / CGFloat(max(columns, 1))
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
