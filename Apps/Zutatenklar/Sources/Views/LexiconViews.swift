import SwiftUI
import PhotoCore

/// E-Nummern- und Zutaten-Lexikon: ganz auf dem iPhone, ohne Netz, ohne Abo (P3, V4).
struct LexiconView: View {
    @Environment(\.theme) private var theme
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
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets())
                }
                Section {
                    if entries.isEmpty {
                        Text(T("lex.empty")).foregroundStyle(.secondary)
                    }
                    ForEach(entries) { entry in
                        NavigationLink { LexiconDetailView(entry: entry) } label: { LexiconRow(entry: entry, profile: profile) }
                    }
                } footer: {
                    Text(T("lex.footer", Lexicon.shared.version, Lexicon.shared.entries.count))
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(ZKStyle.paper)
            .contentMargins(.bottom, 96, for: .scrollContent)
            .searchable(text: $query, prompt: T("lex.search"))
            .navigationTitle(T("tab.lexicon"))
        }
    }
}

struct LexiconRow: View {
    @Environment(\.theme) private var theme
    let entry: LexiconEntry
    let profile: DietProfile

    var body: some View {
        HStack(spacing: 12) {
            // Grundstil „Leicht“: E-Nummer als helle Pille mit dunkler Schrift (feine Linie statt Vollfläche).
            Text(entry.isAdditive ? entry.e : "Aa")
                .font(ZKStyle.text(13, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(entry.isAdditive ? ZKStyle.ink : ZKStyle.mute)
                .frame(width: 58, height: 30)
                .background(ZKStyle.paper, in: Capsule())
                .overlay(Capsule().strokeBorder(ZKStyle.line, lineWidth: 1))
                .accessibilityHidden(!entry.isAdditive)
            VStack(alignment: .leading, spacing: 4) {
                Text(entry.name).font(ZKStyle.text(16, weight: .semibold)).foregroundStyle(ZKStyle.ink).lineLimit(2)
                FlowLayout(spacing: 6) {
                    ForEach(profile.diets) { diet in
                        DietDot(diet: diet, verdict: Rules.verdict(entry, diet: diet, profile: profile), showsDiet: profile.diets.count > 1)
                    }
                }
            }
        }
        .padding(.vertical, 2)
    }
}

struct LexiconDetailView: View {
    @Environment(\.theme) private var theme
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
                        Text(entry.e).font(ZKStyle.text(13, weight: .semibold)).foregroundStyle(ZKStyle.accent)
                    }
                    Text(entry.name).font(ZKStyle.head(28, relativeTo: .title)).foregroundStyle(ZKStyle.ink)
                    Text(entry.why).font(ZKStyle.text(16)).foregroundStyle(ZKStyle.ink)
                    FlowLayout(spacing: 6) {
                        ForEach(entry.origins, id: \.self) { Chip($0.title) }
                    }
                    .padding(.top, 2)
                }
                .padding(.vertical, 4)
            } header: {
                Text(T("lex.origin"))
            }
            Section {
                ForEach(Diet.allCases) { diet in
                    let rule = entry.rule(diet)
                    HStack {
                        Text(diet.title).font(theme.font(.subheadline, weight: profile.diets.contains(diet) ? .semibold : .regular))
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            VerdictMark(verdict: Rules.verdict(entry, diet: diet, profile: profile), compact: true)
                            if rule.isDisputed {
                                Text(T("lex.disputed", rule.verdict(.normal).word, rule.verdict(.strict).word))
                                    .font(theme.font(.caption2)).foregroundStyle(.secondary)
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
                    Text(entry.ask).font(theme.font(.subheadline)).textSelection(.enabled)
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
                Text(T("lex.source", Lexicon.shared.version)).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
        }
        .scrollContentBackground(.hidden)
        .background(ZKStyle.paper)
        .navigationTitle(entry.isAdditive ? entry.e : entry.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
