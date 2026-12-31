import SwiftUI
import SwiftData
import PhotoCore

/// „Mappe“: jede Seite mit einem eigenen Ausschnitt aus ihrem Original. Ohne eigene Seiten stehen hier die Beispiele, als solche benannt.
struct FolderView: View {
    @Query(sort: \SavedDocument.createdAt, order: .reverse) private var documents: [SavedDocument]
    let onScan: () -> Void
    /// Gewählte Person, leer = alle.
    @State private var person = ""
    @State private var opened: SavedDocument?
    @State private var deleteFailed = false
    @State private var sample: PageSource?
    @State private var showsFacts = false
    @State private var query = ""
    /// Bisherige oder neue Gestaltung (nur in Testversionen wählbar).
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    var body: some View {
        let people = Folder.people(documents)
        let selected = people.contains(person) ? person : ""
        let all = sources(of: selected)
        // Bei einer einzigen Seite gibt es nichts zu suchen.
        let searches = documents.count > 1
        let list = searches ? FolderSearch.matches(query, in: all) : all
        let explainsStart = documents.isEmpty && LookVariant.shown(lookRaw) == .bold
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                if explainsStart {
                    FolderStart(samples: all) { sample = $0 }
                } else {
                    head(people: people, selected: selected, sources: all)
                }
                if searches {
                    SearchField(title: T("folder.search"), text: $query).padding(.horizontal, StyleMetrics.margin).padding(.bottom, 20)
                    if list.isEmpty {
                        Text(T("folder.search.none")).font(Typo.body).foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true)
                            .padding(.horizontal, StyleMetrics.margin)
                    }
                }
                ForEach(explainsStart ? [] : list) { source in
                    Button { open(source) } label: { FolderRow(source: source) }.buttonStyle(.plain)
                }
            }
            .padding(.top, 14)
            .padding(.bottom, StyleMetrics.endPadding)
        }
        .scrollDismissesKeyboard(.interactively)
        .deskBackground()
        .keepsClockClear()
        .safeAreaInset(edge: .bottom, spacing: 0) { ScanBar(action: onScan) }
        .fullScreenCover(item: $opened) { DocumentScreen(document: $0, onDeleteFailed: { deleteFailed = true }) }
        .changeAlert($deleteFailed)
        .fullScreenCover(item: $sample) { SampleScreen(source: $0) }
        .fullScreenCover(isPresented: $showsFacts) {
            FactsView(sources: all, person: selected == T("folder.noPerson") ? "" : selected, onBack: { showsFacts = false })
        }
    }

    private func sources(of name: String) -> [PageSource] {
        if documents.isEmpty { return Samples.sources() }
        return (name.isEmpty ? documents : Folder.documents(of: name, in: documents)).compactMap { PageSource($0) }
    }

    private func open(_ source: PageSource) {
        if let document = source.saved { opened = document } else { sample = source }
    }

    private func head(people: [String], selected: String, sources: [PageSource]) -> some View {
        let own = sources.filter { !$0.isSample }.count, samples = sources.count - own
        let counts = [own == 0 ? "" : own == 1 ? T("folder.pages.one") : T("folder.pages", own),
                      samples == 0 ? "" : samples == 1 ? T("folder.samples.one") : T("folder.samples", samples)].filter { !$0.isEmpty }
        return VStack(alignment: .leading, spacing: 0) {
            Text(T("tab.folder")).font(Typo.screenTitle).foregroundStyle(Ink.text).accessibilityAddTraits(.isHeader)
            Text(counts.joined(separator: ", ")).font(Typo.small).foregroundStyle(Ink.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 2)
            // Erst mit eigenen Seiten: Personen wählen und ihre Angaben auf einen Blick.
            if own > 0 {
                FlowTabs(spacing: 12) {
                    if people.count > 1 { personMenu(people, selected) }
                    Button { showsFacts = true } label: { ForwardLabel(title: T("folder.facts")) }.buttonStyle(.plain)
                }
                .padding(.top, 8)
            }
        }
        .padding(.horizontal, StyleMetrics.margin)
        .padding(.bottom, 20)
    }

    private func personMenu(_ people: [String], _ selected: String) -> some View {
        Menu {
            Button { person = "" } label: { option(T("folder.everyone"), selected.isEmpty) }
            ForEach(people, id: \.self) { name in
                Button { person = name } label: { option(name, name == selected) }
            }
        } label: {
            PillLabel(title: selected.isEmpty ? T("folder.everyone") : selected, selected: false, opens: true)
        }
        .accessibilityLabel(T("folder.choosePerson"))
        .accessibilityValue(selected.isEmpty ? T("folder.everyone") : selected)
    }

    @ViewBuilder private func option(_ title: String, _ isOn: Bool) -> some View {
        if isOn { Label(title, systemImage: "checkmark") } else { Text(title) }
    }
}

/// Eine Seite in der Mappe: Ausschnitt vom Anfang, Titel mit Jahr, erste Worte.
private struct FolderRow: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let source: PageSource

    var body: some View {
        let line = source.openingLine
        VStack(alignment: .leading, spacing: 8) {
            CoverBand(source: source)
            VStack(alignment: .leading, spacing: 2) {
                if typeSize.isAccessibilitySize {
                    title
                    year
                } else {
                    HStack(alignment: .firstTextBaseline, spacing: 12) { title; Spacer(minLength: 0); year }
                }
                if let line {
                    let passage = Passage.find(at: line, in: source.page.reading.lines) { source.shown.text($0, in: source.page) }
                    let shown = source.page.preview(passage.text, of: passage.window, language: source.shown.language)
                    let text = shown.text
                    if typeSize.isAccessibilitySize {
                        Text(text).font(Typo.small).foregroundStyle(Ink.muted).lineLimit(3)
                    } else {
                        OneLine(text: text)
                    }
                    if !shown.note.isEmpty { Text(shown.note).font(Typo.tiny).foregroundStyle(Ink.unsureText).lineLimit(2) }
                }
            }
            .padding(.horizontal, StyleMetrics.margin)
        }
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var title: some View {
        Text(source.page.signed(source.title)).font(Typo.bold(20, .title3)).foregroundStyle(Ink.text).lineLimit(typeSize.isAccessibilitySize ? 4 : 2)
            .multilineTextAlignment(.leading)
    }

    @ViewBuilder private var year: some View {
        if !source.year.isEmpty { Text(source.year).font(Typo.small.monospacedDigit()).foregroundStyle(Ink.muted).lineLimit(1).fixedSize() }
    }
}

/// „Namen und Daten“: zu jeder Angabe der Ausschnitt aus dem Original und die Zeile, in der sie steht.
struct FactsView: View {
    let sources: [PageSource]
    /// Nur Angaben zu dieser Person, leer = alle.
    var person = ""
    let onBack: () -> Void
    @State private var copied = false

    private struct Item: Identifiable {
        let source: PageSource
        let fact: Fact
        var id: String { source.id + "|" + fact.id }
    }

    private var items: [Item] {
        sources.flatMap { source in FactList.facts(of: source.page, person: person.isEmpty ? nil : person).map { Item(source: source, fact: $0) } }
    }

    var body: some View {
        let items = items
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Button(action: onBack) { RoundSymbol(symbol: "chevron.left") }.buttonStyle(.plain).accessibilityLabel(T("common.back"))
                Spacer(minLength: 0)
                Text(sources.count == 1 ? sources[0].sourceTitle : person).font(Typo.small).foregroundStyle(Ink.muted)
                    .lineLimit(2).multilineTextAlignment(.trailing)
            }
            .padding(.horizontal, StyleMetrics.margin)
            .padding(.vertical, 6)
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    Text(T("folder.facts")).font(Typo.screenTitle).foregroundStyle(Ink.text).accessibilityAddTraits(.isHeader)
                    if items.isEmpty { Text(T("folder.facts.none")).font(Typo.body).foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true) }
                    ForEach(items) { item in row(item) }
                    if items.contains(where: { $0.fact.isUncertain }) {
                        Text(T("folder.facts.unsure")).font(Typo.small).foregroundStyle(Ink.unsureText).fixedSize(horizontal: false, vertical: true)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, StyleMetrics.margin)
                .padding(.top, 10)
                .padding(.bottom, StyleMetrics.endPadding)
            }
        }
        .deskBackground()
        .safeAreaInset(edge: .bottom, spacing: 0) { if !items.isEmpty { copyButton(items) } }
    }

    private func row(_ item: Item) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SourceClip(source: item.source, line: item.fact.line, slots: item.fact.slots, maxHeight: 62)
            Text(item.fact.shownTitle).font(Typo.bold(22, .title2)).foregroundStyle(Ink.text)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 10)
            Text([item.fact.label, T("line.number", item.fact.line.line), sources.count > 1 ? item.source.sourceTitle : ""].filter { !$0.isEmpty }.joined(separator: ", "))
                .font(Typo.small).foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true).padding(.top, 2)
        }
        .accessibilityElement(children: .combine)
    }

    private func copyButton(_ items: [Item]) -> some View {
        Button {
            UIPasteboard.general.string = sources.compactMap { source in
                let own = items.filter { $0.source.id == source.id }.map(\.fact)
                return own.isEmpty ? nil : FactList.listText(title: source.title, facts: own)
            }.joined(separator: "\n\n")
            Haptics.success()
            copied = true
            Task { try? await Task.sleep(for: .seconds(2)); copied = false }
        } label: {
            Label(copied ? T("action.copied") : T("folder.copyList"), systemImage: copied ? "checkmark" : "doc.on.doc").frame(maxWidth: .infinity)
        }
        .buttonStyle(BlockButtonStyle(filled: true))
        .padding(.horizontal, StyleMetrics.margin)
        .padding(.vertical, 12)
        .background(Ink.desk.ignoresSafeArea(edges: .bottom))
    }
}
