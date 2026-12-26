import SwiftUI
import SwiftData

/// „Wörterbuch“: zuerst alte Wörter aus den eigenen Seiten (sonst aus den Beispielen) mit dem Ausschnitt, in dem sie stehen, darunter
/// die ganze Liste nach Bereichen. Alles offline.
struct DictionaryView: View {
    @Query(sort: \SavedDocument.lastOpened, order: .reverse) private var documents: [SavedDocument]
    @State private var query = ""
    @State private var category = "job"
    @State private var showsAll = false

    /// So viele Fundstellen stehen gleich da.
    private static let few = 3

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 0) {
                Text(T("tab.dictionary")).font(Typo.screenTitle).foregroundStyle(Ink.text).accessibilityAddTraits(.isHeader)
                searchField.padding(.top, 14).padding(.bottom, 24)
                if query.isEmpty {
                    findings
                    RuleLabel(text: T("dict.all")).padding(.top, 8).padding(.bottom, 10)
                    categories.padding(.bottom, 6)
                }
                ForEach(entries) { entry in
                    row(entry)
                    Hairline()
                }
                if entries.isEmpty {
                    Text(T("dict.none")).font(Typo.body).foregroundStyle(Ink.muted).padding(.vertical, 20)
                }
            }
            .padding(.horizontal, StyleMetrics.margin)
            .padding(.top, 14)
            .padding(.bottom, StyleMetrics.endPadding)
        }
        .scrollDismissesKeyboard(.interactively)
        .deskBackground()
        .keepsClockClear()
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            TextField(T("dict.search"), text: $query, prompt: Text(T("dict.search")).foregroundStyle(Ink.muted))
                .font(Typo.body)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)
                .submitLabel(.search)
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(Ink.muted).frame(width: 44, height: 44).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(T("dict.clear"))
            }
        }
        .padding(.leading, 18)
        .padding(.trailing, query.isEmpty ? 18 : 2)
        .frame(minHeight: 48)
        .background(Ink.hair, in: Capsule())
    }

    private var entries: [GlossaryEntry] {
        Glossary.search(query, category: query.isEmpty ? category : nil)
    }

    // MARK: Fundstellen

    private var sources: [PageSource] {
        documents.isEmpty ? Samples.sources() : documents.compactMap { PageSource($0) }
    }

    @ViewBuilder private var findings: some View {
        let all = Finding.all(in: sources)
        ForEach(all.prefix(showsAll ? all.count : Self.few)) { item in finding(item).padding(.bottom, 26) }
        if all.count > Self.few, !showsAll {
            Button { showsAll = true } label: { ForwardLabel(title: T("dict.found.all", all.count)) }.buttonStyle(.plain).padding(.bottom, 20)
        }
    }

    private func finding(_ item: Finding) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            SourceClip(source: item.source, line: item.place.line, slots: item.place.slots, maxWidth: 240,
                       shownHeight: Samples.wordHeights[item.source.sampleID]?[item.place.line.line] ?? 1)
            Text(item.term).font(Typo.bold(24, .title2)).foregroundStyle(Ink.text).padding(.top, 8)
            Text(item.meaning).font(Typo.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true).padding(.top, 2)
            Text("\(item.source.title), \(T("line.number", item.place.line.line))").font(Typo.small).foregroundStyle(Ink.muted)
                .fixedSize(horizontal: false, vertical: true).padding(.top, 3)
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Liste

    private var categories: some View {
        FlowTabs(spacing: 8) {
            ForEach(Glossary.categories, id: \.self) { cat in
                Button { category = cat } label: { PillLabel(title: T("dict.cat.\(cat)"), selected: cat == category) }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(cat == category ? .isSelected : [])
            }
        }
    }

    private func row(_ entry: GlossaryEntry) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(entry.term).font(Typo.bold(20, .title3)).foregroundStyle(Ink.text)
            let also = [entry.also, entry.latin.isEmpty ? "" : "lat. \(entry.latin)"].filter { !$0.isEmpty }.joined(separator: ", ")
            if !also.isEmpty { Text(T("dict.also", also)).font(Typo.small).foregroundStyle(Ink.muted) }
            Text(entry.meaningText()).font(Typo.body).foregroundStyle(Ink.text).fixedSize(horizontal: false, vertical: true)
            if !entry.todayText().isEmpty {
                Text(T("dict.today", entry.todayText())).font(Typo.body).foregroundStyle(Ink.muted).fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }
}
