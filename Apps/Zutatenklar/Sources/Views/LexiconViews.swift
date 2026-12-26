import SwiftUI
import PhotoCore

/// E-Nummern- und Zutaten-Lexikon: ganz auf dem iPhone, ohne Netz, ohne Abo (P3, V4).
struct LexiconView: View {
    @Binding var query: String
    @State private var filter: Filter = .mine
    @State private var opened: LexiconEntry?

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
        let found = entries
        let profile = self.profile
        NavigationStack {
            List {
                Group {
                    ZKSearchField(prompt: T("lex.search"), text: $query)
                        .listRowInsets(EdgeInsets(top: 8, leading: 20, bottom: 0, trailing: 20))
                    ZKFilterRow(options: Filter.allCases.map { (value: $0, title: $0.title) }, selection: filter) { filter = $0 }
                        .listRowInsets(EdgeInsets(top: 4, leading: 0, bottom: 0, trailing: 0))
                    if found.isEmpty {
                        Text(T("lex.empty")).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                            .listRowInsets(EdgeInsets(top: 12, leading: 20, bottom: 12, trailing: 20))
                    }
                }
                .listRowSeparator(.hidden)
                .listRowBackground(ZKStyle.page)
                ForEach(found) { entry in
                    Button { opened = entry } label: { LexiconRow(entry: entry, profile: profile) }
                        .buttonStyle(.plain)
                        .alignmentGuide(.listRowSeparatorLeading) { $0[.leading] }
                        .alignmentGuide(.listRowSeparatorTrailing) { $0[.trailing] }
                        .listRowInsets(EdgeInsets(top: 0, leading: 20, bottom: 0, trailing: 20))
                        .listRowBackground(ZKStyle.page)
                        .listRowSeparatorTint(ZKStyle.line)
                }
                Text(T("lex.footer", Lexicon.shared.version, Lexicon.shared.entries.count))
                    .font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute)
                    .listRowInsets(EdgeInsets(top: 20, leading: 20, bottom: 20, trailing: 20))
                    .listRowBackground(ZKStyle.page).listRowSeparator(.hidden)
            }
            .listStyle(.plain)
            .environment(\.defaultMinListRowHeight, 1)
            .scrollContentBackground(.hidden)
            .scrollDismissesKeyboard(.immediately)
            .zkPageHead(T("tab.lexicon"))
            .clearsShell()
            .background(ZKStyle.page.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationTitle(T("tab.lexicon"))
            .navigationDestination(item: $opened) { LexiconDetailView(entry: $0).clearsShell() }
        }
        .measuresShell()
    }
}

/// Ein Eintrag: Name ohne Strich, dahinter angestrichen nur, was offen ist („woher?“, „strittig“) oder nicht passt; darunter die
/// mögliche Herkunft, rechts die E-Nummer.
struct LexiconRow: View {
    let entry: LexiconEntry
    let profile: DietProfile

    /// Strengste Stufe über das Profil und das Wort in der Lücke. Reine Rechenlogik, getestet.
    static func mark(_ entry: LexiconEntry, profile: DietProfile) -> (verdict: Verdict, field: String?) {
        let verdicts = profile.diets.map { (diet: $0, verdict: Rules.verdict(entry, diet: $0, profile: profile)) }
        let worst = verdicts.map(\.verdict).max() ?? .fits
        guard worst != .fits else { return (.fits, nil) }
        if verdicts.contains(where: { $0.verdict == worst && entry.rule($0.diet).isDisputed }) { return (worst, T("mark.disputed")) }
        let item = ReadIngredient(printed: entry.name, name: entry.name, eNumber: "", source: .unknown, sourceStated: false, alcohol: false, note: "")
        return (worst, Rules.knownOrigins(item, override: nil, entries: [entry]).isEmpty ? T("mark.origin") : nil)
    }

    /// Der Name schlicht, dahinter das angestrichene Wort. Gelb gibt es nur bei „woher?“ und „strittig“.
    static func words(_ name: String, mark: (verdict: Verdict, field: String?)) -> [MarkedWord] {
        var words = MarkedWord.name(name, verdict: .fits, field: nil)
        guard !words.isEmpty, mark.verdict != .fits else { return words }
        words[0].spoken = "\(name): \(mark.verdict.word)" + (mark.field.map { ", \($0)" } ?? "")
        if let note = mark.field ?? (mark.verdict == .conflicts ? mark.verdict.word : nil) {
            words.append(MarkedWord(id: words.count, owner: 0, text: note, verdict: mark.verdict, marked: true, run: 1))
        }
        return words
    }

    /// Mögliche Herkunft; steht im Strich kein Wort, sagt diese Zeile, dass die Zutat fraglich ist.
    static func detail(_ entry: LexiconEntry, mark: (verdict: Verdict, field: String?)) -> String {
        let origins = entry.origins.map(\.title).joined(separator: ", ")
        return mark.verdict == .unclear && mark.field == nil ? "\(origins) · \(mark.verdict.word)" : origins
    }

    var body: some View {
        let mark = Self.mark(entry, profile: profile)
        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 0) {
                MarkedText(words: Self.words(entry.name, mark: mark), size: 19, line: 28)
                Text(Self.detail(entry, mark: mark))
                    .font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute).multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
            if entry.isAdditive {
                Text(entry.e).font(ZKStyle.text(15)).foregroundStyle(ZKStyle.mute).fixedSize()
            }
        }
        .padding(.vertical, 9)
        .contentShape(Rectangle())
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
                    let mark = LexiconRow.mark(entry, profile: profile)
                    MarkedText(words: LexiconRow.words(entry.name, mark: mark), size: 28, line: 44)
                        .accessibilityAddTraits(.isHeader)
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
        .tint(ZKStyle.ink)
        .scrollContentBackground(.hidden)
        .background(ZKStyle.paper)
        .navigationTitle(entry.isAdditive ? entry.e : entry.name)
        .navigationBarTitleDisplayMode(.inline)
    }
}
