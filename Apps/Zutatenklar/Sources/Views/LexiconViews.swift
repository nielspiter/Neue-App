import SwiftUI
import PhotoCore

/// E-Nummern- und Zutaten-Lexikon: ganz auf dem iPhone, ohne Netz, ohne Abo (P3, V4).
struct LexiconView: View {
    @Binding var query: String
    @State private var filter: Filter = .mine

    enum Filter: String, CaseIterable, Identifiable {
        case all, mine, additives, ingredients
        var id: String { rawValue }
        var title: String { T("lex.filter.\(rawValue)") }
    }

    @AppStorage(DietProfile.dietsKey) private var dietsRaw = ""
    @AppStorage(DietProfile.strictKey) private var strictRaw = ""
    private var profile: DietProfile { DietProfile.from(dietsRaw: dietsRaw, strictRaw: strictRaw) }

    private var entries: [LexiconEntry] {
        let found = Lexicon.shared.search(query)
        let filtered: [LexiconEntry]
        switch filter {
        case .all: filtered = found
        case .additives: filtered = found.filter(\.isAdditive)
        case .ingredients: filtered = found.filter { !$0.isAdditive }
        case .mine where !query.trimmingCharacters(in: .whitespaces).isEmpty:
            // Wer gezielt sucht, soll auch Unbedenkliches finden.
            filtered = found
        case .mine:
            let p = profile
            filtered = found.filter { entry in p.diets.contains { Rules.verdict(entry, diet: $0, profile: p) != .fits } }
        }
        return filtered.sorted(by: LexiconView.order)
    }

    /// E-Nummern nach Zahl, Zutaten nach Name dahinter.
    static func order(_ a: LexiconEntry, _ b: LexiconEntry) -> Bool {
        switch (a.isAdditive, b.isAdditive) {
        case (true, false): return true
        case (false, true): return false
        case (true, true): return a.e.localizedStandardCompare(b.e) == .orderedAscending
        case (false, false): return a.name.localizedCompare(b.name) == .orderedAscending
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker(T("lex.filter"), selection: $filter) {
                        ForEach(Filter.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(ZKStyle.page)
                    .listRowSeparator(.hidden)
                }
                Section {
                    if entries.isEmpty {
                        Text(T("lex.empty")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                            .listRowBackground(ZKStyle.page).listRowSeparator(.hidden)
                    }
                    ForEach(entries) { entry in
                        NavigationLink { LexiconDetailView(entry: entry) } label: { LexiconRow(entry: entry, profile: profile) }
                            .listRowBackground(ZKStyle.page)
                            .listRowSeparatorTint(ZKStyle.line)
                    }
                }
                Section {
                    Text(T("lex.footer", Lexicon.shared.version, Lexicon.shared.entries.count))
                        .font(ZKStyle.text(14)).foregroundStyle(ZKStyle.mute)
                        .listRowBackground(ZKStyle.page).listRowSeparator(.hidden)
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(ZKStyle.page)
            .contentMargins(.bottom, 24, for: .scrollContent)
            .searchable(text: $query, prompt: T("lex.search"))
            .navigationTitle(T("tab.lexicon"))
        }
    }
}

struct LexiconRow: View {
    let entry: LexiconEntry
    let profile: DietProfile

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            // Feste Spalte, damit alle Namen auf einer Linie beginnen; auch Einträge ohne Nummer.
            Text(entry.e)
                .font(ZKStyle.text(15, weight: .semibold)).monospacedDigit()
                .foregroundStyle(ZKStyle.ink)
                .lineLimit(1).minimumScaleFactor(0.7)
                .frame(width: ZKStyle.scaled(56), alignment: .leading)
                .accessibilityHidden(!entry.isAdditive)
            VStack(alignment: .leading, spacing: 5) {
                Text(entry.name).font(ZKStyle.text(17)).foregroundStyle(ZKStyle.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .alignmentGuide(.listRowSeparatorLeading) { $0[.leading] }
                FlowLayout(spacing: 12) {
                    ForEach(profile.diets) { diet in
                        DietDot(diet: diet, verdict: Rules.verdict(entry, diet: diet, profile: profile), showsDiet: profile.diets.count > 1)
                    }
                }
            }
        }
        .padding(.vertical, 5)
        .accessibilityElement(children: .combine)
    }
}

struct LexiconDetailView: View {
    let entry: LexiconEntry
    @State private var copied = false

    @AppStorage(DietProfile.dietsKey) private var dietsRaw = ""
    @AppStorage(DietProfile.strictKey) private var strictRaw = ""
    private var profile: DietProfile { DietProfile.from(dietsRaw: dietsRaw, strictRaw: strictRaw) }

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    if entry.isAdditive {
                        Text(entry.e).font(ZKStyle.text(15, weight: .semibold)).foregroundStyle(ZKStyle.mute)
                    }
                    Text(entry.name).font(ZKStyle.head(28, relativeTo: .title)).foregroundStyle(ZKStyle.ink)
                    Text(entry.why).font(ZKStyle.text(16)).foregroundStyle(ZKStyle.ink)
                    Text(T("lex.origins", entry.origins.map(\.title).joined(separator: ", ")))
                        .font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                }
                .padding(.vertical, 4)
            }
            Section {
                ForEach(Diet.allCases) { diet in
                    let rule = entry.rule(diet)
                    HStack {
                        Text(diet.title).font(ZKStyle.text(16, weight: profile.diets.contains(diet) ? .semibold : .regular))
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            VerdictMark(verdict: Rules.verdict(entry, diet: diet, profile: profile))
                            if rule.isDisputed {
                                Text(T("lex.disputed", rule.verdict(.normal).word, rule.verdict(.strict).word))
                                    .font(ZKStyle.text(13)).foregroundStyle(ZKStyle.mute).multilineTextAlignment(.trailing)
                            }
                        }
                    }
                }
            } header: {
                Text(T("lex.rules"))
            } footer: {
                Text(T("lex.rules.footer", profile.strictness.title))
            }
            if !entry.ask.isEmpty {
                Section {
                    Text(entry.ask).font(ZKStyle.text(16)).textSelection(.enabled)
                    Button {
                        UIPasteboard.general.string = entry.ask
                        copied = true
                        Haptics.success()
                    } label: { Label(copied ? T("ask.copied") : T("lex.copy"), systemImage: copied ? "checkmark" : "doc.on.doc") }
                } header: {
                    Text(T("lex.ask"))
                }
            }
            Section {
                Text(T("lex.source", Lexicon.shared.version)).font(ZKStyle.text(14)).foregroundStyle(ZKStyle.mute)
            }
        }
        .tint(ZKStyle.accentInk)
        .scrollContentBackground(.hidden)
        .background(ZKStyle.paper)
        .navigationTitle(entry.isAdditive ? entry.e : entry.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
