import SwiftUI
import UniformTypeIdentifiers
import PhotoCore

/// Ein gelesener Kontoauszug, noch nichts davon ist gebucht.
struct StatementDraft {
    let fileName: String
    var suggestions: [StatementSuggestion]
    /// Regelmäßige Abbuchungen, die noch nicht unter „Fix“ stehen. Ohne Antippen geschieht nichts.
    var recurring: [RecurringCost] = []

    static let types: [UTType] = [.commaSeparatedText, .tabSeparatedText, .plainText, .xml, .data]

    /// Liest die Datei auf dem iPhone, abseits der Oberfläche.
    static func load(_ url: URL, entries: [Entry], fixed: [FixedCost], currency: String, monthStartDay: Int) async throws -> StatementDraft {
        try await Task.detached(priority: .userInitiated) {
            let open = url.startAccessingSecurityScopedResource()
            defer { if open { url.stopAccessingSecurityScopedResource() } }
            let rows = try StatementReader.read(Data(contentsOf: url))
            let list = StatementMatcher.suggestions(rows, entries: entries, fixed: fixed, currency: currency, monthStartDay: monthStartDay)
            return StatementDraft(fileName: url.lastPathComponent, suggestions: list,
                                  recurring: RecurringFinder.find(list, entries: entries, fixed: fixed))
        }.value
    }

    static func text(for error: Error) -> String {
        switch error as? StatementReader.Failure {
        case .pdf: return T("statement.error.pdf")
        case .zip: return T("statement.error.zip")
        case .cut: return T("statement.error.cut")
        case .tooLarge: return T("statement.error.large")
        case .noTable, .empty: return T("statement.error.format")
        // Gar nicht erst gelesen, etwa weil die Datei noch in iCloud liegt.
        case nil: return T("statement.error.open")
        }
    }

    /// Kategorie ändern: gilt für alle Umsätze desselben Geschäfts in dieser Datei.
    mutating func setCategory(_ category: Category, for id: String) {
        guard let i = suggestions.firstIndex(where: { $0.id == id }) else { return }
        let name = suggestions[i].row.name
        for k in suggestions.indices where k == i || (!name.isEmpty && suggestions[k].row.name == name && !suggestions[k].isIncome) {
            if k != i, suggestions[k].match != .new { continue }
            suggestions[k].category = category
        }
    }

    // MARK: Fragen

    /// Womit sich diese Frage beantworten lässt: Was in einer anderen Zeile schon gewählt ist, fehlt hier.
    func options(for id: String) -> [StatementSuggestion.Option] {
        guard let s = suggestions.first(where: { $0.id == id }), let question = s.question else { return [] }
        let taken = Set(suggestions.compactMap { other -> String? in
            guard other.id != id, case .belongs(let option, _) = other.answer else { return nil }
            return option.id
        })
        return question.options.filter { !taken.contains($0.id) }
    }

    /// Antworten, ändern oder mit `nil` zurücknehmen.
    mutating func reply(_ answer: StatementSuggestion.Answer?, to id: String) {
        guard let i = suggestions.firstIndex(where: { $0.id == id }) else { return }
        suggestions[i].reply(answer)
    }

    /// Fragen ohne Antwort und „vielleicht schon da“ ohne Haken: Sie werden nicht gebucht und kommen beim nächsten Einlesen wieder.
    var open: Int { suggestions.filter { $0.isOpen || ($0.match == .maybe && !$0.isOn) }.count }

    // MARK: Übernehmen

    /// Gehört eine Zeile zu neuen Fixkosten, die angetippt sind, bezahlt sie deren Termin und zählt nicht doppelt.
    var chosen: [Entry] {
        let new = adopted
        return suggestions.filter(\.isOn).map { s in
            var entry = s.entry
            if let item = new.first(where: { $0.rows[s.id] != nil }) {
                entry.fixedID = item.cost.id
                entry.fixedDue = item.rows[s.id]
                entry.source = .fixed
            }
            return entry
        }
    }

    /// Angetippte neue Fixkosten.
    var adopted: [RecurringCost] { recurring.filter(\.isOn) }

    /// Die Fixkosten-Zeile, mit der Kategorie, die in der Liste gewählt ist.
    func cost(of item: RecurringCost) -> FixedCost {
        var cost = item.cost
        if let row = suggestions.first(where: { item.rows[$0.id] != nil }) { cost.category = row.category }
        return cost
    }

    mutating func toggle(_ item: RecurringCost) {
        guard let i = recurring.firstIndex(where: { $0.id == item.id }) else { return }
        recurring[i].isOn.toggle()
    }

    /// Neue Abbuchungstage, je Fixkosten-Zeile höchstens einer (der jüngste).
    var dayMoves: [StatementSuggestion.DayMove] {
        let moves = suggestions.compactMap(\.dayMove).sorted { $0.to > $1.to }
        var seen: Set<UUID> = []
        return moves.filter { seen.insert($0.cost).inserted }
    }

    /// „Ja“ zu etwas, das schon von Hand abgehakt ist: keine neue Buchung, aber der Betrag der Bank gilt.
    var paid: [(option: StatementSuggestion.Option, amount: Decimal, key: String)] {
        suggestions.compactMap { s in
            guard case .belongs(let option, _) = s.answer, option.isPaid else { return nil }
            return (option: option, amount: abs(s.row.amount), key: s.id)
        }
    }

    // MARK: Abschnitte

    /// Oben: alles mit Frage (es behält seinen Platz, auch beantwortet) und was vielleicht schon da ist.
    var asked: [StatementSuggestion] { suggestions.filter { $0.question != nil || $0.match == .maybe } }
    var fresh: [StatementSuggestion] { suggestions.filter { $0.question == nil && $0.match != .maybe && !$0.isKnown } }
    var known: [StatementSuggestion] { suggestions.filter { $0.question == nil && $0.isKnown } }

    /// Zahlen über der Liste; Beantwortetes zählt sofort mit.
    var newCount: Int { suggestions.filter { !$0.isKnown && !$0.isDoubtful }.count }
    var doubtfulCount: Int { suggestions.filter(\.isDoubtful).count }
    var knownCount: Int { suggestions.filter(\.isKnown).count }

    /// Keine einzige Zeile mit Namen: Die Überschriften dieser Bank sind unbekannt.
    var hasNoNames: Bool { !suggestions.isEmpty && suggestions.allSatisfy { $0.row.name.isEmpty } }
}

extension StatementSuggestion {
    /// Schon da oder nicht übernehmbar.
    var isKnown: Bool {
        switch match {
        case .new, .fixed, .maybe, .ask: return false
        case .imported, .booked, .currency: return true
        }
    }

    var isDoubtful: Bool {
        switch match {
        case .maybe, .ask: return true
        case .new, .fixed, .imported, .booked, .currency: return false
        }
    }

    var title: String { row.name.isEmpty ? T("statement.noName") : row.name }

    /// Die Frage zu dieser Zeile, mit den Verträgen, die noch zur Wahl stehen.
    static func ask(_ question: Question, _ options: [Option]) -> String {
        if question.isIncome { return T("statement.ask.income") }
        return options.count == 1 ? T("statement.ask.cost", options[0].name) : T("statement.ask.which")
    }

    /// Was mit der Zeile geschieht: „Gehalt, zählt nicht doppelt“, „schon gebucht: Internet“, sonst die Kategorie.
    var result: String {
        let day = dayMove.map { ", " + T("statement.newDay", $0.to.dayNumber) } ?? ""
        switch match {
        case .new, .ask: return category.title
        case .fixed(_, _, let name): return (name == row.name ? T("statement.fixedSame") : T("statement.isFixed", name)) + day
        case .maybe: return T("statement.maybe")
        case .imported: return T("statement.imported")
        case .booked(let name): return T("statement.booked", name) + day
        case .currency(let code): return T("statement.currency", code)
        }
    }
}

/// Kontoauszug prüfen: jede Zeile abwählbar, Kategorie änderbar, Fragen zuerst und ohne Haken. Gebucht wird erst mit dem Knopf unten.
struct StatementReviewView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var draft: StatementDraft
    /// Umsatz, zu dem gerade gefragt wird.
    @State private var asking: StatementSuggestion?
    @State private var asksDiscard = false
    @State private var isBooked = false
    private let start: StatementDraft
    private let today: Date
    private let onBook: (StatementDraft) -> Void

    init(draft: StatementDraft, today: Date, onBook: @escaping (StatementDraft) -> Void) {
        _draft = State(initialValue: draft)
        start = draft
        self.today = today
        self.onBook = onBook
    }

    private var large: Bool { typeSize.isAccessibilitySize }

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    MRCloseHead(title: T("statement.title"), label: T("common.cancel"), onClose: close)
                    Text(large ? shortSummary : summary.mrTied).mr(.text).foregroundStyle(MR.sub).mrWrap().padding(.top, 4)
                        .accessibilityLabel(summary)
                    if draft.hasNoNames {
                        Text(T("statement.noNames")).mr(.note).foregroundStyle(MR.sub).mrWrap().padding(.top, 8)
                    }
                    section(T(draft.doubtfulCount == 0 ? "statement.answered" : "statement.check"), draft.asked)
                    // Größte Schrift: Der Hinweis rollt mit den Fragen, sonst nähme er ihnen den Platz.
                    if large && draft.open > 0 {
                        Text(T("statement.open", String(draft.open)).mrTied).mr(.note).foregroundStyle(MR.sub).mrWrap().padding(.bottom, 8)
                    }
                    repeating
                    section(T("statement.new"), draft.fresh)
                    section(T("statement.known"), draft.known)
                }
                .padding(.horizontal, MRGrid.margin)
                .padding(.top, MRGrid.top)
                .padding(.bottom, 16)
            }
            foot
        }
        .mrScreen()
        .sheet(item: $asking) { s in
            StatementQuestionView(suggestion: s, options: draft.options(for: s.id), currency: store.currency, today: today,
                                  setCategory: { draft.setCategory($0, for: s.id) }, reply: { reply($0, to: s.id) })
        }
        .onChange(of: draft.open) { _, open in
            guard open > 0 else { return }
            UIAccessibility.post(notification: .announcement, argument: T("statement.open", String(open)))
        }
        .task { await shotAsk() }
        .mrAsksDiscard($asksDiscard) { dismiss() }
    }

    /// Beantwortete Fragen und gewählte Kategorien sind Arbeit: Das Kreuz fragt erst nach.
    private func close() {
        if draft.suggestions == start.suggestions && draft.recurring == start.recurring { dismiss() } else { asksDiscard = true }
    }

    /// Ein zweiter Tipp, bevor die Seite zu ist, bucht nichts noch einmal.
    private func book() {
        guard !isBooked else { return }
        isBooked = true
        onBook(draft)
    }

    /// Nur für Bildschirmfotos: Frage öffnen (`-shotAsk 1`, 0 = erste Frage).
    private func shotAsk() async {
        guard UserDefaults.standard.object(forKey: "shotAsk") != nil else { return }
        try? await Task.sleep(nanoseconds: 900_000_000)
        let list = draft.asked.filter { $0.question != nil }
        let index = UserDefaults.standard.integer(forKey: "shotAsk")
        if list.indices.contains(index) { asking = list[index] }
    }

    private var summary: String {
        draft.doubtfulCount == 0 ? T("statement.found", draft.newCount, draft.knownCount)
            : T("statement.foundCheck", draft.newCount, draft.doubtfulCount, draft.knownCount)
    }

    /// Größte Schrift: Der Rest steht im Hinweis unter den Fragen und in den Abschnitten.
    private var shortSummary: String {
        draft.doubtfulCount == 0 ? summary.mrTied : T("statement.foundShort", draft.newCount, draft.doubtfulCount)
    }

    // MARK: Fuß

    private var foot: some View {
        let count = draft.chosen.count
        let nothing = count == 0 && draft.dayMoves.isEmpty && draft.paid.isEmpty && draft.adopted.isEmpty
        let title = nothing ? T("statement.none") : count == 0 ? T("common.save") : T("statement.book", count)
        return MRFoot {
            if draft.open > 0 && !large { MRCenteredNote(text: T("statement.open", String(draft.open))).padding(.bottom, 10) }
            Button(action: book) { Text(title) }
                .buttonStyle(MRButtonStyle())
                .disabled(nothing)
                .accessibilityIdentifier("bookStatement")
        }
    }

    // MARK: Zeilen

    @ViewBuilder
    private func section(_ title: String, _ list: [StatementSuggestion]) -> some View {
        if !list.isEmpty {
            MRSectionHead(title: title).padding(.top, 16).padding(.bottom, 4)
            ForEach(list) { row($0) }
        }
    }

    /// Regelmäßige Abbuchungen: ein Tipp auf die Zeile nimmt sie als Fixkosten auf.
    @ViewBuilder
    private var repeating: some View {
        if !draft.recurring.isEmpty {
            MRSectionHead(title: T("statement.recurring")).padding(.top, 16).padding(.bottom, 4)
            Text(T("statement.recurring.hint").mrTied).mr(.note).foregroundStyle(MR.sub).mrWrap()
            ForEach(draft.recurring) { recurringRow($0) }
        }
    }

    private func recurringRow(_ item: RecurringCost) -> some View {
        let price = Text(item.cost.amount.signedMoney(store.currency, income: false)).mr(.amount).foregroundStyle(MR.ink).lineLimit(1).fixedSize()
        let facts = T("rhythm.\(item.cost.rhythm.rawValue)") + ", " + T("setup.day", item.day) + " · " + T("statement.recurring.count", item.count)
        return Button {
            draft.toggle(item)
            Haptics.tick()
        } label: {
            HStack(alignment: .top, spacing: large ? 14 : 12) {
                MRCircle(isOn: item.isOn)
                VStack(alignment: .leading, spacing: 0) {
                    HStack(alignment: .firstTextBaseline, spacing: 12) {
                        Text(item.cost.name).mr(.text).foregroundStyle(MR.ink).lineLimit(large ? 5 : 3).mrWrap()
                        if !large {
                            Spacer(minLength: 0)
                            price
                        }
                    }
                    Text(facts).mr(.note).foregroundStyle(MR.sub).mrWrap()
                    if large { price }
                }
            }
            .padding(.vertical, large ? 16 : 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(item.isOn ? [.isButton, .isSelected] : .isButton)
        .accessibilityIdentifier("recurring")
    }

    private func row(_ s: StatementSuggestion) -> some View {
        HStack(alignment: .top, spacing: large ? 14 : 12) {
            check(s)
            VStack(alignment: .leading, spacing: 0) {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text(s.title).mr(.text).foregroundStyle(quiet(s) ? MR.sub : MR.ink).lineLimit(large ? 5 : 3).mrWrap()
                    if !large {
                        Spacer(minLength: 0)
                        amount(s)
                    }
                }
                detail(s)
                if large { amount(s) }
            }
        }
        .padding(.vertical, large ? 16 : 10)
    }

    private func quiet(_ s: StatementSuggestion) -> Bool { s.question == nil && s.isKnown }

    private func amount(_ s: StatementSuggestion) -> some View {
        Text(money(s)).mr(.amount).foregroundStyle(quiet(s) ? MR.sub : s.isIncome ? MR.ok : MR.ink).lineLimit(1).fixedSize()
    }

    private func money(_ s: StatementSuggestion) -> String {
        var code = store.currency
        if case .currency(let other) = s.match { code = other }
        return abs(s.row.amount).signedMoney(code, income: s.isIncome)
    }

    /// Haken zum Übernehmen. Schon Gebuchtes zeigt nur den Haken, andere Währungen nichts: Sie ließen sich nur falsch buchen.
    @ViewBuilder
    private func check(_ s: StatementSuggestion) -> some View {
        if s.question != nil, s.isKnown {
            MRTick()
        } else if case .currency = s.match {
            Color.clear.frame(width: large ? 38 : 26, height: 1).accessibilityHidden(true)
        } else {
            Button { toggle(s) } label: { knownCircle(s).mrTap(10, 9) }
                .buttonStyle(.plain)
                .accessibilityLabel(s.title + ", " + money(s))
                .accessibilityValue(T(s.isOn ? "common.yes" : "common.no"))
        }
    }

    /// „Schon da“ hat keinen sichtbaren Kreis; ein Tipp daneben nimmt die Zeile trotzdem noch dazu.
    @ViewBuilder
    private func knownCircle(_ s: StatementSuggestion) -> some View {
        if quiet(s) && !s.isOn {
            Color.clear.frame(width: large ? 38 : 26, height: large ? 38 : 26)
        } else {
            MRCircle(isOn: s.isOn)
        }
    }

    /// Tag und was daraus wird; violett mit Pfeil, was sich antippen lässt: Frage, Antwort oder Kategorie.
    @ViewBuilder
    private func detail(_ s: StatementSuggestion) -> some View {
        let day = s.row.date.day(today)
        if let question = s.question {
            let text = s.isOpen ? StatementSuggestion.ask(question, draft.options(for: s.id)) : s.result
            Button { asking = s } label: { line(day, text, opens: true) }
                .buttonStyle(.plain)
                .accessibilityLabel(s.title + ", " + money(s) + ", " + text)
        } else if s.match == .new {
            Menu {
                ForEach(s.isIncome ? [Category.income, .other] : store.spendingCategories) { c in Button(c.title) { draft.setCategory(c, for: s.id) } }
            } label: { line(day, s.result, opens: true) }
                .accessibilityLabel(day + ", " + s.result)
        } else {
            line(day, s.result, opens: false)
        }
    }

    private func line(_ day: String, _ text: String, opens: Bool) -> some View {
        let first = Text(verbatim: day + " · ").foregroundStyle(MR.sub)
        let second = opens ? (Text(verbatim: text) + MRInline.chevron(typeSize)).foregroundStyle(MR.ac) : Text(verbatim: text).foregroundStyle(MR.sub)
        return (first + second).mr(.note).mrWrap().mrTap(13)
    }

    // MARK: Wirkung

    private func reply(_ answer: StatementSuggestion.Answer?, to id: String) {
        draft.reply(answer, to: id)
        Haptics.tick()
        guard answer != nil, let s = draft.suggestions.first(where: { $0.id == id }) else { return }
        UIAccessibility.post(notification: .announcement, argument: s.result)
    }

    private func toggle(_ s: StatementSuggestion) {
        // Erst die Frage beantworten, dann zählt die Zeile.
        if s.isOpen {
            asking = s
            return
        }
        guard let i = draft.suggestions.firstIndex(where: { $0.id == s.id }) else { return }
        draft.suggestions[i].isOn.toggle()
        Haptics.tick()
    }
}

/// Eine Frage zu einem Umsatz: alle passenden Verträge zur Wahl, dazu „kommt extra dazu“. Jede Antwort lässt sich ändern und zurücknehmen.
struct StatementQuestionView: View {
    let suggestion: StatementSuggestion
    let options: [StatementSuggestion.Option]
    let currency: String
    let today: Date
    let setCategory: (Category) -> Void
    let reply: (StatementSuggestion.Answer?) -> Void
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Gewählt: ein Vertrag oder „extra“; `nil` = noch nichts.
    private enum Choice: Equatable { case option(String), extra }
    @State private var choice: Choice?
    @State private var movesDay: Bool
    @State private var category: Category

    init(suggestion: StatementSuggestion, options: [StatementSuggestion.Option], currency: String, today: Date,
         setCategory: @escaping (Category) -> Void, reply: @escaping (StatementSuggestion.Answer?) -> Void) {
        self.suggestion = suggestion
        self.options = options
        self.currency = currency
        self.today = today
        self.setCategory = setCategory
        self.reply = reply
        _category = State(initialValue: suggestion.category)
        var choice: Choice?
        var moves = false
        switch suggestion.answer {
        case nil: break
        case .extra: choice = .extra
        case .belongs(let option, movesDay: let wanted):
            choice = .option(option.id)
            moves = wanted
        }
        _choice = State(initialValue: choice)
        _movesDay = State(initialValue: moves)
    }

    private var isIncome: Bool { suggestion.isIncome }

    private var title: String {
        suggestion.question.map { StatementSuggestion.ask($0, options) } ?? ""
    }

    private var subtitle: String {
        [suggestion.title, suggestion.row.date.day(today), abs(suggestion.row.amount).signedMoney(currency, income: isIncome)].joined(separator: " · ")
    }

    var body: some View {
        MRSheetPage(fits: true) {
            MRCloseHead(title: title) { dismiss() }
            Text(subtitle).mr(.text).foregroundStyle(MR.sub).mrWrap().padding(.top, 4).padding(.bottom, 12)
            ForEach(options) { option in
                if option.id != options.first?.id { MRRule() }
                optionRow(option)
            }
            if !options.isEmpty { MRRule() }
            extraRow
            MRRule()
            Text(T("statement.ask.hint").mrTied).mr(.link).foregroundStyle(MR.sub).mrWrap().padding(.top, 12)
            if suggestion.answer != nil {
                Button {
                    reply(nil)
                    dismiss()
                } label: { MRLink(T("statement.ask.undo")) }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("undoAnswer")
                    .padding(.top, 4)
            }
            Color.clear.frame(height: (options.count == 1 ? 49 : 40) + (MRGrid.isSmall ? 22 : 0))
        } foot: {
            MRFoot(line: false) {
                Button(action: done) { Text(T("common.done")) }
                    .buttonStyle(MRButtonStyle())
                    .disabled(choice == nil)
                    .accessibilityIdentifier("answer")
            }
        }
    }

    private func optionRow(_ option: StatementSuggestion.Option) -> some View {
        let on = choice == .option(option.id)
        let single = options.count == 1
        let name = isIncome ? T("statement.ask.income.yes") : single ? T("statement.ask.cost.yes") : option.name
        let facts = option.amount.money(currency) + ", " + T("setup.day", option.due.dayNumber)
        return VStack(alignment: .leading, spacing: 0) {
            pick(.option(option.id), on: on, name: name, note: single ? option.name + ", " + facts : facts)
            if on && option.offersDay {
                Toggle(isOn: $movesDay) {
                    Text(T("statement.ask.day", String(suggestion.row.date.dayNumber))).mr(.link).foregroundStyle(MR.ink).mrWrap()
                }
                .toggleStyle(MRToggleStyle())
                .padding(.leading, typeSize.isAccessibilitySize ? 52 : 38)
                .padding(.top, 2)
                .padding(.bottom, 14)
            }
        }
    }

    /// „Nein, kommt extra dazu“; dann lässt sich gleich die Kategorie wählen.
    private var extraRow: some View {
        let on = choice == .extra
        return VStack(alignment: .leading, spacing: 0) {
            pick(.extra, on: on, name: T("statement.ask.extra"), note: nil)
            if on {
                Menu {
                    ForEach(isIncome ? [Category.income, .other] : store.spendingCategories) { c in Button(c.title) { category = c } }
                } label: {
                    MRRow(padding: 0, largePadding: 0) {
                        Text(T("receipt.category")).mr(.link).foregroundStyle(MR.ink)
                    } value: { MRValue(text: category.title, type: .link) }
                }
                .padding(.leading, typeSize.isAccessibilitySize ? 52 : 38)
                .padding(.bottom, 12)
            }
        }
    }

    private func pick(_ new: Choice, on: Bool, name: String, note: String?) -> some View {
        Button {
            choice = new
            Haptics.tick()
        } label: {
            HStack(spacing: typeSize.isAccessibilitySize ? 14 : 12) {
                MRCircle(isOn: on)
                VStack(alignment: .leading, spacing: 0) {
                    Text(name).mr(.text).foregroundStyle(MR.ink)
                    if let note { Text(note).mr(.note).foregroundStyle(MR.sub) }
                }
                .mrWrap()
                Spacer(minLength: 0)
            }
            .padding(.vertical, note == nil ? 13 : 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? [.isButton, .isSelected] : .isButton)
    }

    private func done() {
        switch choice {
        case nil: return
        case .extra:
            reply(.extra)
            if category != suggestion.category { setCategory(category) }
        case .option(let id):
            guard let option = options.first(where: { $0.id == id }) else { return }
            reply(.belongs(option, movesDay: movesDay && option.offersDay))
        }
        dismiss()
    }
}
