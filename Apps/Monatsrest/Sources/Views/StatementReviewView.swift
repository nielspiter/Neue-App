import SwiftUI
import UniformTypeIdentifiers
import PhotoCore

/// Ein gelesener Kontoauszug, noch nichts davon ist gebucht.
struct StatementDraft {
    let fileName: String
    var suggestions: [StatementSuggestion]

    static let types: [UTType] = [.commaSeparatedText, .tabSeparatedText, .plainText, .xml, .data]

    /// Liest die Datei auf dem iPhone, abseits der Oberfläche.
    static func load(_ url: URL, entries: [Entry], fixed: [FixedCost], currency: String) async throws -> StatementDraft {
        try await Task.detached(priority: .userInitiated) {
            let open = url.startAccessingSecurityScopedResource()
            defer { if open { url.stopAccessingSecurityScopedResource() } }
            let rows = try StatementReader.read(Data(contentsOf: url))
            let list = StatementMatcher.suggestions(rows, entries: entries, fixed: fixed, currency: currency)
            return StatementDraft(fileName: url.lastPathComponent, suggestions: list)
        }.value
    }

    static func text(for error: Error) -> String {
        switch error as? StatementReader.Failure {
        case .pdf: return T("statement.error.pdf")
        case .zip: return T("statement.error.zip")
        case .tooLarge: return T("statement.error.large")
        case .noTable, .empty, nil: return T("statement.error.format")
        }
    }

    /// Kategorie ändern: gilt für alle Umsätze desselben Geschäfts in dieser Datei.
    mutating func setCategory(_ category: Category, for id: String) {
        guard let i = suggestions.firstIndex(where: { $0.id == id }) else { return }
        let name = suggestions[i].row.name
        for k in suggestions.indices where k == i || (!name.isEmpty && suggestions[k].row.name == name && !suggestions[k].isIncome) {
            if case .fixed = suggestions[k].match, k != i { continue }
            suggestions[k].category = category
        }
    }

    var chosen: [Entry] { suggestions.filter(\.isOn).map(\.entry) }
    var fresh: [StatementSuggestion] { suggestions.filter { !$0.isKnown } }
    var known: [StatementSuggestion] { suggestions.filter(\.isKnown) }
}

extension StatementSuggestion {
    /// Schon da oder nicht übernehmbar.
    var isKnown: Bool {
        switch match {
        case .new, .fixed: return false
        case .imported, .booked, .currency: return true
        }
    }
}

/// Kontoauszug prüfen: jede Zeile abwählbar, Kategorie änderbar. Gebucht wird erst mit dem Knopf unten.
struct StatementReviewView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State var draft: StatementDraft
    let onBook: ([Entry]) -> Void

    var body: some View {
        let chosen = draft.chosen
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
                    Text(T("statement.title")).mr(.title).foregroundStyle(MR.ink)
                        .fixedSize(horizontal: false, vertical: true)
                        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
                        .accessibilityAddTraits(.isHeader)
                    Text(T("statement.found", draft.fresh.count, draft.known.count)).mr(.bodyLarge).foregroundStyle(MR.sub)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 4)
                        .padding(.bottom, 14)
                    ForEach(draft.fresh) { row($0) }
                    if !draft.known.isEmpty {
                        MRSectionHead(title: T("statement.known")).padding(.top, 26).padding(.bottom, 4)
                        ForEach(draft.known) { row($0) }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 24)
            }
            Button { onBook(chosen) } label: { Text(chosen.isEmpty ? T("statement.none") : T("statement.book", chosen.count)) }
                .buttonStyle(MRButtonStyle(kind: .primary))
                .disabled(chosen.isEmpty)
                .opacity(chosen.isEmpty ? 0.45 : 1)
                .accessibilityIdentifier("bookStatement")
                .padding(.horizontal, 24)
                .padding(.top, 10)
                .padding(.bottom, 8)
                .background(MR.bg.ignoresSafeArea(edges: .bottom))
                .overlay(alignment: .top) { MRRule() }
        }
        .mrScreen()
    }

    private func row(_ s: StatementSuggestion) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Button { toggle(s) } label: {
                PaidCircle(isOn: s.isOn).frame(minWidth: 30, minHeight: 44).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(s.row.name)
            .accessibilityValue(T(s.isOn ? "common.yes" : "common.no"))
            MRRow(minHeight: 44) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(s.row.name.isEmpty ? T("statement.noName") : s.row.name).mr(.bodyLarge).foregroundStyle(MR.ink).lineLimit(2)
                    detail(s)
                }
                .multilineTextAlignment(.leading)
            } value: {
                Text(abs(s.row.amount).signedMoney(store.currency, income: s.isIncome)).mr(.value)
                    .foregroundStyle(s.isIncome ? MR.ok : MR.ink).lineLimit(1).fixedSize()
            }
        }
        .padding(.vertical, 4)
        .opacity(s.isOn ? 1 : 0.7)
    }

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
                .frame(minHeight: 30, alignment: .leading)
                .contentShape(Rectangle())
            }
            .accessibilityLabel(day + ", " + s.category.title)
        case .fixed(_, _, let name):
            note(day + "  " + T("statement.isFixed", name))
        case .imported:
            note(day + "  " + T("statement.imported"))
        case .booked(let name):
            note(day + "  " + T("statement.booked", name))
        case .currency(let code):
            note(day + "  " + T("statement.currency", code))
        }
    }

    private func note(_ text: String) -> some View {
        Text(text).mr(.note).foregroundStyle(MR.sub).fixedSize(horizontal: false, vertical: true)
    }

    private func toggle(_ s: StatementSuggestion) {
        // Eine andere Währung ließe sich nur falsch buchen.
        if case .currency = s.match { return }
        guard let i = draft.suggestions.firstIndex(where: { $0.id == s.id }) else { return }
        draft.suggestions[i].isOn.toggle()
        Haptics.tick()
    }
}
