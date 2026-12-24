import SwiftUI
import UniformTypeIdentifiers
import PhotoCore

/// Ein gelesener Kontoauszug, noch nichts davon ist gebucht.
struct StatementDraft {
    let fileName: String
    var suggestions: [StatementSuggestion]

    static let types: [UTType] = [.commaSeparatedText, .tabSeparatedText, .plainText, .xml, .data]

    /// Liest die Datei auf dem iPhone, abseits der Oberfläche.
    static func load(_ url: URL, entries: [Entry], fixed: [FixedCost], currency: String, monthStartDay: Int) async throws -> StatementDraft {
        try await Task.detached(priority: .userInitiated) {
            let open = url.startAccessingSecurityScopedResource()
            defer { if open { url.stopAccessingSecurityScopedResource() } }
            let rows = try StatementReader.read(Data(contentsOf: url))
            let list = StatementMatcher.suggestions(rows, entries: entries, fixed: fixed, currency: currency, monthStartDay: monthStartDay)
            return StatementDraft(fileName: url.lastPathComponent, suggestions: list)
        }.value
    }

    static func text(for error: Error) -> String {
        switch error as? StatementReader.Failure {
        case .pdf: return T("statement.error.pdf")
        case .zip: return T("statement.error.zip")
        case .cut: return T("statement.error.cut")
        case .tooLarge: return T("statement.error.large")
        case .noTable, .empty, nil: return T("statement.error.format")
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

    var chosen: [Entry] { suggestions.filter(\.isOn).map(\.entry) }
    /// Neue Abbuchungstage, je Fixkosten-Zeile höchstens einer (der jüngste).
    var dayMoves: [StatementSuggestion.DayMove] {
        let moves = suggestions.compactMap(\.dayMove).sorted { $0.to > $1.to }
        var seen: Set<UUID> = []
        return moves.filter { seen.insert($0.cost).inserted }
    }
    var fresh: [StatementSuggestion] { suggestions.filter { !$0.isKnown && !$0.isDoubtful } }
    /// Braucht einen Blick des Nutzers, bevor es zählt.
    var doubtful: [StatementSuggestion] { suggestions.filter(\.isDoubtful) }
    /// Keine einzige Zeile mit Namen: Die Überschriften dieser Bank sind unbekannt.
    var hasNoNames: Bool { !suggestions.isEmpty && suggestions.allSatisfy { $0.row.name.isEmpty } }
    var known: [StatementSuggestion] { suggestions.filter(\.isKnown) }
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
}

/// Kontoauszug prüfen: jede Zeile abwählbar, Kategorie änderbar, Zweifelhaftes zuerst und ohne Haken. Gebucht wird erst mit dem Knopf unten.
struct StatementReviewView: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State var draft: StatementDraft
    /// Umsatz, zu dem gerade gefragt wird.
    @State private var asking: StatementSuggestion?
    let onBook: ([Entry], [StatementSuggestion.DayMove]) -> Void

    var body: some View {
        let chosen = draft.chosen
        let moves = draft.dayMoves
        let nothing = chosen.isEmpty && moves.isEmpty
        VStack(spacing: 0) {
            HStack {
                Button { dismiss() } label: { MRLink(T("common.cancel"), color: MR.sub) }.buttonStyle(.plain)
                Spacer()
            }
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .padding(.horizontal, 24)
            .padding(.top, 6)
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    MRTitle(T("statement.title"))
                    Text(summary).mr(.bodyLarge).foregroundStyle(MR.sub)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 4)
                        .padding(.bottom, 14)
                    if draft.hasNoNames {
                        Text(T("statement.noNames")).mr(.note).foregroundStyle(MR.sub)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.bottom, 14)
                    }
                    if !draft.doubtful.isEmpty {
                        MRSectionHead(title: T("statement.check")).padding(.top, 6).padding(.bottom, 4)
                        ForEach(draft.doubtful) { row($0) }
                        if !draft.fresh.isEmpty { MRSectionHead(title: T("statement.new")).padding(.top, 26).padding(.bottom, 4) }
                    }
                    ForEach(draft.fresh) { row($0) }
                    if !draft.known.isEmpty {
                        MRSectionHead(title: T("statement.known")).padding(.top, 26).padding(.bottom, 4)
                        ForEach(draft.known) { row($0) }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
            Button { onBook(chosen, moves) } label: {
                Text(nothing ? T("statement.none") : chosen.isEmpty ? T("common.save") : T("statement.book", chosen.count))
            }
                .buttonStyle(MRButtonStyle(kind: .primary))
                .disabled(nothing)
                .opacity(nothing ? 0.45 : 1)
                .accessibilityIdentifier("bookStatement")
                .padding(.horizontal, 24)
                .padding(.top, 10)
                .padding(.bottom, 8)
                .background(MR.bg.ignoresSafeArea(edges: .bottom))
                .overlay(alignment: .top) { MRRule() }
        }
        .mrScreen()
        .confirmationDialog(question, isPresented: Binding(get: { asking != nil }, set: { if !$0 { asking = nil } }), titleVisibility: .visible) {
            if let s = asking, case .ask(let q) = s.match {
                if q.offersDay { Button(T("statement.ask.cost.yesDay", s.row.date.dayNumber)) { answer(s, belongs: true, movesDay: true) } }
                Button(T(q.isIncome ? "statement.ask.income.yes" : "statement.ask.cost.yes")) { answer(s, belongs: true) }
                Button(T("statement.ask.extra")) { answer(s, belongs: false) }
            }
        } message: {
            Text(T("statement.ask.hint"))
        }
    }

    private var summary: String {
        let checks = draft.doubtful.count
        return checks == 0 ? T("statement.found", draft.fresh.count, draft.known.count)
            : T("statement.foundCheck", draft.fresh.count, checks, draft.known.count)
    }

    private var question: String {
        guard let s = asking, case .ask(let q) = s.match else { return "" }
        return s.row.name + ", " + abs(s.row.amount).signedMoney(store.currency, income: s.isIncome) + "\n" + ask(q)
    }

    private func ask(_ q: StatementSuggestion.Question) -> String {
        q.isIncome ? T("statement.ask.income") : T("statement.ask.cost", q.name)
    }

    private func answer(_ s: StatementSuggestion, belongs: Bool, movesDay: Bool = false) {
        guard let i = draft.suggestions.firstIndex(where: { $0.id == s.id }) else { return }
        draft.suggestions[i].answer(belongs: belongs, movesDay: movesDay)
        Haptics.tick()
    }

    /// Haken zum Übernehmen. Andere Währungen haben keinen: Sie ließen sich nur falsch buchen.
    @ViewBuilder
    private func check(_ s: StatementSuggestion) -> some View {
        if case .currency = s.match {
            Color.clear.frame(width: 44, height: 44).accessibilityHidden(true)
        } else {
            Button { toggle(s) } label: {
                PaidCircle(isOn: s.isOn).frame(width: 44, height: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel((s.row.name.isEmpty ? T("statement.noName") : s.row.name) + ", " + abs(s.row.amount).signedMoney(store.currency, income: s.isIncome))
            .accessibilityValue(T(s.isOn ? "common.yes" : "common.no"))
        }
    }

    private func row(_ s: StatementSuggestion) -> some View {
        HStack(alignment: .top, spacing: 5) {
            check(s).padding(.leading, -9)
            MRRow(minHeight: 44) {
                VStack(alignment: .leading, spacing: 0) {
                    Text(s.row.name.isEmpty ? T("statement.noName") : s.row.name).mr(.bodyLarge).foregroundStyle(s.isKnown ? MR.sub : MR.ink).lineLimit(2)
                    detail(s)
                }
                .multilineTextAlignment(.leading)
            } value: {
                Text(abs(s.row.amount).signedMoney(currency(of: s), income: s.isIncome)).mr(.value)
                    .foregroundStyle(s.isKnown ? MR.sub : s.isIncome ? MR.ok : MR.ink).lineLimit(1).fixedSize()
            }
        }
        .padding(.vertical, 4)
    }

    /// Die Tippfläche bleibt 44 pt hoch, ragt aber in den Zwischenraum darunter: Alle Zeilen stehen gleich weit auseinander.
    private var overhang: CGFloat { typeSize.isAccessibilitySize ? 0 : -16 }

    /// Tag und Kategorie (änderbar) oder warum die Zeile schon da ist.
    @ViewBuilder
    private func detail(_ s: StatementSuggestion) -> some View {
        let day = s.row.date.dayMonth
        switch s.match {
        case .new:
            Menu {
                ForEach(s.isIncome ? [Category.income, .other] : Category.spending) { c in Button(c.title) { draft.setCategory(c, for: s.id) } }
            } label: {
                HStack(spacing: 5) {
                    Text(verbatim: day + "  ").foregroundStyle(MR.sub) + Text(s.category.title).foregroundStyle(MR.ac)
                    MRIcon(glyph: .chevronDown, size: 12).foregroundStyle(MR.ac)
                }
                .mr(.note)
                .frame(minHeight: 44, alignment: .topLeading)
                .padding(.top, 2)
                .contentShape(Rectangle())
                .padding(.bottom, overhang)
            }
            .accessibilityLabel(day + ", " + s.category.title)
        case .fixed(_, _, let name):
            note(day + "  " + T("statement.isFixed", name) + newDay(s))
        case .maybe:
            note(day + "  " + T("statement.maybe"))
        case .ask(let q):
            Button { asking = s } label: {
                (Text(verbatim: day + "  ").foregroundStyle(MR.sub) + Text(ask(q)).foregroundStyle(MR.ac))
                    .mr(.note)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(minHeight: 44, alignment: .topLeading)
                    .padding(.top, 2)
                    .contentShape(Rectangle())
                    .padding(.bottom, overhang)
            }
            .buttonStyle(.plain)
        case .imported:
            note(day + "  " + T("statement.imported"))
        case .booked(let name):
            note(day + "  " + T("statement.booked", name) + newDay(s))
        case .currency(let code):
            note(day + "  " + T("statement.currency", code))
        }
    }

    /// „, künftig am 15.“
    private func newDay(_ s: StatementSuggestion) -> String {
        s.dayMove.map { ", " + T("statement.newDay", $0.to.dayNumber) } ?? ""
    }

    private func note(_ text: String) -> some View {
        Text(text).mr(.note).foregroundStyle(MR.sub).fixedSize(horizontal: false, vertical: true).padding(.vertical, 2)
    }

    private func currency(of s: StatementSuggestion) -> String {
        if case .currency(let code) = s.match { return code }
        return store.currency
    }

    private func toggle(_ s: StatementSuggestion) {
        // Erst die Frage beantworten, dann zählt die Zeile.
        if case .ask = s.match {
            asking = s
            return
        }
        guard let i = draft.suggestions.firstIndex(where: { $0.id == s.id }) else { return }
        draft.suggestions[i].isOn.toggle()
        Haptics.tick()
    }
}
